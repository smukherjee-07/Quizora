import 'src/generated/serverpod.dart';

/// Entrypoint for the Quizora Serverpod 4.2.0 server.
///
/// Run `serverpod generate` before starting this server so `src/generated/serverpod.dart`
/// is generated.
Future<void> run(List<String> args) async {
  final pod = Serverpod(args);
  await pod.start();
}
