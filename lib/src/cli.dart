import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:hasty/src/argparse.dart';
import 'package:mason_logger/mason_logger.dart';

/// Current version of the Hasty package and CLI.
const hastyVersion = '1.0.1';

const _liveReloadSnippet =
    '<script>'
    "(() => { const es = new EventSource('/__hasty_reload');"
    " es.onmessage = (e) => { if (e.data === 'reload') location.reload(); }; })();"
    '</script>';

/// Returns the formatted CLI help text for the `hasty` executable.
String formatCliUsage() =>
    '''
Hasty v$hastyVersion — SwiftUI-inspired static site generator for Dart.

Usage:
  hasty <target.dart> [target-flags...]     Execute a Hasty site/page build script
  hasty build <target.dart> [flags...]      Alias for running a target build script
  hasty dev <target.dart> [options]         Watch files, rebuild, and live-reload browser
  hasty serve [dir] [--port=8080] [--host]  Serve generated static files locally
  hasty init [dir] [--template=minimal]     Scaffold a new Hasty project (minimal|blog|docs)
  hasty --version, -v                       Print Hasty version
  hasty --help, -h                          Show this usage information

Examples:
  hasty init my_site --template blog
  hasty dev site.dart --port 8080
  hasty example/hasty_example.dart --output dist --minify
  hasty serve build --port 8080''';

/// Entrypoint logic for the `hasty` CLI binary. Returns a process exit code.
///
/// Optional [stopSignal] stops long-running `serve` or `dev` commands cleanly
/// (useful for programmatic integration and automated tests).
Future<int> runHastyCli(
  List<String> args, {
  Logger? logger,
  Future<void>? stopSignal,
  void Function(int port)? onServerListening,
}) async {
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
    return _runServeCommand(
      args.sublist(1),
      log,
      stopSignal: stopSignal,
      onListening: onServerListening,
    );
  }

  if (first == 'dev') {
    return _runDevCommand(
      args.sublist(1),
      log,
      stopSignal: stopSignal,
      onListening: onServerListening,
    );
  }

  if (first == 'init' || first == 'create') {
    return _runInitCommand(args.sublist(1), log);
  }

  final int targetIndex = first == 'build' ? 1 : 0;
  if (targetIndex >= args.length) {
    log.err('Missing target `.dart` script path after `build`.');
    log.info(formatCliUsage());
    return 64;
  }

  final targetPath = args[targetIndex];
  final forwardedArgs = args.sublist(targetIndex + 1);
  return _invokeDartScript(targetPath, forwardedArgs, log);
}

String _resolveDartExecutable() {
  final resolvedExec = Platform.resolvedExecutable;
  final execName = resolvedExec.split(Platform.pathSeparator).last;
  return (execName == 'dart' || execName == 'dart.exe') ? resolvedExec : 'dart';
}

Future<int> _invokeDartScript(
  String targetPath,
  List<String> forwardedArgs,
  Logger log, {
  bool inheritStdio = true,
}) async {
  final targetFile = File(targetPath);
  if (!targetFile.existsSync()) {
    log.err("Target script '$targetPath' does not exist.");
    return 1;
  }

  final dartBin = _resolveDartExecutable();
  try {
    if (inheritStdio) {
      final process = await Process.start(dartBin, [
        'run',
        targetPath,
        ...forwardedArgs,
      ], mode: ProcessStartMode.inheritStdio);
      return await process.exitCode;
    } else {
      final result = await Process.run(dartBin, [
        'run',
        targetPath,
        ...forwardedArgs,
      ]);
      if (result.exitCode != 0) {
        final errOut = '${result.stderr}'.trim();
        if (errOut.isNotEmpty) log.err(errOut);
      }
      return result.exitCode;
    }
  } on ProcessException catch (e) {
    log.err(
      "Failed to invoke `$dartBin run $targetPath`: ${e.message}. "
      'Ensure the Dart SDK is installed and available on your PATH.',
    );
    return 127;
  }
}

/// Starts Hasty's static HTTP server serving [dirPath] on `[host]:[port]`.
///
/// When [liveReload] is `true`, serves an SSE stream at `/__hasty_reload`
/// driven by [reloadEvents] and injects a lightweight reload listener into
/// HTML responses in memory.
Future<HttpServer> startStaticServer({
  required String dirPath,
  String host = 'localhost',
  int port = 8080,
  bool liveReload = false,
  Stream<void>? reloadEvents,
}) async {
  final dir = Directory(dirPath);
  final rootPath = dir.absolute.path;
  final normalizedExactRoot = _normalizeFsPath(rootPath, isDir: false);
  final normalizedRootCheck = _normalizeFsPath(rootPath, isDir: true);

  final server = await HttpServer.bind(host, port);
  final sseClients = <HttpResponse>{};

  final reloadSub = reloadEvents?.listen((_) {
    final stale = <HttpResponse>[];
    for (final client in sseClients) {
      try {
        client.write('data: reload\n\n');
      } catch (_) {
        stale.add(client);
      }
    }
    for (final s in stale) {
      sseClients.remove(s);
    }
  });

  unawaited(
    server
        .forEach((request) async {
          final rawPath = request.uri.path;
          if (liveReload && rawPath == '/__hasty_reload') {
            request.response.bufferOutput = false;
            request.response.headers
              ..set(HttpHeaders.contentTypeHeader, 'text/event-stream')
              ..set(HttpHeaders.cacheControlHeader, 'no-cache')
              ..set(HttpHeaders.connectionHeader, 'keep-alive');
            request.response.write(': connected\n\n');
            sseClients.add(request.response);
            unawaited(
              request.response.done.whenComplete(
                () => sseClients.remove(request.response),
              ),
            );
            return;
          }

          String reqPath;
          try {
            reqPath = Uri.decodeComponent(rawPath);
          } on ArgumentError {
            request.response
              ..statusCode = HttpStatus.badRequest
              ..write('400 Bad Request');
            await request.response.close();
            return;
          }

          if (reqPath.endsWith('/')) reqPath = '${reqPath}index.html';
          while (reqPath.startsWith('/')) {
            reqPath = reqPath.substring(1);
          }

          final candidate = File('$rootPath/$reqPath').absolute;
          final resolvedPath = _normalizeFsPath(candidate.path);

          if (resolvedPath != normalizedExactRoot &&
              !resolvedPath.startsWith(normalizedRootCheck)) {
            request.response
              ..statusCode = HttpStatus.forbidden
              ..write('403 Forbidden');
            await request.response.close();
            return;
          }

          var fileToServe = candidate;
          if (!fileToServe.existsSync() &&
              Directory(candidate.path).existsSync()) {
            fileToServe = File('${candidate.path}/index.html');
          }

          if (fileToServe.existsSync()) {
            await _serveFile(
              request.response,
              fileToServe,
              statusCode: HttpStatus.ok,
              injectLiveReload: liveReload,
            );
          } else {
            final custom404 = File('$rootPath/404.html');
            if (custom404.existsSync()) {
              await _serveFile(
                request.response,
                custom404,
                statusCode: HttpStatus.notFound,
                injectLiveReload: liveReload,
              );
            } else {
              request.response
                ..statusCode = HttpStatus.notFound
                ..write('404 Not Found: ${request.uri.path}');
              await request.response.close();
            }
          }
        })
        .whenComplete(() async {
          await reloadSub?.cancel();
          for (final client in sseClients.toList()) {
            try {
              await client.close();
            } catch (_) {}
          }
          sseClients.clear();
        }),
  );

  return server;
}

Future<void> _serveFile(
  HttpResponse response,
  File file, {
  required int statusCode,
  required bool injectLiveReload,
}) async {
  final contentType = _contentTypeFor(file.path);
  response
    ..statusCode = statusCode
    ..headers.contentType = contentType;

  final isHtml =
      file.path.toLowerCase().endsWith('.html') ||
      file.path.toLowerCase().endsWith('.htm');
  if (injectLiveReload && isHtml) {
    final html = await file.readAsString();
    final closeBodyIdx = html.lastIndexOf('</body>');
    final injected = closeBodyIdx != -1
        ? '${html.substring(0, closeBodyIdx)}$_liveReloadSnippet${html.substring(closeBodyIdx)}'
        : '$html$_liveReloadSnippet';
    final bytes = utf8.encode(injected);
    response.headers.contentLength = bytes.length;
    response.add(bytes);
    await response.close();
    return;
  }

  await response.addStream(file.openRead());
  await response.close();
}

String _normalizeFsPath(String p, {bool isDir = false}) {
  var normalized = Uri.file(p).toFilePath();
  if (Platform.isWindows) {
    normalized = normalized.toLowerCase();
  }
  if (isDir && !normalized.endsWith(Platform.pathSeparator)) {
    normalized = '$normalized${Platform.pathSeparator}';
  } else if (!isDir &&
      normalized.length > 1 &&
      normalized.endsWith(Platform.pathSeparator) &&
      !(Platform.isWindows && RegExp(r'^[a-z]:\\$').hasMatch(normalized))) {
    normalized = normalized.substring(0, normalized.length - 1);
  }
  return normalized;
}

Future<int> _runServeCommand(
  List<String> args,
  Logger log, {
  Future<void>? stopSignal,
  void Function(int port)? onListening,
}) async {
  final parser = Parser(allowPositional: true)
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
      aliases: ['host'],
    );

  try {
    parser.parse(args);
  } on ArgParseException catch (e) {
    log.err(e.message);
    return 64;
  }

  final dirPath = parser.positional.isNotEmpty
      ? parser.positional.first
      : 'build';
  final dir = Directory(dirPath);
  if (!dir.existsSync()) {
    log.err("Directory '$dirPath' does not exist. Build your site first.");
    return 1;
  }

  final host = parser.option<String>('--host')!;
  final port = parser.option<int>('--port')!;

  final server = await startStaticServer(
    dirPath: dirPath,
    host: host,
    port: port,
  );
  onListening?.call(server.port);
  log.success(
    'Serving $dirPath at http://$host:${server.port} (Ctrl+C to stop)',
  );

  if (stopSignal != null) {
    await stopSignal;
    await server.close(force: true);
  } else {
    await Completer<void>().future;
  }
  return 0;
}

Future<int> _runDevCommand(
  List<String> args,
  Logger log, {
  Future<void>? stopSignal,
  void Function(int port)? onListening,
}) async {
  final parser = Parser(allowPositional: true)
    ..register(
      '--output',
      'Output directory to serve and rebuild into',
      type: String,
      defaultsTo: 'build',
      aliases: ['-o', 'output'],
    )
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
      aliases: ['host'],
    )
    ..register(
      '--watch',
      'Directory to watch for changes',
      type: String,
      defaultsTo: '.',
      aliases: ['-w'],
    );

  try {
    parser.parse(args);
  } on ArgParseException catch (e) {
    log.err(e.message);
    return 64;
  }

  if (parser.positional.isEmpty) {
    log.err('Missing target `.dart` script path for `hasty dev`.');
    log.info(formatCliUsage());
    return 64;
  }

  final targetPath = parser.positional.first;
  final targetFile = File(targetPath);
  if (!targetFile.existsSync()) {
    log.err("Target script '$targetPath' does not exist.");
    return 1;
  }

  final outputDir = parser.option<String>('--output')!;
  final host = parser.option<String>('--host')!;
  final port = parser.option<int>('--port')!;
  final watchDir = parser.option<String>('--watch')!;
  final extraBuildArgs = parser.rest;

  final initialExit = await _invokeDartScript(
    targetPath,
    extraBuildArgs,
    log,
    inheritStdio: false,
  );
  if (initialExit != 0) {
    log.err('Initial build failed (exit code $initialExit).');
    return initialExit;
  }

  final outDirEntity = Directory(outputDir);
  if (!outDirEntity.existsSync()) {
    outDirEntity.createSync(recursive: true);
  }

  final reloadController = StreamController<void>.broadcast();
  final server = await startStaticServer(
    dirPath: outputDir,
    host: host,
    port: port,
    liveReload: true,
    reloadEvents: reloadController.stream,
  );
  onListening?.call(server.port);
  log.success(
    'Dev server live at http://$host:${server.port} — watching $watchDir',
  );

  final absOutExact = _normalizeFsPath(outDirEntity.absolute.path);
  final absOutPrefix = _normalizeFsPath(
    outDirEntity.absolute.path,
    isDir: true,
  );
  Timer? debounce;
  var building = false;
  var queuedRebuild = false;

  Future<void> triggerRebuild() async {
    if (building) {
      queuedRebuild = true;
      return;
    }
    building = true;
    try {
      final sw = Stopwatch()..start();
      final code = await _invokeDartScript(
        targetPath,
        extraBuildArgs,
        log,
        inheritStdio: false,
      );
      sw.stop();
      if (code == 0) {
        log.info('Rebuilt $targetPath in ${sw.elapsedMilliseconds}ms');
        reloadController.add(null);
      } else {
        log.err('Rebuild failed (exit code $code). Waiting for next change...');
      }
    } finally {
      building = false;
      if (queuedRebuild) {
        queuedRebuild = false;
        unawaited(triggerRebuild());
      }
    }
  }

  StreamSubscription<FileSystemEvent>? watchSub;
  if (FileSystemEntity.isWatchSupported && Directory(watchDir).existsSync()) {
    watchSub = Directory(watchDir).watch(recursive: true).listen((event) {
      final eventPath = _normalizeFsPath(File(event.path).absolute.path);
      if (eventPath == absOutExact || eventPath.startsWith(absOutPrefix)) {
        return;
      }
      if (eventPath.contains('/.dart_tool/') ||
          eventPath.contains(r'\.dart_tool\') ||
          eventPath.contains('/.git/') ||
          eventPath.contains(r'\.git\')) {
        return;
      }
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 150), triggerRebuild);
    });
  }

  if (stopSignal != null) {
    await stopSignal;
  } else {
    await Completer<void>().future;
  }

  debounce?.cancel();
  await watchSub?.cancel();
  await reloadController.close();
  await server.close(force: true);
  return 0;
}

Future<int> _runInitCommand(List<String> args, Logger log) async {
  final parser = Parser(allowPositional: true)
    ..register(
      '--template',
      'Starter template (minimal, blog, docs)',
      type: String,
      defaultsTo: 'minimal',
      aliases: ['-t', 'template'],
    )
    ..register(
      '--force',
      'Overwrite existing starter files if present',
      aliases: ['-f'],
    );

  try {
    parser.parse(args);
  } on ArgParseException catch (e) {
    log.err(e.message);
    return 64;
  }

  final template = parser.option<String>('--template')!.toLowerCase();
  if (template != 'minimal' && template != 'blog' && template != 'docs') {
    log.err(
      "Unknown template '$template'. Expected one of: minimal, blog, docs.",
    );
    return 64;
  }

  final targetDirPath = parser.positional.isNotEmpty
      ? parser.positional.first
      : '.';
  final force = parser.flag('--force');
  final targetDir = Directory(targetDirPath);

  final siteScriptFile = File('${targetDir.path}/site.dart');
  final pubspecFile = File('${targetDir.path}/pubspec.yaml');
  if (!force && (siteScriptFile.existsSync() || pubspecFile.existsSync())) {
    log.err(
      "Starter files already exist in '$targetDirPath'. Pass --force to overwrite.",
    );
    return 1;
  }

  await targetDir.create(recursive: true);
  await Directory('${targetDir.path}/public').create(recursive: true);

  final rawDirName = targetDir.absolute.uri.pathSegments
      .where((s) => s.isNotEmpty)
      .lastOrNull;
  final pkgName = _sanitizePackageName(rawDirName ?? 'my_hasty_site');

  await pubspecFile.writeAsString('''
name: $pkgName
description: A static site built in pure Dart with Hasty.
publish_to: none

environment:
  sdk: ^3.8.0

dependencies:
  hasty: ^$hastyVersion
''');

  await File('${targetDir.path}/.gitignore').writeAsString('''
.dart_tool/
build/
pubspec.lock
''');

  if (template == 'minimal') {
    await siteScriptFile.writeAsString(_minimalStarterSource);
  } else if (template == 'blog') {
    final postsDir = Directory('${targetDir.path}/content/posts');
    await postsDir.create(recursive: true);
    await File('${postsDir.path}/welcome.md').writeAsString(_sampleBlogPostMd);
    await siteScriptFile.writeAsString(_blogStarterSource);
  } else {
    final docsDir = Directory('${targetDir.path}/content/docs');
    await docsDir.create(recursive: true);
    await File(
      '${docsDir.path}/getting-started.md',
    ).writeAsString(_sampleDocsMd);
    await siteScriptFile.writeAsString(_docsStarterSource);
  }

  log.success(
    "Initialized Hasty '$template' project in $targetDirPath — run `dart pub get` then `hasty dev site.dart`!",
  );
  return 0;
}

String _sanitizePackageName(String raw) {
  final cleaned = raw
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9_]'), '_')
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  if (cleaned.isEmpty || RegExp(r'^[0-9]').hasMatch(cleaned)) {
    return 'hasty_site';
  }
  return cleaned;
}

const _minimalStarterSource = '''
import 'package:hasty/hasty.dart';

final styles = StyleSheet(
  includeReset: true,
  variables: {'canvas': '#f8fafc', 'ink': '#1e293b'},
  darkVariables: {'canvas': '#0f172a', 'ink': '#f8fafc'},
  rules: [
    CssRule(
      'body',
      Style(
        fontFamily: 'system-ui, sans-serif',
        backgroundColor: Color.cssVar('canvas'),
        color: Color.cssVar('ink'),
        lineHeight: 1.6,
      ),
    ),
  ],
);

Future<void> main() async {
  final page = container(
    maxWidth: 760,
    padding: 24,
    child: heroSection(
      eyebrow: 'Built with Hasty',
      title: 'Welcome to your static site.',
      subtitle: 'Edit site.dart and watch the browser reload automatically.',
      actions: [
        a(
          href: 'https://pub.dev/packages/hasty',
          content: button('Read the Docs', variant: ButtonVariant.primary),
        ),
      ],
    ),
  );

  await emit(page, title: 'My Hasty Site', styleSheet: styles);
}
''';

const _sampleBlogPostMd = '''
---
title: Hello from Hasty
description: Writing Markdown posts with frontmatter and zero templates.
date: 2026-12-06
tags: [dart, ssg]
---

# Hello from Hasty

Welcome to your new **Hasty** blog! Edit `content/posts/welcome.md` or add more `.md` files.

> [!TIP]
> Run `hasty dev site.dart` for automatic rebuilds and live browser reload.
''';

const _blogStarterSource = '''
import 'package:hasty/hasty.dart';

Future<void> main() async {
  final posts = await loadMarkdownDirectory('content/posts');

  final postPages = [
    for (final post in posts)
      SitePage.fromMarkdown(post, path: 'posts/\${post.slug}'),
  ];

  final indexBody = vStack(
    style: const Style(gap: 20),
    children: [
      h1('Blog'),
      for (final post in posts)
        card(
          children: [
            h2(a(href: './posts/\${post.slug}.html', content: post.title ?? 'Post')),
            if (post.excerpt != null) p(post.excerpt!),
          ],
        ),
    ],
  );

  await emitSite(
    [
      SitePage(path: 'index', title: 'Home', body: indexBody),
      ...postPages,
    ],
    assetsDir: 'public',
    clean: true,
    sharedStyleSheet: const StyleSheet(includeReset: true),
    layoutWithContext: (body, ctx) => container(
      maxWidth: 780,
      padding: 24,
      child: vStack(
        style: const Style(gap: 24),
        children: [
          navBar(links: [navLink(label: 'Home', href: ctx.urlFor('/'))]),
          body,
        ],
      ),
    ),
  );
}
''';

const _sampleDocsMd = '''
---
title: Getting Started
description: Quickstart guide for your documentation site.
---

# Getting Started

## Installation

Add `hasty` to your `pubspec.yaml` and run `dart pub get`.

## Project Layout

| Path | Purpose |
| :--- | :--- |
| `site.dart` | Site generator script |
| `content/docs/` | Markdown documentation pages |
| `public/` | Static assets copied into `build/` |
''';

const _docsStarterSource = '''
import 'package:hasty/hasty.dart';

Future<void> main() async {
  final docs = await loadMarkdownDirectory('content/docs');

  final pages = [
    for (var i = 0; i < docs.length; i++)
      SitePage(
        path: i == 0 ? 'index' : 'docs/\${docs[i].slug}',
        title: docs[i].title ?? 'Docs',
        description: docs[i].description,
        body: hStack(
          crossAxisAlignment: CrossAxisAlignment.start,
          style: const Style(gap: 32),
          children: [
            expanded(flex: 3, child: docs[i].toNode(headingAnchors: true)),
            expanded(flex: 1, child: tableOfContents(docs[i].headings)),
          ],
        ),
      ),
  ];

  await emitSite(
    pages,
    assetsDir: 'public',
    clean: true,
    sharedStyleSheet: const StyleSheet(includeReset: true),
    layoutWithContext: (body, ctx) => container(
      maxWidth: 1040,
      padding: 24,
      child: body,
    ),
  );
}
''';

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
  if (lower.endsWith('.txt')) {
    return ContentType.text;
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
  if (lower.endsWith('.gif')) {
    return ContentType('image', 'gif');
  }
  if (lower.endsWith('.webp')) {
    return ContentType('image', 'webp');
  }
  if (lower.endsWith('.avif')) {
    return ContentType('image', 'avif');
  }
  if (lower.endsWith('.ico')) {
    return ContentType('image', 'x-icon');
  }
  if (lower.endsWith('.woff2')) {
    return ContentType('font', 'woff2');
  }
  if (lower.endsWith('.woff')) {
    return ContentType('font', 'woff');
  }
  if (lower.endsWith('.ttf')) {
    return ContentType('font', 'ttf');
  }
  if (lower.endsWith('.wasm')) {
    return ContentType('application', 'wasm');
  }
  if (lower.endsWith('.pdf')) {
    return ContentType('application', 'pdf');
  }
  return ContentType.binary;
}
