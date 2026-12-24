import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/home/home_screen.dart';
import '../features/join/join_room_screen.dart';
import '../features/lobby/lobby_screen.dart';

/// Shared application routes.
///
/// Person 1 owns `/`, `/join`, and `/lobby/:roomCode`.
/// Person 2 and Person 3 will register their feature routes in coordination with Person 1.
class AppRoutes {
  static const home = '/';
  static const join = '/join';
  static const lobby = '/lobby';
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
    ],
  );
});
