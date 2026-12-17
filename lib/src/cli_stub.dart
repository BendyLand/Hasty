/// Current version of the Hasty package and CLI.
const hastyVersion = '1.0.1';

/// Returns the formatted CLI help text for the `hasty` executable.
String formatCliUsage() =>
    'Hasty v$hastyVersion — CLI commands require a `dart:io` environment.';

/// Stub entrypoint when compiled without `dart:io` (Web / Wasm).
Future<int> runHastyCli(
  List<String> args, {
  Object? logger,
  Future<void>? stopSignal,
  void Function(int port)? onServerListening,
}) async {
  throw UnsupportedError('`runHastyCli` requires `dart:io`.');
}
