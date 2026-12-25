# Quizora (`live_quiz_arena`) – Streaming Events Contract

## Transport & Channel
- Real-time updates are delivered using Serverpod 4.2.0 method streaming via `RoomEndpoint.watchRoom(Session session, int roomId)` (`Stream<RoomEvent>`).
- Events are published through `session.messages.postMessage(RoomService.channelForRoom(roomId), event)` on channel `room:<roomId>`.
- `QuizService` reuses `RoomService.channelForRoom(roomId)` so all room and quiz events share one stream per room.

## Shared Event Model (`room_event.spy.yaml`)
All real-time room updates use a single shared `RoomEvent` protocol model:

| Field | Type | Description |
| --- | --- | --- |
| `roomId` | `int` | Target room ID |
| `roomCode` | `String` | Target room code |
| `eventType` | `String` | Event name from the agreed list below |
| `participantId` | `int?` | Related participant ID (for join/leave) |
| `participantName` | `String?` | Related participant display name |
| `roomStatus` | `String?` | Current room status (`waiting`, `inProgress`, `ended`) |
| `quizId` | `int?` | Active quiz ID (P2 quiz events) |
| `questionId` | `int?` | Active question ID (`questionShown`) |
| `questionIndex` | `int?` | 0-based question index (`questionShown`, `quizEnded`) |
| `totalQuestions` | `int?` | Total questions in the quiz (P2 quiz events) |
| `genre` | `String?` | Selected quiz genre (P2 quiz events) |
| `questionEndsAt` | `DateTime?` | Server UTC deadline for the active question (`questionShown`) |
| `payloadJson` | `String?` | Optional JSON payload for P2/P3 events |
| `timestamp` | `DateTime` | Server UTC timestamp |

## Event Types & Ownership

### Person 1 – Room & Lobby Events (`room_service.dart`)
- `playerJoined` — Broadcast when a player joins a waiting room.
- `playerLeft` — Broadcast when a player or host leaves/disconnects from a room.
- `roomStarted` — Broadcast when the host starts the room via `RoomEndpoint.startRoom`.
- `roomEnded` — Broadcast when the host ends the room via `RoomEndpoint.endRoom`.

### Person 2 – Quiz Flow Events (`quiz_service.dart`)

#### `quizStarted`
Broadcast by `QuizService.startQuiz` when the host starts a pending quiz from a `waiting` room.

`QuizService.startQuiz` broadcasts events in this order:
1. `roomStarted` (`roomStatus: 'inProgress'`, `quizId`, `totalQuestions`, `genre`, `timestamp`)
2. `quizStarted` (`roomStatus: 'inProgress'`, `quizId`, `totalQuestions`, `genre`, `timestamp`)
3. `questionShown` (for question index `0`)

`quizStarted` populated fields:
- `roomId`
- `roomCode`
- `eventType` (`'quizStarted'`)
- `roomStatus` (`'inProgress'`)
- `quizId`
- `totalQuestions`
- `genre`
- `timestamp`

#### `questionShown`
Broadcast by `QuizService._buildQuestionShownEvent()` whenever a question becomes active (including the first question on `startQuiz` and subsequent questions on `nextQuestion`).

Populated fields:
- `roomId`
- `roomCode`
- `eventType` (`'questionShown'`)
- `roomStatus`
- `quizId`
- `questionId`
- `questionIndex`
- `totalQuestions`
- `genre`
- `questionEndsAt`
- `payloadJson`
- `timestamp`

`payloadJson` contains public question fields only:
```json
{
  "prompt": "...",
  "options": ["...", "...", "...", "..."],
  "timeLimitSeconds": 20,
  "points": 100
}
```

> **Security boundary:** `correctOptionIndex` and `explanation` are never included in `payloadJson` and are marked `scope=serverOnly` in `question.spy.yaml`. `QuizService.getQuestionsForQuiz(session, quizId)` is a server-side helper reserved for Person 3's scoring engine; no public endpoint exposes the complete answer key.

#### `quizEnded`
Broadcast by `QuizService.nextQuestion` (after the final question) and by `QuizService.endQuiz` (when the host ends a non-ended quiz).

Populated fields:
- `roomId`
- `roomCode`
- `eventType` (`'quizEnded'`)
- `roomStatus` (`'ended'`)
- `quizId`
- `questionIndex`
- `totalQuestions`
- `genre`
- `timestamp`

### Person 3 – Scoring, Reveal, Leaderboard & Independent Progress Endpoints
These operations are request/response Serverpod RPC endpoints (no `leaderboardUpdated` streaming event is currently broadcast):

- **Answer & Scoring (`AnswerEndpoint` / `ScoringService`):**
  - `client.answer.submitAnswer(roomId, quizId, questionId, participantId, sessionToken, selectedOptionIndex)` — Authenticates participant (`sessionToken`) or host (`hostToken`), locks the participant row (`LockMode.forUpdate`), enforces active quiz, current question in `ParticipantQuizProgress`, option range, UTC deadline, and uniqueness `(quizId, questionId, participantId)`. Scores using `question.points` (clamped `>= 0`) plus proportional `speedBonus` (up to `50`).
  - `client.answer.getQuestionReveal(roomId, questionId, participantId, sessionToken)` — Returns `QuestionReveal` (`questionId`, `prompt`, `options`, `correctOptionIndex`, `explanation`) only when permitted: global `question.endedAt != null`, `quiz.status == 'ended'`, the participant submitted an answer for that question, the participant completed the quiz or passed that question, or the participant's personal timer for that question has expired. Does not mutate `question.endedAt`.
  - `client.answer.getFinalLeaderboard(roomId, quizId, participantId, sessionToken)` — Available once `quiz.status == 'ended'`; returns ranked `List<LeaderboardEntry>` aggregated from `Answer` rows for `quizId` with tie handling (score → correct count → lowest total response time).
- **Independent Player Progress (`QuizEndpoint` / `IndependentProgressService`):**
  - `client.quiz.getMyProgress(roomId, participantId, sessionToken)` — Transactionally retrieves or creates (`ON CONFLICT DO NOTHING`) the participant's `ParticipantQuizProgress` row and returns `PlayerQuizState`.
  - `client.quiz.advanceMyQuestion(roomId, participantId, sessionToken)` — Transactionally locks the participant's `ParticipantQuizProgress` row (`LockMode.forUpdate`), verifies the player has answered or their personal timer has expired, advances to the next question or marks `isCompleted = true`, and returns the updated `PlayerQuizState`.
- **Planned:** `leaderboardUpdated` streaming event.

## Flutter Subscription & State Refresh
- **Room & Lobby (`RoomNotifier` in `room_provider.dart`):**
  - Subscribes via `client.room.watchRoom(roomId)`.
  - On `playerJoined`, `playerLeft`, `roomStarted`, or `roomEnded`, calls `refreshLobby()` to re-fetch `client.room.getRoomDetails(room.code)` and `client.room.getParticipants(room.id!)`.
- **Quiz Flow (`QuizNotifier` in `quiz_provider.dart`):**
  - Subscribes to the same `client.room.watchRoom(roomId)` stream via `_ensureSubscribed(roomId)`.
  - On `quizStarted`, `questionShown`, or `quizEnded`, calls `_refreshFromEvent(roomId)` to re-fetch `client.quiz.getActiveQuiz(roomId)` and (when `status == 'inProgress'`) `client.quiz.getCurrentQuestion(roomId)`, then synchronizes the local countdown timer from `quiz.questionEndsAt`.
- **Lobby-to-Question Transition (`LobbyScreen` in `lobby_screen.dart`):**
  - Calls `quizProvider.notifier.syncQuizState(room.id)` once the room ID is available and listens for `quizState.isQuizInProgress` to navigate connected participants to `/question/:roomCode`.
  - Host taps **Select Quiz Genre** (enabled only when `status == 'waiting'`) to visit `/genre/:roomCode` and save a pending quiz, then returns to the lobby and taps **Start Quiz Room** (which calls `quizProvider.notifier.startQuiz(...)`).
- **Answers, Reveals & Leaderboard (`AnswerNotifier` in `answer_provider.dart`):**
  - Submits answers via `client.answer.submitAnswer(...)`, loads per-question reveals via `client.answer.getQuestionReveal(...)` after submission or on demand after timeout, and loads the final leaderboard via `client.answer.getFinalLeaderboard(...)` once `quiz.status == 'ended'`.

## Reliability & Reconnection Rule
- **PostgreSQL is the source of truth.** Streaming events notify connected clients of state changes rather than replacing database reads.
- **Recovery on reconnect:**
  - Room/lobby state is recovered by calling `getRoomDetails(roomCode)` and `getParticipants(roomId)`.
  - Quiz/question state is recovered by calling `syncQuizState(roomId)` (`getActiveQuiz(roomId)` + `getCurrentQuestion(roomId)`).
