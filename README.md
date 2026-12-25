<a id="top"></a>

<div align="center">

# Quizora

### A real-time multiplayer quiz arena where every player moves at their own pace.

*Host a room, share the code, race the clock.*

[![Live Demo](https://img.shields.io/badge/Live_Demo-quizora.serverpod.space-111827?style=for-the-badge)](https://quizora.serverpod.space/)

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Serverpod](https://img.shields.io/badge/Serverpod-4.2.0-0F766E?style=flat-square)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16-4169E1?style=flat-square&logo=postgresql&logoColor=white)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow?style=flat-square)](LICENSE)

[**Live Demo**](https://quizora.serverpod.space/) &nbsp;·&nbsp;
[**Features**](#-features) &nbsp;·&nbsp;
[**Architecture**](#-architecture) &nbsp;·&nbsp;
[**Getting Started**](#-getting-started) &nbsp;·&nbsp;
[**Roadmap**](#-limitations-and-roadmap)

</div>

---

## ✨ About the Project

**Quizora** is a multiplayer quiz app built with **Flutter** and **Serverpod**. A host creates a room, players join with a 6-character code, and everyone answers against their own timer. Faster correct answers earn more points.

- **Live demo:** [quizora.serverpod.space](https://quizora.serverpod.space/)
- **Backend API:** `https://quizora.api.serverpod.space/`

## 🎮 Features

| Feature | What you get |
| :-- | :-- |
| **Rooms** | Create or join with a 6-character code, up to 200 participants |
| **Easy sharing** | Copy the code or show it as a QR code |
| **Live lobby** | See players join and leave in real time |
| **Quiz setup** | Science, Technology or History; 3 or 5 questions; 10 to 45 seconds each |
| **Own pace** | Each player has a personal question and countdown |
| **Speed scoring** | Up to 50 bonus points for quick correct answers |
| **Answer reveal** | Correct answer and explanation after you answer or time runs out |
| **Leaderboard** | Final ranking once the host ends the quiz |
| **Themes** | Light and dark, following the system setting |

## 📸 Screenshots

| Home | Lobby | Question | Leaderboard |
| :--: | :--: | :--: | :--: |
| _Coming soon_ | _Coming soon_ | _Coming soon_ | _Coming soon_ |

## 🕹 How a Game Works

1. **Host** enters a name and creates a room.
2. **Players** join with the room code.
3. **Host** picks a genre and settings, then starts the quiz.
4. **Everyone**, host included, answers at their own pace.
5. **Host** ends the quiz, and the leaderboard appears.

```mermaid
sequenceDiagram
    actor H as Host
    actor P as Player
    participant S as Server
    H->>S: createRoom
    P->>S: joinRoom (code)
    S-->>H: playerJoined
    H->>S: selectGenre, startQuiz
    S-->>P: quizStarted
    loop Each question, per participant
        P->>S: getMyProgress / advanceMyQuestion
        P->>S: submitAnswer
        P->>S: getQuestionReveal
    end
    H->>S: endQuiz
    S-->>P: quizEnded
    P->>S: getFinalLeaderboard
```

## ⏱ Independent Progression

The room shares one quiz, but **not one clock**.

- The server keeps a progress record for each participant: current question and deadline.
- Your first timer starts when your progress record is first requested.
- You can move on only after answering **or** when your timer expires.
- Finishing early does not end the quiz for others.
- The quiz stays open until the host ends it.

## 🏆 Scoring

For a **correct** answer:

```text
speedBonus = floor(50 × remainingMs / totalMs)
score      = question points + speedBonus
```

Wrong or missing answers score **0**. Every built-in question is worth 100 points, so one answer earns at most 150.

> **Example:** with a 20-second limit, a correct answer after 5 seconds earns 100 + 37 = **137**.

Time is measured on the server, and late or duplicate answers are rejected. Ties are broken by more correct answers, then lower total response time. Players still level share a rank.

---

## 🏗 Architecture

```mermaid
flowchart LR
    subgraph App["Flutter app"]
        UI["Screens"] --> PR["Riverpod providers"]
    end
    PR --> CL["Generated client"]
    CL -->|"RPC calls"| EP["Endpoints"]
    EP -->|"room event stream"| CL
    subgraph Server["Serverpod server"]
        EP --> SV["Services"]
    end
    SV --> DB[("PostgreSQL")]
```

| Component | Responsibility |
| :-- | :-- |
| [`live_quiz_arena_flutter`](live_quiz_arena_flutter/) | App UI, with Android, Web and Windows scaffolding |
| [`live_quiz_arena_client`](live_quiz_arena_client/) | **Generated** client and protocol classes |
| [`live_quiz_arena_server`](live_quiz_arena_server/) | Endpoints, game logic, persistence, cloud config |
| [`docs`](docs/) | Contracts and team ownership |

Events tell clients that something changed. Clients then re-read the current state from the server, with PostgreSQL as the source of truth.

## 🛠 Built With

| Technology | Purpose |
| :-- | :-- |
| Flutter (3.44.4+) and Dart (3.12.2+) | Cross-platform app |
| Riverpod | State management |
| go_router | Navigation |
| flutter_animate, qr_flutter | Animations and QR codes |
| Serverpod 4.2.0 | API, streaming and ORM |
| PostgreSQL | Data storage |
| Docker Compose | Local database |
| Serverpod Cloud | Hosting |

## 📂 Repository Structure

<details>
<summary><b>Expand the project tree</b></summary>

```text
Quizora/
├── docs/                      # Contracts and ownership
├── live_quiz_arena_client/    # Generated, do not edit
│   └── lib/src/protocol/
├── live_quiz_arena_flutter/
│   ├── lib/
│   │   ├── core/              # Router, theme, server client
│   │   ├── features/          # home, join, lobby, genre, question
│   │   ├── providers/         # room, quiz, answer
│   │   └── main.dart
│   ├── android/
│   ├── web/
│   └── windows/
└── live_quiz_arena_server/
    ├── bin/main.dart          # Entry point
    ├── config/                # Per-environment settings
    ├── lib/src/
    │   ├── endpoints/         # API entry points
    │   ├── services/          # Business logic
    │   ├── models/            # *.spy.yaml definitions
    │   └── generated/         # Generated, do not edit
    ├── migrations/            # Database schema history
    ├── test/
    ├── docker-compose.yaml
    └── scloud.yaml
```

</details>

## 📡 API and Documentation

<details>
<summary><b>Endpoint methods</b></summary>

| Endpoint | Methods |
| :-- | :-- |
| `room` | `createRoom`, `joinRoom`, `getRoomDetails`, `getParticipants`, `startRoom`, `endRoom`, `leaveRoom`, `watchRoom` (stream) |
| `quiz` | `getAvailableGenres`, `selectGenre`, `startQuiz`, `nextQuestion`, `endQuiz`, `getActiveQuiz`, `getCurrentQuestion`, `getMyProgress`, `advanceMyQuestion` |
| `answer` | `submitAnswer`, `getQuestionReveal`, `getFinalLeaderboard` |

The app starts games with `quiz.startQuiz` and moves players with `advanceMyQuestion`. `nextQuestion` belongs to the earlier shared-question flow.

There are no user accounts. The server issues a token per participant, plus a host token per room.

</details>

| Document | What is inside | Note |
| :-- | :-- | :-- |
| [API Contract](docs/api_contract.md) | Room endpoint inputs and rules | Quiz and answer sections are still marked reserved |
| [Database Schema](docs/database_schema.md) | `room` and `participant` columns, table ownership | Other tables: see [`models/`](live_quiz_arena_server/lib/src/models/) |
| [Streaming Events](docs/streaming_events.md) | Event types, payloads, reconnect rules | |
| [Team Responsibilities](docs/team_responsibilities.md) | Ownership and collaboration rules | Some listed frontend files do not exist yet |

---

## 🚀 Getting Started

The fastest way to try Quizora is the **[live demo](https://quizora.serverpod.space/)**. To run it locally, follow the steps below.

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) 3.44.4 or later (includes Dart 3.12.2)
- [Docker](https://docs.docker.com/get-docker/) with Compose
- [Git](https://git-scm.com/)
- Serverpod CLI, matching version 4.2.0: `dart install serverpod_cli`

### Installation

```bash
git clone https://github.com/smukherjee-07/quizora.git
cd quizora/live_quiz_arena_server
dart pub get
cp config/passwords.yaml.example config/passwords.yaml
```

### Environment Configuration

Edit `config/passwords.yaml`. In the `development` section, copy the database and Redis passwords from the `postgres` and `redis` services in `docker-compose.yaml`, and choose any local `serviceSecret`. Never commit this file.

| Setting | Local value |
| :-- | :-- |
| API server | `http://localhost:8080` |
| Insights server | port `8081` |
| Web server | port `8082` |
| PostgreSQL | port `8090`, database `live_quiz_arena` |
| Redis | port `8091`, disabled in the server config |

The app reads the backend address from the `SERVERPOD_HOST` compile-time value. It defaults to `http://localhost:8080/`.

### Running the Application

**1. Start the database and server** (from `live_quiz_arena_server/`):

```bash
docker compose up -d postgres
dart bin/main.dart --role maintenance --apply-migrations
dart bin/main.dart
```

**2. Start the app** (in a second terminal):

```bash
cd live_quiz_arena_flutter
flutter pub get
flutter run -d chrome
```

For an Android emulator, point the app at your host machine:

```bash
flutter run --dart-define=SERVERPOD_HOST=http://10.0.2.2:8080/
```

On a physical device, use your computer's LAN IP instead.

> After changing a `.spy.yaml` model or an endpoint, run `serverpod generate` in `live_quiz_arena_server/`.

## 🧪 Testing and Validation

```bash
cd live_quiz_arena_server
dart test test/scoring_service_test.dart
```

These unit tests cover score calculation and answer-reveal rules. There are no endpoint, integration or Flutter tests yet.

For static checks, run `dart analyze` in the server folder and `flutter analyze` in the app folder.

## ☁ Serverpod Cloud Deployment

The project ID is `quizora`. With the [Cloud CLI](https://docs.serverpod.dev/cloud/getting-started/installation) installed and signed in:

```bash
cd live_quiz_arena_server
serverpod cloud deploy
```

Before uploading, [`scloud.yaml`](live_quiz_arena_server/scloud.yaml) runs:

1. `serverpod generate`
2. `serverpod run flutter_build`

The `flutter_build` script in [`pubspec.yaml`](live_quiz_arena_server/pubspec.yaml) builds the web app against `https://quizora.api.serverpod.space/` and writes it to `web/app`, which the server serves.

Deploying to your own project? Change the project ID and that API address. Cloud manages database passwords, so none belong in the repository.

---

## 👥 Team Responsibilities

| Role | Area |
| :-- | :-- |
| **Soumallaya Mukherjee** | Rooms, lobby, core infrastructure |
| **Achyut Roy** | Quiz management and question flow |
| **Satyam Singh** | Answers, scoring, leaderboard |

Branches and file ownership are in [Team Responsibilities](docs/team_responsibilities.md).

## 🧭 Limitations and Roadmap

### Current Limitations

- Only 3 genres, with 5 built-in questions each.
- The app does not save sessions, so reloading loses your place in the room.
- The host has to end the quiz manually.
- Room details, participant lists and the event stream can be read without a token.

### Proposed Work

> None of this is implemented yet.

- [ ] Live leaderboard updates (`leaderboardUpdated` event)
- [ ] Session restore and rejoin
- [ ] Larger question bank and server-side AI generation
- [ ] Automatic quiz end when everyone finishes
- [ ] Endpoint, integration and widget tests

## 📄 License

Distributed under the MIT License. See [`LICENSE`](LICENSE).

## 📬 Contact

**Soumallaya Mukherjee** · [@smukherjee-07](https://github.com/smukherjee-07)

Found a bug or have an idea? [Open an issue](https://github.com/smukherjee-07/quizora/issues).

<p align="right">(<a href="#top">back to top</a>)</p>
