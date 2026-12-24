# Quizora (`live_quiz_arena`)

Multiplayer real-time quiz application built with **Flutter**, **Riverpod**, **go_router**, and **Serverpod**.

## Project Structure
- `live_quiz_arena_server/` — Serverpod backend (models, services, endpoints)
- `live_quiz_arena_client/` — Generated Serverpod client (generated via `serverpod generate`)
- `live_quiz_arena_flutter/` — Flutter Material 3 client application
- `docs/` — Agreed database, API, streaming, and team ownership contracts

## Team Branches
- `main` — Verified base project
- `feature/rooms-lobby` — Person 1 (Rooms, Lobby, Core Infrastructure)
- `feature/quiz-flow` — Person 2 (Quiz & Question Flow)
- `feature/scoring-leaderboard` — Person 3 (Answers, Scoring & Leaderboard)

## Next Steps (Once Environment is Ready)
1. Ensure Docker Desktop is running and `flutter`, `dart`, and `serverpod_cli` are installed.
2. Run `serverpod generate` in `live_quiz_arena_server/` to generate protocol & `live_quiz_arena_client`.
3. Run `docker compose up -d` in `live_quiz_arena_server/` to start PostgreSQL/Redis.
4. Create & apply database migrations (`serverpod create-migration` / `dart bin/main.dart --apply-migrations`).
5. Run `flutter pub get` in `live_quiz_arena_flutter/` and launch the app.
