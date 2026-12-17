import 'dart:io';

import 'package:mason_logger/mason_logger.dart';

import 'markdown.dart';
import 'node.dart';
import 'renderer.dart';
import 'style.dart';
import 'stylesheet.dart';

/// Emits a complete HTML page for [root] to `[outputDir]/[fileName].html`.
Future<void> emit(
  Node root, {
  String outputDir = 'build',
  String fileName = 'index',
  String title = '',
  String lang = 'en',
  String? description,
  String? favicon,
  String? canonicalUrl,
  String? rssFeedUrl,
  String? rssFeedTitle,
  Map<String, String> meta = const {},
  List<String> stylesheets = const [],
  List<String> scripts = const [],
  StyleSheet? styleSheet,
  List<Node> head = const [],
  Style? bodyStyle,
  String? bodyClasses,
  bool minify = false,
  bool quiet = false,
}) async {
  final cleanName = fileName.endsWith('.html')
      ? fileName.substring(0, fileName.length - 5)
      : fileName;
  final progress = quiet ? null : Logger().progress('Building $cleanName.html');
  try {
    final fullHtml = renderDocument(
      root,
      title: title,
      lang: lang,
      description: description,
      favicon: favicon,
      canonicalUrl: canonicalUrl,
      rssFeedUrl: rssFeedUrl,
      rssFeedTitle: rssFeedTitle,
      meta: meta,
      stylesheets: stylesheets,
      scripts: scripts,
      styleSheet: styleSheet,
      head: head,
      bodyStyle: bodyStyle,
      bodyClasses: bodyClasses,
      minify: minify,
    );
    final outFile = File('$outputDir/$cleanName.html');
    await outFile.parent.create(recursive: true);
    await outFile.writeAsString(fullHtml);
    progress?.complete('Generated $cleanName.html → $outputDir');
  } catch (e) {
    progress?.fail('Failed to generate $cleanName.html');
    rethrow;
  }
}

/// Emits a [StyleSheet] to `[outputDir]/[fileName].css`.
Future<void> emitCss(
  StyleSheet styleSheet, {
  String outputDir = 'build',
  String fileName = 'styles',
  bool minify = false,
  bool quiet = false,
}) async {
  final cleanName = fileName.endsWith('.css')
      ? fileName.substring(0, fileName.length - 4)
      : fileName;
  final progress = quiet ? null : Logger().progress('Building $cleanName.css');
  try {
    final css = styleSheet.render(minify: minify);
    final outFile = File('$outputDir/$cleanName.css');
    await outFile.parent.create(recursive: true);
    await outFile.writeAsString(minify ? css : '$css\n');
    progress?.complete('Generated $cleanName.css → $outputDir');
  } catch (e) {
    progress?.fail('Failed to generate $cleanName.css');
    rethrow;
  }
}

/// Generates a complete multi-page static site from [pages] into [outputDir].
///
/// - Set [clean] to `true` to clear [outputDir] before building.
/// - Provide [assetsDir] (e.g. `'public'`) to copy static images, fonts, and
///   files recursively into [outputDir].
/// - If [sharedStyleSheet] is provided, writes [sharedStyleSheetName] once to
///   [outputDir] and links it automatically from every page (handling nested paths).
/// - Wrap pages using [layout] or depth-aware [layoutWithContext] ([SiteContext]).
/// - Set [prettyUrls] to `true` to emit `about/index.html` instead of `about.html`
///   (`404` pages always remain `404.html`).
/// - Set [generateSitemap], [generateRobotsTxt], or [rssFeed] alongside [baseUrl]
///   to emit `sitemap.xml`, `robots.txt`, and `rss.xml`.
Future<void> emitSite(
  List<SitePage> pages, {
  String outputDir = 'build',
  String? assetsDir,
  bool clean = false,
  String lang = 'en',
  String? favicon,
  List<String> stylesheets = const [],
  List<String> scripts = const [],
  StyleSheet? sharedStyleSheet,
  String sharedStyleSheetName = 'styles.css',
  List<Node> sharedHead = const [],
  Style? bodyStyle,
  String? bodyClasses,
  Node Function(Node body, SitePage page)? layout,
  Node Function(Node body, SiteContext context)? layoutWithContext,
  SitePage? notFoundPage,
  bool prettyUrls = false,
  bool generateSitemap = false,
  bool generateRobotsTxt = false,
  RobotsConfig robots = const RobotsConfig(),
  RssFeed? rssFeed,
  String rssFileName = 'rss.xml',
  String? baseUrl,
  bool minify = false,
  bool quiet = false,
}) async {
  final allPages = <SitePage>[...pages, ?notFoundPage];
  final progress = quiet
      ? null
      : Logger().progress('Building site (${allPages.length} pages)');
  try {
    final dir = Directory(outputDir);
    if (clean && await dir.exists()) {
      final absOut = Uri.file(dir.absolute.path).toFilePath();
      final cwd = Uri.file(Directory.current.absolute.path).toFilePath();
      final isWindowsRoot =
          Platform.isWindows && RegExp(r'^[a-zA-Z]:\\?$').hasMatch(absOut);
      final sameAsCwd = Platform.isWindows
          ? absOut.toLowerCase() == cwd.toLowerCase()
          : absOut == cwd;
      if (absOut == '/' ||
          isWindowsRoot ||
          sameAsCwd ||
          outputDir.trim().isEmpty) {
        throw ArgumentError.value(
          outputDir,
          'outputDir',
          'Refusing to clean unsafe root or current working directory.',
        );
      }
      await dir.delete(recursive: true);
    }
    if (!await dir.exists()) await dir.create(recursive: true);

    if (assetsDir != null && assetsDir.trim().isNotEmpty) {
      final srcAssets = Directory(assetsDir);
      if (await srcAssets.exists()) {
        await _copyDirectoryRecursive(srcAssets, dir);
      }
    }

    final cssFileName = sharedStyleSheetName.endsWith('.css')
        ? sharedStyleSheetName
        : '$sharedStyleSheetName.css';

    if (sharedStyleSheet != null) {
      final css = sharedStyleSheet.render(minify: minify);
      final cssFile = File('${dir.path}/$cssFileName');
      await cssFile.parent.create(recursive: true);
      await cssFile.writeAsString(minify ? css : '$css\n');
    }

    final cleanRssName = rssFileName.startsWith('/')
        ? rssFileName.substring(1)
        : rssFileName;
    final trimmedBase = (baseUrl != null && baseUrl.isNotEmpty)
        ? (baseUrl.endsWith('/')
              ? baseUrl.substring(0, baseUrl.length - 1)
              : baseUrl)
        : null;

    for (final page in allPages) {
      final (relFilePath, pubRoutePath, is404) = resolvePagePaths(
        page.path,
        prettyUrls: prettyUrls,
      );

      final depth = relFilePath.split('/').length - 1;
      final rootPrefix = depth == 0 ? './' : '../' * depth;

      final context = SiteContext(
        page: page,
        prettyUrls: prettyUrls,
        baseUrl: trimmedBase,
        depth: depth,
        rootPrefix: rootPrefix,
        currentUrlPath: pubRoutePath,
      );

      final pageStylesheets = <String>[
        if (sharedStyleSheet != null) '$rootPrefix$cssFileName',
        ...stylesheets,
      ];

      final resolvedCanonical =
          page.canonicalUrl ??
          (!is404 && trimmedBase != null ? '$trimmedBase$pubRoutePath' : null);

      final mergedMeta = <String, String>{
        if (resolvedCanonical != null && !page.meta.containsKey('og:url'))
          'og:url': resolvedCanonical,
        ...page.meta,
      };

      final rssHref = rssFeed != null
          ? (trimmedBase != null
                ? '$trimmedBase/$cleanRssName'
                : '$rootPrefix$cleanRssName')
          : null;

      final Node wrappedBody;
      if (layoutWithContext != null) {
        wrappedBody = layoutWithContext(page.body, context);
      } else if (layout != null) {
        wrappedBody = layout(page.body, page);
      } else {
        wrappedBody = page.body;
      }

      final resolvedFavicon =
          (favicon != null &&
              favicon.isNotEmpty &&
              !favicon.startsWith('/') &&
              !favicon.startsWith('http://') &&
              !favicon.startsWith('https://') &&
              !favicon.startsWith('data:'))
          ? context.asset(favicon)
          : favicon;

      final html = renderDocument(
        wrappedBody,
        title: page.title,
        lang: lang,
        description: page.description,
        favicon: resolvedFavicon,
        canonicalUrl: resolvedCanonical,
        rssFeedUrl: rssHref,
        rssFeedTitle: rssFeed?.title,
        meta: mergedMeta,
        stylesheets: pageStylesheets,
        scripts: scripts,
        styleSheet: page.styleSheet,
        head: [...sharedHead, ...page.head],
        bodyStyle: bodyStyle,
        bodyClasses: bodyClasses,
        minify: minify,
      );

      final outFile = File('${dir.path}/$relFilePath');
      await outFile.parent.create(recursive: true);
      await outFile.writeAsString(html);
    }

    if (generateSitemap && trimmedBase != null) {
      final sitemapXml = renderSitemap(
        allPages,
        baseUrl: trimmedBase,
        prettyUrls: prettyUrls,
      );
      await File('${dir.path}/sitemap.xml').writeAsString(sitemapXml);
    }

    if (rssFeed != null) {
      final rssXml = renderRssFeed(rssFeed, feedPath: '/$cleanRssName');
      final rssFile = File('${dir.path}/$cleanRssName');
      await rssFile.parent.create(recursive: true);
      await rssFile.writeAsString(rssXml);
    }

    if (generateRobotsTxt) {
      final defaultSitemap = (generateSitemap && trimmedBase != null)
          ? '$trimmedBase/sitemap.xml'
          : null;
      final robotsTxt = renderRobotsTxt(
        config: robots,
        defaultSitemapUrl: defaultSitemap,
      );
      await File('${dir.path}/robots.txt').writeAsString(robotsTxt);
    }

    progress?.complete('Generated ${allPages.length} pages → $outputDir');
  } catch (e) {
    progress?.fail('Failed to generate site');
    rethrow;
  }
}

Future<void> _copyDirectoryRecursive(Directory source, Directory target) async {
  await for (final entity in source.list(recursive: true, followLinks: false)) {
    if (entity is! File) continue;
    final rel = _relativePath(source.path, entity.path);
    final dest = File('${target.path}/$rel');
    await dest.parent.create(recursive: true);
    await entity.copy(dest.path);
  }
}

String _relativePath(String rootPath, String fullPath) {
  final normRoot = rootPath.replaceAll(r'\', '/');
  final normFull = fullPath.replaceAll(r'\', '/');
  final prefix = normRoot.endsWith('/') ? normRoot : '$normRoot/';
  if (normFull.startsWith(prefix)) {
    return normFull.substring(prefix.length);
  }
  return normFull.split('/').last;
}

/// Reads and parses a single Markdown file (including YAML frontmatter) from [filePath].
Future<MarkdownDocument> loadMarkdownFile(String filePath) async {
  final file = File(filePath);
  final raw = await file.readAsString();
  final fileName = file.uri.pathSegments.isNotEmpty
      ? file.uri.pathSegments.last
      : filePath.split(Platform.pathSeparator).last;
  final baseSlug = _stripMdExtension(fileName);
  return parseMarkdownDocument(raw, fallbackSlug: baseSlug);
}

/// Loads all `.md` and `.markdown` documents from [dirPath], sorted newest-first
/// by frontmatter `date` (then alphabetically by `slug`).
///
/// Documents marked `draft: true` in frontmatter are excluded unless
/// [includeDrafts] is `true`.
Future<List<MarkdownDocument>> loadMarkdownDirectory(
  String dirPath, {
  bool includeDrafts = false,
  bool recursive = true,
}) async {
  final dir = Directory(dirPath);
  if (!await dir.exists()) return const [];

  final docs = <MarkdownDocument>[];
  await for (final entity in dir.list(
    recursive: recursive,
    followLinks: false,
  )) {
    if (entity is! File) continue;
    final lower = entity.path.toLowerCase();
    if (!lower.endsWith('.md') && !lower.endsWith('.markdown')) continue;

    final relPath = _relativePath(dir.path, entity.path);
    final fallbackSlug = _stripMdExtension(relPath);
    final raw = await entity.readAsString();
    final doc = parseMarkdownDocument(raw, fallbackSlug: fallbackSlug);
    if (!includeDrafts && doc.draft) continue;
    docs.add(doc);
  }

  docs.sort((a, b) {
    final da = a.date;
    final db = b.date;
    if (da != null && db != null) {
      final cmp = db.compareTo(da);
      if (cmp != 0) return cmp;
    } else if (da != null) {
      return -1;
    } else if (db != null) {
      return 1;
    }
    return (a.slug ?? '').compareTo(b.slug ?? '');
  });

  return docs;
}

String _stripMdExtension(String path) {
  if (path.toLowerCase().endsWith('.markdown')) {
    return path.substring(0, path.length - 9);
  }
  if (path.toLowerCase().endsWith('.md')) {
    return path.substring(0, path.length - 3);
  }
  return path;
}
