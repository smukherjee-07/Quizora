# Quizora (`live_quiz_arena`) – API Contract

> **Note:** Endpoint signatures are exposed to Flutter via the generated `live_quiz_arena_client` package after running `serverpod generate`.

## Person 1 – `RoomEndpoint` (`room_endpoint.dart`)

### `createRoom(String hostName)`
- **Input:** `hostName` (trimmed, 2–24 chars)
- **Behavior:**
  - Generates a unique 6-character alphanumeric room code.
  - Creates `Room` (`status: 'waiting'`) and host `Participant` (`isHost: true`) inside a database transaction.
  - Links `room.hostParticipantId` to the created host `Participant`.
- **Returns:** `Room` + host `Participant` (including server-issued `sessionToken` / `hostToken` for authenticated host actions).

### `joinRoom(String roomCode, String playerName)`
- **Input:** `roomCode` (case-insensitive, normalized uppercase), `playerName` (trimmed, 2–24 chars)
- **Validation:**
  - Room must exist and have `status == 'waiting'`. Rejects `inProgress` or `ended` rooms.
  - Rejects duplicate `playerName` in the same room.
- **Behavior:**
  - Inserts `Participant` (`isHost: false`, `score: 0`).
  - Broadcasts `playerJoined` room event to connected clients.
- **Returns:** `Participant` (with server-issued `sessionToken`).

### `getRoomDetails(String roomCode)`
- **Returns:** Current `Room` record (with `hostToken` redacted/omitted from public payloads) or `null`.

### `getParticipants(int roomId)`
- **Returns:** Ordered list of `Participant` records in the room (with `sessionToken` redacted).

### `startRoom(int roomId, String hostToken)`
- **Validation:** Verifies `hostToken` matches `room.hostToken` and `room.status == 'waiting'`.
- **Behavior:** Transitions `room.status` to `'inProgress'`, sets `startedAt`, broadcasts `roomStarted`.

### `endRoom(int roomId, String hostToken)`
- **Validation:** Verifies `hostToken` matches `room.hostToken` and `room.status != 'ended'`.
- **Behavior:** Transitions `room.status` to `'ended'`, sets `endedAt`, broadcasts `roomEnded`.

### `leaveRoom(int roomId, int participantId, String sessionToken)`
- **Validation:** Verifies `sessionToken` matches the participant.
- **Behavior:** Marks participant disconnected (or removes if waiting) and broadcasts `playerLeft`.

---

## Person 2 – `QuizEndpoint` (Reserved)
Owned by P2 (`quiz_endpoint.dart`).

## Person 3 – `AnswerEndpoint` (Reserved)
Owned by P3 (`answer_endpoint.dart`).
