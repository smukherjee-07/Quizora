import 'dart:convert';
import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'ai_question_service.dart';
import 'question_bank.dart';
import 'room_service.dart';

/// Business logic for quiz genre selection, question progression, timers,
/// host authorization, and quiz lifecycle streaming events.
///
/// Reuses [RoomService.channelForRoom] and status constants without editing
/// Person 1's room files.
class QuizService {
  static const String statusPending = 'pending';
  static const String statusInProgress = 'inProgress';
  static const String statusEnded = 'ended';

  static const String eventQuizStarted = 'quizStarted';
  static const String eventQuestionShown = 'questionShown';
  static const String eventQuizEnded = 'quizEnded';

  static const int defaultQuestionCount = 5;
  static const int minQuestionCount = 1;
  static const int maxQuestionCount = 15;
  static const int defaultTimePerQuestionSeconds = 20;
  static const int minTimePerQuestionSeconds = 5;
  static const int maxTimePerQuestionSeconds = 120;
  static const String defaultDifficulty = 'medium';
  static const int maxCustomContextLength = 300;
  static const Set<String> allowedDifficulties = {'easy', 'medium', 'hard'};
  static const String generationFailedMessage =
      "Couldn't generate questions, please try again";

  /// Combines validated Gemini drafts with optional preset-only fallback
  /// questions.
  ///
  /// For custom genres (anything outside `science`, `technology`, `history`),
  /// static fallback is never used: if fewer than [requestedCount] unique AI
  /// questions are returned, throws [StateError] with [generationFailedMessage]
  /// so nothing is saved to the database.
  static List<
    ({
      String prompt,
      List<String> options,
      int correctOptionIndex,
      String explanation,
      int points,
      String source,
    })
  >
  resolveQuestions({
    required String genre,
    required int requestedCount,
    required List<AiQuestionDraft> aiDrafts,
    required List<QuestionTemplate> fallbackTemplates,
  }) {
    final isPreset = QuestionBank.hasGenre(genre);
    final normalizedGenre = QuestionBank.normalizeGenre(genre);
    final resolved =
        <
          ({
            String prompt,
            List<String> options,
            int correctOptionIndex,
            String explanation,
            int points,
            String source,
          })
        >[];
    final seenPrompts = <String>{};

    for (final draft in aiDrafts) {
      if (resolved.length >= requestedCount) break;
      if (seenPrompts.add(draft.prompt.toLowerCase())) {
        resolved.add((
          prompt: draft.prompt,
          options: draft.options,
          correctOptionIndex: draft.correctOptionIndex,
          explanation: draft.explanation,
          points: 100,
          source: 'gemini',
        ));
      }
    }

    if (!isPreset) {
      if (resolved.length < requestedCount) {
        throw StateError(generationFailedMessage);
      }
      return resolved;
    }

    for (final tpl in fallbackTemplates) {
      if (resolved.length >= requestedCount) break;
      if (QuestionBank.normalizeGenre(tpl.genre) != normalizedGenre) continue;
      if (seenPrompts.add(tpl.prompt.toLowerCase())) {
        resolved.add((
          prompt: tpl.prompt,
          options: tpl.options,
          correctOptionIndex: tpl.correctOptionIndex,
          explanation: tpl.explanation,
          points: tpl.points,
          source: tpl.source,
        ));
      }
    }

    if (resolved.isEmpty) {
      throw StateError(generationFailedMessage);
    }

    return resolved;
  }

  final Random _random = Random.secure();

  /// Returns the supported quiz genres.
  List<String> getAvailableGenres() => QuestionBank.availableGenres;

  /// Verifies that [roomId] exists and [hostToken] matches the room's secret.
  Future<Room> _requireHost(
    Session session,
    int roomId,
    String hostToken, {
    Transaction? transaction,
  }) async {
    final room = await Room.db.findById(
      session,
      roomId,
      transaction: transaction,
    );
    if (room == null) {
      throw ArgumentError('Room not found.');
    }
    if (hostToken.isEmpty || room.hostToken != hostToken) {
      throw StateError('Only the room host can manage the quiz.');
    }
    return room;
  }

  /// Selects or updates the quiz genre (preset or custom, 2-60 chars) for a
  /// room before the quiz begins.
  ///
  /// Generates Gemini AI questions outside the database transaction (with
  /// strict validation and safe fallback to [QuestionBank]), then locks the
  /// final ordered question set inside a short transaction so every participant
  /// in the room receives identical questions and order.
  Future<Quiz> selectGenre(
    Session session,
    int roomId,
    String hostToken,
    String genre, {
    int questionCount = defaultQuestionCount,
    int timePerQuestionSeconds = defaultTimePerQuestionSeconds,
    String difficulty = defaultDifficulty,
    String? customContext,
  }) async {
    final storedGenre = QuestionBank.validateAndFormatGenre(genre);
    if (questionCount < minQuestionCount || questionCount > maxQuestionCount) {
      throw ArgumentError(
        'Question count must be between $minQuestionCount and $maxQuestionCount.',
      );
    }
    if (timePerQuestionSeconds < minTimePerQuestionSeconds ||
        timePerQuestionSeconds > maxTimePerQuestionSeconds) {
      throw ArgumentError(
        'Time per question must be between $minTimePerQuestionSeconds and $maxTimePerQuestionSeconds seconds.',
      );
    }

    final normalizedDifficulty = difficulty.trim().toLowerCase();
    if (!allowedDifficulties.contains(normalizedDifficulty)) {
      throw ArgumentError(
        'Difficulty must be one of: ${allowedDifficulties.join(', ')}.',
      );
    }

    final trimmedContext = customContext?.trim();
    final safeContext = (trimmedContext == null || trimmedContext.isEmpty)
        ? null
        : (trimmedContext.length > maxCustomContextLength
              ? trimmedContext.substring(0, maxCustomContextLength)
              : trimmedContext);

    // Pre-validate host & room state before spending time on an external AI call.
    final precheckRoom = await _requireHost(session, roomId, hostToken);
    if (precheckRoom.status != RoomService.statusWaiting) {
      throw StateError(
        'Genre can only be selected while the room is waiting (current status: "${precheckRoom.status}").',
      );
    }
    final precheckActive = await Quiz.db.findFirstRow(
      session,
      where: (q) => q.roomId.equals(roomId) & q.status.equals(statusInProgress),
    );
    if (precheckActive != null) {
      throw StateError('Cannot change genre while a quiz is in progress.');
    }

    // Generate per-room randomized questions outside the DB transaction.
    final seed =
        ((roomId * 31) ^
            DateTime.now().toUtc().millisecondsSinceEpoch ^
            _random.nextInt(1 << 20)) &
        0x7fffffff;

    final aiDrafts = await AiQuestionService().generateQuestions(
      roomId: roomId,
      genre: storedGenre,
      count: questionCount,
      difficulty: normalizedDifficulty,
      customContext: safeContext,
    );

    final fallbackTemplates = QuestionBank.hasGenre(storedGenre)
        ? QuestionBank.getFallbackQuestions(
            genre: storedGenre,
            limit: questionCount,
            seed: seed,
          )
        : const <QuestionTemplate>[];

    final resolvedQuestions = resolveQuestions(
      genre: storedGenre,
      requestedCount: questionCount,
      aiDrafts: aiDrafts,
      fallbackTemplates: fallbackTemplates,
    );

    final now = DateTime.now().toUtc();

    return session.db.transaction((transaction) async {
      final room = await _requireHost(
        session,
        roomId,
        hostToken,
        transaction: transaction,
      );
      if (room.status != RoomService.statusWaiting) {
        throw StateError(
          'Genre can only be selected while the room is waiting (current status: "${room.status}").',
        );
      }

      final activeQuiz = await Quiz.db.findFirstRow(
        session,
        where: (q) =>
            q.roomId.equals(roomId) & q.status.equals(statusInProgress),
        transaction: transaction,
      );
      if (activeQuiz != null) {
        throw StateError('Cannot change genre while a quiz is in progress.');
      }

      final existingPending = await Quiz.db.findFirstRow(
        session,
        where: (q) => q.roomId.equals(roomId) & q.status.equals(statusPending),
        orderBy: (q) => q.createdAt.desc(),
        transaction: transaction,
      );

      final Quiz quiz;
      if (existingPending != null) {
        await Question.db.deleteWhere(
          session,
          where: (q) => q.quizId.equals(existingPending.id!),
          transaction: transaction,
        );
        quiz = await Quiz.db.updateRow(
          session,
          existingPending.copyWith(
            genre: storedGenre,
            totalQuestions: resolvedQuestions.length,
            currentQuestionIndex: -1,
            currentQuestionId: null,
            timePerQuestionSeconds: timePerQuestionSeconds,
            questionStartedAt: null,
            questionEndsAt: null,
          ),
          transaction: transaction,
        );
      } else {
        quiz = await Quiz.db.insertRow(
          session,
          Quiz(
            roomId: roomId,
            genre: storedGenre,
            status: statusPending,
            totalQuestions: resolvedQuestions.length,
            currentQuestionIndex: -1,
            currentQuestionId: null,
            timePerQuestionSeconds: timePerQuestionSeconds,
            questionStartedAt: null,
            questionEndsAt: null,
            createdAt: now,
            startedAt: null,
            endedAt: null,
          ),
          transaction: transaction,
        );
      }

      for (var i = 0; i < resolvedQuestions.length; i++) {
        final item = resolvedQuestions[i];
        await Question.db.insertRow(
          session,
          Question(
            quizId: quiz.id!,
            roomId: roomId,
            orderIndex: i,
            genre: storedGenre,
            prompt: item.prompt,
            options: item.options,
            correctOptionIndex: item.correctOptionIndex,
            explanation: item.explanation,
            timeLimitSeconds: timePerQuestionSeconds,
            points: item.points,
            source: item.source,
            shownAt: null,
            endedAt: null,
          ),
          transaction: transaction,
        );
      }

      await Room.db.updateRow(
        session,
        room.copyWith(selectedGenre: storedGenre),
        transaction: transaction,
      );

      return quiz;
    });
  }

  /// Starts the pending quiz for [roomId], reveals question 0, persists UTC
  /// timer bounds, and broadcasts `quizStarted` followed by `questionShown`.
  Future<Quiz> startQuiz(
    Session session,
    int roomId,
    String hostToken,
  ) async {
    final now = DateTime.now().toUtc();

    final result = await session.db.transaction((transaction) async {
      final room = await _requireHost(
        session,
        roomId,
        hostToken,
        transaction: transaction,
      );
      if (room.status != RoomService.statusWaiting) {
        throw StateError(
          'Quiz can only be started while the room is waiting (current status: "${room.status}").',
        );
      }
      if (room.selectedGenre == null || room.selectedGenre!.trim().isEmpty) {
        throw StateError('Select a genre before starting the quiz.');
      }

      final activeQuiz = await Quiz.db.findFirstRow(
        session,
        where: (q) =>
            q.roomId.equals(roomId) & q.status.equals(statusInProgress),
        transaction: transaction,
      );
      if (activeQuiz != null) {
        throw StateError('A quiz is already in progress for this room.');
      }

      final pendingQuiz = await Quiz.db.findFirstRow(
        session,
        where: (q) => q.roomId.equals(roomId) & q.status.equals(statusPending),
        orderBy: (q) => q.createdAt.desc(),
        transaction: transaction,
      );
      if (pendingQuiz == null) {
        throw StateError('Select a genre before starting the quiz.');
      }
      if (QuestionBank.normalizeGenre(pendingQuiz.genre) !=
          QuestionBank.normalizeGenre(room.selectedGenre!)) {
        throw StateError(
          'Selected room genre does not match the prepared quiz. Please save the genre again.',
        );
      }

      final firstQuestion = await Question.db.findFirstRow(
        session,
        where: (q) => q.quizId.equals(pendingQuiz.id!) & q.orderIndex.equals(0),
        transaction: transaction,
      );
      if (firstQuestion == null) {
        throw StateError('Quiz has no questions configured.');
      }

      final endsAt = now.add(Duration(seconds: firstQuestion.timeLimitSeconds));

      final updatedRoom = await Room.db.updateRow(
        session,
        room.copyWith(
          status: RoomService.statusInProgress,
          startedAt: now,
        ),
        transaction: transaction,
      );

      final updatedQuestion = await Question.db.updateRow(
        session,
        firstQuestion.copyWith(shownAt: now, endedAt: null),
        transaction: transaction,
      );

      final updatedQuiz = await Quiz.db.updateRow(
        session,
        pendingQuiz.copyWith(
          status: statusInProgress,
          currentQuestionIndex: 0,
          currentQuestionId: updatedQuestion.id,
          questionStartedAt: now,
          questionEndsAt: endsAt,
          startedAt: now,
        ),
        transaction: transaction,
      );

      return (room: updatedRoom, quiz: updatedQuiz, question: updatedQuestion);
    });

    await _broadcastEvent(
      session,
      RoomEvent(
        roomId: result.room.id!,
        roomCode: result.room.code,
        eventType: 'roomStarted',
        roomStatus: result.room.status,
        quizId: result.quiz.id,
        totalQuestions: result.quiz.totalQuestions,
        genre: result.quiz.genre,
        timestamp: now,
      ),
    );

    await _broadcastEvent(
      session,
      RoomEvent(
        roomId: result.room.id!,
        roomCode: result.room.code,
        eventType: eventQuizStarted,
        roomStatus: result.room.status,
        quizId: result.quiz.id,
        totalQuestions: result.quiz.totalQuestions,
        genre: result.quiz.genre,
        timestamp: now,
      ),
    );

    await _broadcastEvent(
      session,
      _buildQuestionShownEvent(
        room: result.room,
        quiz: result.quiz,
        question: result.question,
        timestamp: now,
      ),
    );

    return result.quiz;
  }

  /// Advances the active quiz to the next question, or ends the quiz if the
  /// final question has been completed.
  Future<Quiz> nextQuestion(
    Session session,
    int roomId,
    String hostToken,
  ) async {
    final now = DateTime.now().toUtc();

    final result = await session.db.transaction((transaction) async {
      final room = await _requireHost(
        session,
        roomId,
        hostToken,
        transaction: transaction,
      );

      final quiz = await Quiz.db.findFirstRow(
        session,
        where: (q) =>
            q.roomId.equals(roomId) & q.status.equals(statusInProgress),
        transaction: transaction,
      );
      if (quiz == null) {
        throw StateError('No quiz is currently in progress for this room.');
      }

      if (quiz.currentQuestionId != null) {
        final previous = await Question.db.findById(
          session,
          quiz.currentQuestionId!,
          transaction: transaction,
        );
        if (previous != null && previous.endedAt == null) {
          await Question.db.updateRow(
            session,
            previous.copyWith(endedAt: now),
            transaction: transaction,
          );
        }
      }

      final nextIndex = quiz.currentQuestionIndex + 1;
      if (nextIndex >= quiz.totalQuestions) {
        final endedQuiz = await Quiz.db.updateRow(
          session,
          quiz.copyWith(
            status: statusEnded,
            questionStartedAt: null,
            questionEndsAt: null,
            endedAt: now,
          ),
          transaction: transaction,
        );
        final endedRoom = await Room.db.updateRow(
          session,
          room.copyWith(
            status: RoomService.statusEnded,
            endedAt: room.endedAt ?? now,
          ),
          transaction: transaction,
        );
        return (
          room: endedRoom,
          quiz: endedQuiz,
          question: null as Question?,
          ended: true,
        );
      }

      final next = await Question.db.findFirstRow(
        session,
        where: (q) =>
            q.quizId.equals(quiz.id!) & q.orderIndex.equals(nextIndex),
        transaction: transaction,
      );
      if (next == null) {
        throw StateError('Question at index $nextIndex is missing.');
      }

      final endsAt = now.add(Duration(seconds: next.timeLimitSeconds));
      final updatedQuestion = await Question.db.updateRow(
        session,
        next.copyWith(shownAt: now, endedAt: null),
        transaction: transaction,
      );

      final updatedQuiz = await Quiz.db.updateRow(
        session,
        quiz.copyWith(
          currentQuestionIndex: nextIndex,
          currentQuestionId: updatedQuestion.id,
          questionStartedAt: now,
          questionEndsAt: endsAt,
        ),
        transaction: transaction,
      );

      return (
        room: room,
        quiz: updatedQuiz,
        question: updatedQuestion,
        ended: false,
      );
    });

    if (result.ended) {
      await _broadcastEvent(
        session,
        RoomEvent(
          roomId: result.room.id!,
          roomCode: result.room.code,
          eventType: eventQuizEnded,
          roomStatus: result.room.status,
          quizId: result.quiz.id,
          questionIndex: result.quiz.currentQuestionIndex,
          totalQuestions: result.quiz.totalQuestions,
          genre: result.quiz.genre,
          timestamp: now,
        ),
      );
    } else {
      await _broadcastEvent(
        session,
        _buildQuestionShownEvent(
          room: result.room,
          quiz: result.quiz,
          question: result.question!,
          timestamp: now,
        ),
      );
    }

    return result.quiz;
  }

  /// Ends the active or pending quiz for [roomId] (idempotent if already ended)
  /// and broadcasts `quizEnded`.
  Future<Quiz> endQuiz(
    Session session,
    int roomId,
    String hostToken,
  ) async {
    final now = DateTime.now().toUtc();

    final result = await session.db.transaction((transaction) async {
      final room = await _requireHost(
        session,
        roomId,
        hostToken,
        transaction: transaction,
      );

      final quiz = await Quiz.db.findFirstRow(
        session,
        where: (q) => q.roomId.equals(roomId),
        orderBy: (q) => q.createdAt.desc(),
        transaction: transaction,
      );
      if (quiz == null) {
        throw StateError('No quiz exists for this room.');
      }

      if (quiz.status == statusEnded) {
        return (room: room, quiz: quiz, alreadyEnded: true);
      }

      if (quiz.currentQuestionId != null) {
        final current = await Question.db.findById(
          session,
          quiz.currentQuestionId!,
          transaction: transaction,
        );
        if (current != null && current.endedAt == null) {
          await Question.db.updateRow(
            session,
            current.copyWith(endedAt: now),
            transaction: transaction,
          );
        }
      }

      final endedQuiz = await Quiz.db.updateRow(
        session,
        quiz.copyWith(
          status: statusEnded,
          questionStartedAt: null,
          questionEndsAt: null,
          endedAt: now,
        ),
        transaction: transaction,
      );

      final endedRoom = await Room.db.updateRow(
        session,
        room.copyWith(
          status: RoomService.statusEnded,
          endedAt: room.endedAt ?? now,
        ),
        transaction: transaction,
      );

      return (room: endedRoom, quiz: endedQuiz, alreadyEnded: false);
    });

    if (!result.alreadyEnded) {
      await _broadcastEvent(
        session,
        RoomEvent(
          roomId: result.room.id!,
          roomCode: result.room.code,
          eventType: eventQuizEnded,
          roomStatus: result.room.status,
          quizId: result.quiz.id,
          questionIndex: result.quiz.currentQuestionIndex,
          totalQuestions: result.quiz.totalQuestions,
          genre: result.quiz.genre,
          timestamp: now,
        ),
      );
    }

    return result.quiz;
  }

  /// Retrieves the active (`inProgress`), else `pending`, else most recent
  /// quiz for [roomId] so reconnecting clients can recover state from Postgres.
  Future<Quiz?> getActiveQuiz(Session session, int roomId) async {
    final inProgress = await Quiz.db.findFirstRow(
      session,
      where: (q) => q.roomId.equals(roomId) & q.status.equals(statusInProgress),
    );
    if (inProgress != null) return inProgress;

    final pending = await Quiz.db.findFirstRow(
      session,
      where: (q) => q.roomId.equals(roomId) & q.status.equals(statusPending),
      orderBy: (q) => q.createdAt.desc(),
    );
    if (pending != null) return pending;

    return Quiz.db.findFirstRow(
      session,
      where: (q) => q.roomId.equals(roomId),
      orderBy: (q) => q.createdAt.desc(),
    );
  }

  /// Retrieves the currently shown [Question] for an `inProgress` quiz.
  ///
  /// `correctOptionIndex` and `explanation` are marked `scope=serverOnly` in
  /// `question.spy.yaml`, so they are never serialized to clients.
  Future<Question?> getCurrentQuestion(Session session, int roomId) async {
    final quiz = await Quiz.db.findFirstRow(
      session,
      where: (q) => q.roomId.equals(roomId) & q.status.equals(statusInProgress),
    );
    final questionId = quiz?.currentQuestionId;
    if (questionId == null) return null;

    return Question.db.findById(session, questionId);
  }

  /// Server-only helper for Person 3's scoring engine to read all questions
  /// (including `correctOptionIndex`) for a quiz.
  Future<List<Question>> getQuestionsForQuiz(Session session, int quizId) {
    return Question.db.find(
      session,
      where: (q) => q.quizId.equals(quizId),
      orderBy: (q) => q.orderIndex,
    );
  }

  RoomEvent _buildQuestionShownEvent({
    required Room room,
    required Quiz quiz,
    required Question question,
    required DateTime timestamp,
  }) {
    // Public payload only: never include correctOptionIndex or explanation.
    final payload = jsonEncode({
      'prompt': question.prompt,
      'options': question.options,
      'timeLimitSeconds': question.timeLimitSeconds,
      'points': question.points,
    });

    return RoomEvent(
      roomId: room.id!,
      roomCode: room.code,
      eventType: eventQuestionShown,
      roomStatus: room.status,
      quizId: quiz.id,
      questionId: question.id,
      questionIndex: question.orderIndex,
      totalQuestions: quiz.totalQuestions,
      genre: quiz.genre,
      questionEndsAt: quiz.questionEndsAt,
      payloadJson: payload,
      timestamp: timestamp,
    );
  }

  Future<void> _broadcastEvent(Session session, RoomEvent event) async {
    await session.messages.postMessage(
      RoomService.channelForRoom(event.roomId),
      event,
    );
  }
}
