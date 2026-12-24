# Quizora (`live_quiz_arena`) – Streaming Events Contract

> **Important:** Verify the exact Serverpod streaming API (`Stream` endpoint methods / `session.messages`) against the installed `serverpod_cli` version before running `serverpod generate`.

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
| `payloadJson` | `String?` | Optional JSON payload for P2/P3 events |
| `timestamp` | `DateTime` | Server UTC timestamp |

## Agreed Event Types & Ownership
- **Person 1:**
  - `playerJoined`
  - `playerLeft`
  - `roomStarted`
  - `roomEnded`
- **Person 2:**
  - `questionStarted`
  - `questionEnded`
- **Person 3:**
  - `leaderboardUpdated`

## Reliability Rule
- PostgreSQL is the source of truth.
- Streaming notifies connected clients of state changes; on reconnect, clients re-fetch `getRoomDetails` and `getParticipants` to recover the latest state.
