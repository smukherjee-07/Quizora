import 'package:live_quiz_arena_server/src/services/ai_question_service.dart';
import 'package:live_quiz_arena_server/src/services/question_bank.dart';
import 'package:live_quiz_arena_server/src/services/quiz_service.dart';
import 'package:test/test.dart';

AiQuestionDraft _draft(String prompt) => AiQuestionDraft(
  prompt: prompt,
  options: const ['A', 'B', 'C', 'D'],
  correctOptionIndex: 0,
  explanation: 'Because A.',
);

void main() {
  group('QuestionBank.getFallbackQuestions', () {
    test('returns empty list for custom genres with no static bucket', () {
      expect(
        QuestionBank.getFallbackQuestions(genre: 'Anime', limit: 5, seed: 42),
        isEmpty,
      );
      expect(
        QuestionBank.getFallbackQuestions(
          genre: 'Dart Async',
          limit: 3,
          seed: 7,
        ),
        isEmpty,
      );
    });

    test(
      'returns only matching preset questions and never spills across genres',
      () {
        for (final preset in QuestionBank.availableGenres) {
          final questions = QuestionBank.getFallbackQuestions(
            genre: preset,
            limit: 10,
            seed: 1,
          );
          expect(questions, isNotEmpty);
          expect(
            questions.every((q) => q.genre == preset),
            isTrue,
            reason: 'Fallback for "$preset" must never include other genres.',
          );
        }
      },
    );
  });

  group('QuizService.resolveQuestions', () {
    test(
      'accepts custom genre when Gemini returns enough unique questions',
      () {
        final result = QuizService.resolveQuestions(
          genre: 'Anime',
          requestedCount: 2,
          aiDrafts: [_draft('Who is Naruto?'), _draft('Who is Luffy?')],
          fallbackTemplates: QuestionBank.getQuestionsForGenre('science'),
        );
        expect(result, hasLength(2));
        expect(result.every((q) => q.source == 'gemini'), isTrue);
      },
    );

    test('rejects custom genre when Gemini returns zero questions', () {
      expect(
        () => QuizService.resolveQuestions(
          genre: 'Anime',
          requestedCount: 3,
          aiDrafts: const [],
          fallbackTemplates: QuestionBank.getQuestionsForGenre('science'),
        ),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            QuizService.generationFailedMessage,
          ),
        ),
      );
    });

    test(
      'rejects custom genre when Gemini returns fewer questions than requested',
      () {
        expect(
          () => QuizService.resolveQuestions(
            genre: 'Anime',
            requestedCount: 3,
            aiDrafts: [_draft('Who is Naruto?'), _draft('Who is Luffy?')],
            fallbackTemplates: QuestionBank.getQuestionsForGenre('history'),
          ),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              QuizService.generationFailedMessage,
            ),
          ),
        );
      },
    );

    test(
      'rejects custom genre when duplicate AI prompts reduce count below requested',
      () {
        expect(
          () => QuizService.resolveQuestions(
            genre: 'Anime',
            requestedCount: 2,
            aiDrafts: [_draft('Same question?'), _draft('same question?')],
            fallbackTemplates: const [],
          ),
          throwsA(
            isA<StateError>().having(
              (e) => e.message,
              'message',
              QuizService.generationFailedMessage,
            ),
          ),
        );
      },
    );

    test('allows static fallback only for matching preset genre', () {
      final result = QuizService.resolveQuestions(
        genre: 'science',
        requestedCount: 3,
        aiDrafts: [_draft('AI Science Q1')],
        fallbackTemplates: [
          ...QuestionBank.getQuestionsForGenre('history', limit: 2),
          ...QuestionBank.getQuestionsForGenre('science', limit: 3),
        ],
      );
      expect(result, hasLength(3));
      expect(result[0].source, 'gemini');
      expect(result[1].source, 'static');
      expect(result[2].source, 'static');
      expect(
        result
            .skip(1)
            .every(
              (q) => QuestionBank.getQuestionsForGenre('science').any(
                (s) => s.prompt == q.prompt,
              ),
            ),
        isTrue,
      );
    });

    test(
      'preset genre uses full static fallback when Gemini returns empty',
      () {
        final result = QuizService.resolveQuestions(
          genre: 'technology',
          requestedCount: 3,
          aiDrafts: const [],
          fallbackTemplates: QuestionBank.getFallbackQuestions(
            genre: 'technology',
            limit: 3,
            seed: 9,
          ),
        );
        expect(result, hasLength(3));
        expect(result.every((q) => q.source == 'static'), isTrue);
      },
    );
  });
}
