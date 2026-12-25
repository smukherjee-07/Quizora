import 'dart:io';

import 'src/generated/serverpod.dart';

/// Entrypoint for the Quizora Serverpod 4.2.0 server.
Future<void> run(List<String> args) async {
  final pod = Serverpod(args);

  pod.webServer.addRoute(
    FlutterRoute(
      Directory('web/app'),
      enableWasmHeaders: false,
    ),
  );

  await pod.start();
}