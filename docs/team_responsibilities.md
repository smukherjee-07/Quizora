# Quizora (`live_quiz_arena`) – Team Responsibilities

## Person 1 (Room Management, Lobby & Initial Infrastructure)
- **Git Branch:** `feature/rooms-lobby`
- **Backend:** `room.spy.yaml`, `participant.spy.yaml`, `room_endpoint.dart`, `room_service.dart`
- **Frontend:** `core/`, `room_provider.dart`, `features/home/`, `features/join/`, `features/lobby/`
- **Shared Coordination:** `main.dart`, `room_event.spy.yaml`, `docs/`, `README.md`

## Person 2 (Quiz Management & Question Flow)
- **Git Branch:** `feature/quiz-flow`
- **Backend:** `quiz.spy.yaml`, `question.spy.yaml`, `quiz_endpoint.dart`, `quiz_service.dart`, `question_bank.dart`
- **Frontend:** `quiz_provider.dart`, `features/genre/`, `features/question/`

## Person 3 (Answer Submission, Scoring & Leaderboard)
- **Git Branch:** `feature/scoring-leaderboard`
- **Backend:** `answer.spy.yaml`, `answer_endpoint.dart`, `scoring_service.dart`
- **Frontend:** `leaderboard_provider.dart`, `features/result/`, `features/leaderboard/`

## Collaboration Rules
1. Do not modify another person's owned files without approval.
2. Coordinate with Person 1 before editing shared files (`room_event.spy.yaml`, `main.dart`, `docs/`).
3. Never manually edit generated files (`live_quiz_arena_client`, `lib/src/generated/`).
4. Never push unfinished work directly to `main`; use feature branches and Pull Requests.
