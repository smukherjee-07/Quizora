/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:live_quiz_arena_client/src/protocol/protocol.dart' as _ioqkgtts;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'question.dart' as _in6mynjk;

abstract class PlayerQuizState
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  PlayerQuizState._({
    required this.quizId,
    required this.totalQuestions,
    required this.currentQuestionIndex,
    this.question,
    this.questionStartedAt,
    this.questionEndsAt,
    required this.isCompleted,
    required this.totalScore,
    this.selectedOptionIndex,
    this.earnedPoints,
  });

  factory PlayerQuizState({
    required int quizId,
    required int totalQuestions,
    required int currentQuestionIndex,
    _in6mynjk.Question? question,
    DateTime? questionStartedAt,
    DateTime? questionEndsAt,
    required bool isCompleted,
    required int totalScore,
    int? selectedOptionIndex,
    int? earnedPoints,
  }) = _PlayerQuizStateImpl;

  factory PlayerQuizState.fromJson(Map<String, dynamic> jsonSerialization) {
    return PlayerQuizState(
      quizId: jsonSerialization['quizId'] as int,
      totalQuestions: jsonSerialization['totalQuestions'] as int,
      currentQuestionIndex: jsonSerialization['currentQuestionIndex'] as int,
      question: jsonSerialization['question'] == null
          ? null
          : _ioqkgtts.Protocol().deserialize<_in6mynjk.Question>(
              jsonSerialization['question'],
            ),
      questionStartedAt: jsonSerialization['questionStartedAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['questionStartedAt'],
            ),
      questionEndsAt: jsonSerialization['questionEndsAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['questionEndsAt'],
            ),
      isCompleted: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['isCompleted'],
      ),
      totalScore: jsonSerialization['totalScore'] as int,
      selectedOptionIndex: jsonSerialization['selectedOptionIndex'] as int?,
      earnedPoints: jsonSerialization['earnedPoints'] as int?,
    );
  }

  int quizId;

  int totalQuestions;

  int currentQuestionIndex;

  _in6mynjk.Question? question;

  DateTime? questionStartedAt;

  DateTime? questionEndsAt;

  bool isCompleted;

  int totalScore;

  int? selectedOptionIndex;

  int? earnedPoints;

  /// Returns a shallow copy of this [PlayerQuizState]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  PlayerQuizState copyWith({
    int? quizId,
    int? totalQuestions,
    int? currentQuestionIndex,
    _in6mynjk.Question? question = const _UndefinedPlayerQuizState$question(),
    DateTime? questionStartedAt = const _isc.$UndefinedDateTime(),
    DateTime? questionEndsAt = const _isc.$UndefinedDateTime(),
    bool? isCompleted,
    int? totalScore,
    int? selectedOptionIndex,
    int? earnedPoints,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'PlayerQuizState',
      'quizId': quizId,
      'totalQuestions': totalQuestions,
      'currentQuestionIndex': currentQuestionIndex,
      if (question != null) 'question': question?.toJson(),
      if (questionStartedAt != null)
        'questionStartedAt': questionStartedAt?.toJson(),
      if (questionEndsAt != null) 'questionEndsAt': questionEndsAt?.toJson(),
      'isCompleted': isCompleted,
      'totalScore': totalScore,
      if (selectedOptionIndex != null)
        'selectedOptionIndex': selectedOptionIndex,
      if (earnedPoints != null) 'earnedPoints': earnedPoints,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'PlayerQuizState',
      'quizId': quizId,
      'totalQuestions': totalQuestions,
      'currentQuestionIndex': currentQuestionIndex,
      if (question != null) 'question': question?.toJsonForProtocol(),
      if (questionStartedAt != null)
        'questionStartedAt': questionStartedAt?.toJson(),
      if (questionEndsAt != null) 'questionEndsAt': questionEndsAt?.toJson(),
      'isCompleted': isCompleted,
      'totalScore': totalScore,
      if (selectedOptionIndex != null)
        'selectedOptionIndex': selectedOptionIndex,
      if (earnedPoints != null) 'earnedPoints': earnedPoints,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedPlayerQuizState$question extends _isc.UndefinedSentinel
    implements _in6mynjk.Question {
  const _UndefinedPlayerQuizState$question();
}

class _PlayerQuizStateImpl extends PlayerQuizState {
  _PlayerQuizStateImpl({
    required int quizId,
    required int totalQuestions,
    required int currentQuestionIndex,
    _in6mynjk.Question? question,
    DateTime? questionStartedAt,
    DateTime? questionEndsAt,
    required bool isCompleted,
    required int totalScore,
    int? selectedOptionIndex,
    int? earnedPoints,
  }) : super._(
         quizId: quizId,
         totalQuestions: totalQuestions,
         currentQuestionIndex: currentQuestionIndex,
         question: question,
         questionStartedAt: questionStartedAt,
         questionEndsAt: questionEndsAt,
         isCompleted: isCompleted,
         totalScore: totalScore,
         selectedOptionIndex: selectedOptionIndex,
         earnedPoints: earnedPoints,
       );

  /// Returns a shallow copy of this [PlayerQuizState]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  PlayerQuizState copyWith({
    int? quizId,
    int? totalQuestions,
    int? currentQuestionIndex,
    _in6mynjk.Question? question = const _UndefinedPlayerQuizState$question(),
    DateTime? questionStartedAt = const _isc.$UndefinedDateTime(),
    DateTime? questionEndsAt = const _isc.$UndefinedDateTime(),
    bool? isCompleted,
    int? totalScore,
    Object? selectedOptionIndex = _Undefined,
    Object? earnedPoints = _Undefined,
  }) {
    return PlayerQuizState(
      quizId: quizId ?? this.quizId,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      question: question is _isc.UndefinedSentinel
          ? this.question?.copyWith()
          : question,
      questionStartedAt: questionStartedAt is _isc.UndefinedSentinel
          ? this.questionStartedAt
          : questionStartedAt,
      questionEndsAt: questionEndsAt is _isc.UndefinedSentinel
          ? this.questionEndsAt
          : questionEndsAt,
      isCompleted: isCompleted ?? this.isCompleted,
      totalScore: totalScore ?? this.totalScore,
      selectedOptionIndex: selectedOptionIndex is int?
          ? selectedOptionIndex
          : this.selectedOptionIndex,
      earnedPoints: earnedPoints is int? ? earnedPoints : this.earnedPoints,
    );
  }
}
