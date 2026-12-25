import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/genre/genre_selection_screen.dart';
import '../features/home/home_screen.dart';
import '../features/join/join_room_screen.dart';
import '../features/lobby/lobby_screen.dart';
import '../features/question/question_screen.dart';

/// Shared application routes.
///
/// Person 1 owns `/`, `/join`, and `/lobby/:roomCode`.
/// Person 2 owns `/genre/:roomCode` and `/question/:roomCode`, registered here
/// in coordination with Person 1.
/// Person 3 will register result/leaderboard routes in coordination with Person 1.
class AppRoutes {
  static const home = '/';
  static const join = '/join';
  static const lobby = '/lobby';
  static const genre = '/genre';
  static const question = '/question';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.join,
        name: 'join',
        builder: (context, state) {
          final prefilledCode = state.uri.queryParameters['code'];
          return JoinRoomScreen(initialRoomCode: prefilledCode);
        },
      ),
      GoRoute(
        path: '${AppRoutes.lobby}/:roomCode',
        name: 'lobby',
        builder: (context, state) {
          final roomCode = state.pathParameters['roomCode'] ?? '';
          return LobbyScreen(roomCode: roomCode);
        },
      ),
      GoRoute(
        path: '${AppRoutes.genre}/:roomCode',
        name: 'genre',
        builder: (context, state) {
          final roomCode = state.pathParameters['roomCode'] ?? '';
          return GenreSelectionScreen(
            roomCode: roomCode,
            onQuizStarted: () => context.go('${AppRoutes.question}/$roomCode'),
            onBackToLobby: () => context.go('${AppRoutes.lobby}/$roomCode'),
          );
        },
      ),
      GoRoute(
        path: '${AppRoutes.question}/:roomCode',
        name: 'question',
        builder: (context, state) {
          final roomCode = state.pathParameters['roomCode'] ?? '';
          return QuestionScreen(
            roomCode: roomCode,
            onBackToLobby: () => context.go('${AppRoutes.lobby}/$roomCode'),
          );
        },
      ),
    ],
  );
});
