import 'package:live_quiz_arena_server/src/services/scoring_service.dart';
import 'package:test/test.dart';

void main() {
  group('ScoringService.calculateScore', () {
    test(
      'uses configured question.points as base score for correct answers',
      () {
        final result50 = ScoringService.calculateScore(
          basePoints: 50,
          isCorrect: true,
          timeLimitSeconds: 20,
          elapsedMs: 20000,
        );
        expect(result50.baseScore, 50);
        expect(result50.speedBonus, 0);
        expect(result50.totalScore, 50);

        final result250 = ScoringService.calculateScore(
          basePoints: 250,
          isCorrect: true,
          timeLimitSeconds: 20,
          elapsedMs: 0,
        );
        expect(result250.baseScore, 250);
        expect(result250.speedBonus, ScoringService.maximumSpeedBonus);
        expect(result250.totalScore, 300);
      },
    );

    test('computes proportional speed bonus from response time', () {
      final halfway = ScoringService.calculateScore(
        basePoints: 100,
        isCorrect: true,
        timeLimitSeconds: 20,
        elapsedMs: 10000,
      );
      expect(halfway.baseScore, 100);
      expect(halfway.speedBonus, 25);
      expect(halfway.totalScore, 125);
      expect(halfway.elapsedMs, 10000);

      final quarter = ScoringService.calculateScore(
        basePoints: 150,
        isCorrect: true,
        timeLimitSeconds: 20,
        elapsedMs: 5000,
      );
      expect(quarter.baseScore, 150);
      expect(quarter.speedBonus, 37);
      expect(quarter.totalScore, 187);
    });

    test(
      'awards zero base score and zero speed bonus for incorrect answers',
      () {
        final result = ScoringService.calculateScore(
          basePoints: 200,
          isCorrect: false,
          timeLimitSeconds: 20,
          elapsedMs: 1000,
        );
        expect(result.baseScore, 0);
        expect(result.speedBonus, 0);
        expect(result.totalScore, 0);
        expect(result.elapsedMs, 1000);
      },
    );

    test('clamps negative/overtime elapsedMs and negative basePoints', () {
      final negativeTime = ScoringService.calculateScore(
        basePoints: 100,
        isCorrect: true,
        timeLimitSeconds: 20,
        elapsedMs: -500,
      );
      expect(negativeTime.elapsedMs, 0);
      expect(negativeTime.speedBonus, ScoringService.maximumSpeedBonus);

      final overtime = ScoringService.calculateScore(
        basePoints: 100,
        isCorrect: true,
        timeLimitSeconds: 20,
        elapsedMs: 30000,
      );
      expect(overtime.elapsedMs, 20000);
      expect(overtime.speedBonus, 0);

      final zeroPoints = ScoringService.calculateScore(
        basePoints: 0,
        isCorrect: true,
        timeLimitSeconds: 10,
        elapsedMs: 10000,
      );
      expect(zeroPoints.baseScore, 0);
      expect(zeroPoints.totalScore, 0);

      final negativePoints = ScoringService.calculateScore(
        basePoints: -50,
        isCorrect: true,
        timeLimitSeconds: 10,
        elapsedMs: 10000,
      );
      expect(negativePoints.baseScore, 0);
      expect(negativePoints.totalScore, 0);
    });
  });

  group('ScoringService.canRevealQuestion', () {
    test(
      'blocks reveal while question is active, unanswered, and unexpired',
      () {
        expect(
          ScoringService.canRevealQuestion(
            questionEnded: false,
            quizEnded: false,
            hasSubmittedAnswer: false,
            progressCompleted: false,
            progressPastQuestion: false,
            isCurrentQuestionExpired: false,
          ),
          isFalse,
        );
      },
    );

    test('allows reveal after participant submits answer', () {
      expect(
        ScoringService.canRevealQuestion(
          questionEnded: false,
          quizEnded: false,
          hasSubmittedAnswer: true,
          progressCompleted: false,
          progressPastQuestion: false,
          isCurrentQuestionExpired: false,
        ),
        isTrue,
      );
    });

    test(
      'allows reveal when personal timer expires or player moves past question',
      () {
        expect(
          ScoringService.canRevealQuestion(
            questionEnded: false,
            quizEnded: false,
            hasSubmittedAnswer: false,
            progressCompleted: false,
            progressPastQuestion: false,
            isCurrentQuestionExpired: true,
          ),
          isTrue,
        );
        expect(
          ScoringService.canRevealQuestion(
            questionEnded: false,
            quizEnded: false,
            hasSubmittedAnswer: false,
            progressCompleted: false,
            progressPastQuestion: true,
            isCurrentQuestionExpired: false,
          ),
          isTrue,
        );
        expect(
          ScoringService.canRevealQuestion(
            questionEnded: false,
            quizEnded: false,
            hasSubmittedAnswer: false,
            progressCompleted: true,
            progressPastQuestion: false,
            isCurrentQuestionExpired: false,
          ),
          isTrue,
        );
      },
    );

    test('allows reveal when global question or quiz has ended', () {
      expect(
        ScoringService.canRevealQuestion(
          questionEnded: true,
          quizEnded: false,
          hasSubmittedAnswer: false,
          progressCompleted: false,
          progressPastQuestion: false,
          isCurrentQuestionExpired: false,
        ),
        isTrue,
      );
      expect(
        ScoringService.canRevealQuestion(
          questionEnded: false,
          quizEnded: true,
          hasSubmittedAnswer: false,
          progressCompleted: false,
          progressPastQuestion: false,
          isCurrentQuestionExpired: false,
        ),
        isTrue,
      );
    });
  });
}
