import 'markdown.dart';
import 'node.dart';
import 'renderer.dart';
import 'style.dart';
import 'stylesheet.dart';

Never _unsupportedIo(String fnName) => throw UnsupportedError(
  '`$fnName` requires `dart:io` filesystem access and is not supported on Web/Wasm. '
  'Use `renderHtml`, `renderDocument`, `renderSitemap`, or `renderRssFeed` instead.',
);

/// Emits a complete HTML page for [root] to `[outputDir]/[fileName].html`
/// (requires `dart:io`).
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
}) async => _unsupportedIo('emit');

/// Emits a [StyleSheet] to `[outputDir]/[fileName].css` (requires `dart:io`).
Future<void> emitCss(
  StyleSheet styleSheet, {
  String outputDir = 'build',
  String fileName = 'styles',
  bool minify = false,
  bool quiet = false,
}) async => _unsupportedIo('emitCss');

/// Generates a multi-page static site into [outputDir] (requires `dart:io`).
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
}) async => _unsupportedIo('emitSite');

/// Reads and parses a single Markdown file from [filePath] (requires `dart:io`).
Future<MarkdownDocument> loadMarkdownFile(String filePath) async =>
    _unsupportedIo('loadMarkdownFile');

/// Loads all `.md` / `.markdown` documents from [dirPath] (requires `dart:io`).
Future<List<MarkdownDocument>> loadMarkdownDirectory(
  String dirPath, {
  bool includeDrafts = false,
  bool recursive = true,
}) async => _unsupportedIo('loadMarkdownDirectory');
