import 'dart:io';

import 'package:hasty/src/argparse.dart';
import 'package:mason_logger/mason_logger.dart';

/// Current version of the Hasty package and CLI.
const hastyVersion = '0.0.4';

/// Returns the formatted CLI help text for the `hasty` executable.
String formatCliUsage() =>
    '''
Hasty v$hastyVersion — SwiftUI-inspired static site generator for Dart.

Usage:
  hasty <target.dart> [target-flags...]   Execute a Hasty site/page build script
  hasty build <target.dart> [flags...]    Alias for running a target build script
  hasty serve [dir] [--port=8080]         Serve generated static files locally
  hasty --version, -v                     Print Hasty version
  hasty --help, -h                        Show this usage information

Examples:
  hasty example/hasty_example.dart
  hasty example/hasty_example.dart --output dist --minify
  hasty serve build --port 8080''';

/// Entrypoint logic for the `hasty` CLI binary. Returns a process exit code.
Future<int> runHastyCli(List<String> args, {Logger? logger}) async {
  final log = logger ?? Logger();

  if (args.isEmpty) {
    log.info(formatCliUsage());
    return 64;
  }

  final first = args.first;
  if (first == '--help' || first == '-h' || first == 'help') {
    log.info(formatCliUsage());
    return 0;
  }

  if (first == '--version' || first == '-v' || first == 'version') {
    log.info('hasty $hastyVersion');
    return 0;
  }

  if (first == 'serve') {
    return _runServeCommand(args.sublist(1), log);
  }

  final int targetIndex = first == 'build' ? 1 : 0;
  if (targetIndex >= args.length) {
    log.err('Missing target `.dart` script path after `build`.');
    log.info(formatCliUsage());
    return 64;
  }

  final targetPath = args[targetIndex];
  final forwardedArgs = args.sublist(targetIndex + 1);
  final targetFile = File(targetPath);

  if (!targetFile.existsSync()) {
    log.err("Target script '$targetPath' does not exist.");
    return 1;
  }

  final resolvedExec = Platform.resolvedExecutable;
  final execName = resolvedExec.split(Platform.pathSeparator).last;
  final dartBin = (execName == 'dart' || execName == 'dart.exe')
      ? resolvedExec
      : 'dart';

  try {
    final process = await Process.start(dartBin, [
      'run',
      targetPath,
      ...forwardedArgs,
    ], mode: ProcessStartMode.inheritStdio);
    return await process.exitCode;
  } on ProcessException catch (e) {
    log.err(
      "Failed to invoke `$dartBin run $targetPath`: ${e.message}. "
      'Ensure the Dart SDK is installed and available on your PATH.',
    );
    return 127;
  }
}

Future<int> _runServeCommand(List<String> args, Logger log) async {
  String dirPath = 'build';
  final flagArgs = <String>[];

  for (var i = 0; i < args.length; i++) {
    final token = args[i];
    if (!token.startsWith('-') &&
        !token.contains('=') &&
        !token.contains(':') &&
        (i == 0 || (args[i - 1] != '--port' && args[i - 1] != '-p'))) {
      dirPath = token;
    } else {
      flagArgs.add(token);
    }
  }

  final parser = Parser()
    ..register(
      '--port',
      'Port to listen on',
      type: int,
      defaultsTo: 8080,
      aliases: ['-p', 'port'],
    )
    ..register(
      '--host',
      'Host address to bind',
      type: String,
      defaultsTo: 'localhost',
    );

  try {
    parser.parse(flagArgs);
  } on ArgParseException catch (e) {
    log.err(e.message);
    return 64;
  }

  final dir = Directory(dirPath);
  if (!dir.existsSync()) {
    log.err("Directory '$dirPath' does not exist. Build your site first.");
    return 1;
  }

  final host = parser.option<String>('--host')!;
  final port = parser.option<int>('--port')!;
  final rootPath = dir.absolute.path;
  final normalizedRoot = rootPath.endsWith(Platform.pathSeparator)
      ? rootPath
      : '$rootPath${Platform.pathSeparator}';

  final server = await HttpServer.bind(host, port);
  log.success(
    'Serving $dirPath at http://$host:${server.port} (Ctrl+C to stop)',
  );

  await for (final request in server) {
    var reqPath = Uri.decodeComponent(request.uri.path);
    if (reqPath.endsWith('/')) reqPath = '${reqPath}index.html';
    if (reqPath.startsWith('/')) reqPath = reqPath.substring(1);

    final candidate = File('$rootPath/$reqPath').absolute;
    // Prevent directory traversal or sibling prefix collisions outside rootPath.
    if (candidate.path != rootPath &&
        !candidate.path.startsWith(normalizedRoot)) {
      request.response
        ..statusCode = HttpStatus.forbidden
        ..write('403 Forbidden');
      await request.response.close();
      continue;
    }

    File fileToServe = candidate;
    if (!fileToServe.existsSync() && Directory(candidate.path).existsSync()) {
      fileToServe = File('${candidate.path}/index.html');
    }

    if (fileToServe.existsSync()) {
      request.response.headers.contentType = _contentTypeFor(fileToServe.path);
      await request.response.addStream(fileToServe.openRead());
    } else {
      request.response
        ..statusCode = HttpStatus.notFound
        ..write('404 Not Found: ${request.uri.path}');
    }
    await request.response.close();
  }
  return 0;
}

ContentType _contentTypeFor(String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.html') || lower.endsWith('.htm')) {
    return ContentType.html;
  }
  if (lower.endsWith('.css')) {
    return ContentType('text', 'css', charset: 'utf-8');
  }
  if (lower.endsWith('.js') || lower.endsWith('.mjs')) {
    return ContentType('application', 'javascript', charset: 'utf-8');
  }
  if (lower.endsWith('.json')) {
    return ContentType.json;
  }
  if (lower.endsWith('.xml')) {
    return ContentType('application', 'xml', charset: 'utf-8');
  }
  if (lower.endsWith('.svg')) {
    return ContentType('image', 'svg+xml');
  }
  if (lower.endsWith('.png')) {
    return ContentType('image', 'png');
  }
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
    return ContentType('image', 'jpeg');
  }
  if (lower.endsWith('.webp')) {
    return ContentType('image', 'webp');
  }
  if (lower.endsWith('.ico')) {
    return ContentType('image', 'x-icon');
  }
  return ContentType.binary;
}
