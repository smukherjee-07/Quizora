import 'package:live_quiz_arena_client/live_quiz_arena_client.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

/// Global Serverpod client instance initialized in `main.dart`.
late final Client client;

/// Initializes the Serverpod client.
///
/// Override `SERVERPOD_HOST` via `--dart-define=SERVERPOD_HOST=http://10.0.2.2:8080/`
/// when running on an Android emulator or a physical device on the LAN.
void initializeServerpodClient() {
  const serverUrl = String.fromEnvironment(
    'SERVERPOD_HOST',
    defaultValue: 'http://localhost:8080/',
  );

  client = Client(
    serverUrl,
    connectionTimeout: const Duration(seconds: 60),
  )..connectivityMonitor = FlutterConnectivityMonitor();
}
