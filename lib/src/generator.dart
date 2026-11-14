import 'dart:io';
import 'package:mason_logger/mason_logger.dart';
import 'node.dart';
import 'style.dart';
import 'stylesheet.dart';

const _voidElements = {
  'area',
  'base',
  'br',
  'col',
  'embed',
  'hr',
  'img',
  'input',
  'link',
  'meta',
  'param',
  'source',
  'track',
  'wbr',
};

const _inlineTags = {
  'a',
  'abbr',
  'br',
  'code',
  'del',
  'em',
  'img',
  'ins',
  'kbd',
  'mark',
  'small',
  'span',
  'strong',
  'sub',
  'sup',
  'time',
  'wbr',
};

const _phrasingContainers = {
  'p',
  'span',
  'strong',
  'em',
  'small',
  'mark',
  'del',
  'ins',
  'sub',
  'sup',
  'code',
  'kbd',
  'abbr',
  'time',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'summary',
  'dt',
  'dd',
};

/// Escapes characters that are special inside HTML text content.
String _escapeHtml(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');

/// Escapes characters that are special inside a double-quoted attribute value.
String _escapeAttr(String value) =>
    value.replaceAll('&', '&amp;').replaceAll('"', '&quot;');

bool _isInlineTree(Node node) {
  if (node.isComment) return false;
  if (node.isText) return true;
  if (node.isFragment) {
    return (node.children ?? const []).every(_isInlineTree);
  }
  if (!_inlineTags.contains(node.tag)) return false;
  if (node.children == null || node.children!.isEmpty) return true;
  return node.children!.every(_isInlineTree);
}

bool _shouldRenderInlineChildren(Node node) {
  final kids = node.children;
  if (kids == null || kids.isEmpty) return false;
  if (node.tag == 'pre') return true;
  if (!kids.every(_isInlineTree)) return false;
  return _phrasingContainers.contains(node.tag) || kids.any((c) => c.isText);
}

void _renderInline(Node node, StringBuffer buf) {
  if (node.isComment) {
    final safe = (node.content ?? '').replaceAll('--', '- -');
    buf.write('<!-- $safe -->');
    return;
  }
  if (node.isText) {
    final text = node.rawHtml ? node.content! : _escapeHtml(node.content!);
    buf.write(text);
    return;
  }
  if (node.isFragment) {
    for (final child in node.children ?? const <Node>[]) {
      _renderInline(child, buf);
    }
    return;
  }

  final attrString = node.attrs.entries
      .map((e) => ' ${e.key}="${_escapeAttr(e.value)}"')
      .join();
  final boolAttrString = node.boolAttrs.map((a) => ' $a').join();

  if (_voidElements.contains(node.tag)) {
    buf.write('<${node.tag}$attrString$boolAttrString>');
    return;
  }

  buf.write('<${node.tag}$attrString$boolAttrString>');
  if (node.content != null) {
    buf.write(node.rawHtml ? node.content! : _escapeHtml(node.content!));
  } else if (node.children != null) {
    for (final child in node.children!) {
      _renderInline(child, buf);
    }
  }
  buf.write('</${node.tag}>');
}

void _generateLoop(Node node, StringBuffer buf, int indent, bool minify) {
  final pad = minify ? '' : '  ' * indent;
  final nl = minify ? '' : '\n';

  if (node.isComment) {
    if (!minify) {
      final safe = (node.content ?? '').replaceAll('--', '- -');
      buf.write('$pad<!-- $safe -->$nl');
    }
    return;
  }

  if (node.isText) {
    final content = node.rawHtml ? node.content! : _escapeHtml(node.content!);
    buf.write('$pad$content$nl');
    return;
  }

  if (node.isFragment) {
    for (final child in node.children ?? const <Node>[]) {
      _generateLoop(child, buf, indent, minify);
    }
    return;
  }

  final attrString = node.attrs.entries
      .map((e) => ' ${e.key}="${_escapeAttr(e.value)}"')
      .join();
  final boolAttrString = node.boolAttrs.map((a) => ' $a').join();

  if (_voidElements.contains(node.tag)) {
    buf.write('$pad<${node.tag}$attrString$boolAttrString>$nl');
    return;
  }

  if (node.content != null) {
    final content = node.rawHtml ? node.content! : _escapeHtml(node.content!);
    buf.write(
      '$pad<${node.tag}$attrString$boolAttrString>$content</${node.tag}>$nl',
    );
  } else if (node.children != null && node.children!.isNotEmpty) {
    if (minify || _shouldRenderInlineChildren(node)) {
      buf.write('$pad<${node.tag}$attrString$boolAttrString>');
      if (minify) {
        for (final child in node.children!) {
          _generateLoop(child, buf, 0, true);
        }
      } else {
        for (final child in node.children!) {
          _renderInline(child, buf);
        }
      }
      buf.write('</${node.tag}>$nl');
    } else {
      buf.write('$pad<${node.tag}$attrString$boolAttrString>$nl');
      for (final child in node.children!) {
        _generateLoop(child, buf, indent + 1, false);
      }
      buf.write('$pad</${node.tag}>$nl');
    }
  } else {
    buf.write('$pad<${node.tag}$attrString$boolAttrString></${node.tag}>$nl');
  }
}

/// Returns the HTML fragment string for [root] without writing any files.
/// Pass `minify: true` to strip indentation and newlines.
String renderHtml(Node root, {bool minify = false}) {
  final buf = StringBuffer();
  _generateLoop(root, buf, 0, minify);
  return buf.toString();
}

/// Renders a complete `<!DOCTYPE html>` document string for [root] without disk I/O.
String renderDocument(
  Node root, {
  String title = '',
  String lang = 'en',
  String? description,
  String? favicon,
  Map<String, String> meta = const {},
  List<String> stylesheets = const [],
  List<String> scripts = const [],
  StyleSheet? styleSheet,
  List<Node> head = const [],
  Style? bodyStyle,
  String? bodyClasses,
  bool minify = false,
}) {
  final headPad = minify ? '' : '    ';
  final nl = minify ? '' : '\n';

  final headParts = <String>[
    '$headPad<meta charset="utf-8">',
    '$headPad<meta name="viewport" content="width=device-width, initial-scale=1.0">',
    if (title.isNotEmpty) '$headPad<title>${_escapeHtml(title)}</title>',
    if (description != null && description.isNotEmpty)
      '$headPad<meta name="description" content="${_escapeAttr(description)}">',
    for (final entry in meta.entries)
      if (entry.key.startsWith('og:') || entry.key.startsWith('twitter:'))
        '$headPad<meta property="${_escapeAttr(entry.key)}" content="${_escapeAttr(entry.value)}">'
      else
        '$headPad<meta name="${_escapeAttr(entry.key)}" content="${_escapeAttr(entry.value)}">',
    if (favicon != null && favicon.isNotEmpty)
      '$headPad<link rel="icon" href="${_escapeAttr(favicon)}">',
    for (final href in stylesheets)
      '$headPad<link rel="stylesheet" href="${_escapeAttr(href)}">',
  ];

  for (final headNode in head) {
    final headBuf = StringBuffer();
    _generateLoop(headNode, headBuf, 2, minify);
    final rendered = minify
        ? headBuf.toString()
        : headBuf.toString().trimRight();
    if (rendered.isNotEmpty) headParts.add(rendered);
  }

  if (styleSheet != null) {
    final cssText = styleSheet
        .render(minify: minify)
        .replaceAllMapped(
          RegExp(r'</style', caseSensitive: false),
          (m) => '<\\/${m[0]!.substring(2)}',
        );
    if (cssText.isNotEmpty) {
      if (minify) {
        headParts.add('<style>$cssText</style>');
      } else {
        final indentedCss = cssText
            .split('\n')
            .map((l) => l.isEmpty ? '' : '      $l')
            .join('\n');
        headParts.add('    <style>\n$indentedCss\n    </style>');
      }
    }
  }

  for (final src in scripts) {
    headParts.add('$headPad<script src="${_escapeAttr(src)}" defer></script>');
  }

  final bodyAttrs = StringBuffer();
  if (bodyClasses != null && bodyClasses.isNotEmpty) {
    bodyAttrs.write(' class="${_escapeAttr(bodyClasses)}"');
  }
  if (bodyStyle != null && bodyStyle.inlineStyle.isNotEmpty) {
    bodyAttrs.write(' style="${_escapeAttr(bodyStyle.inlineStyle)}"');
  }

  final bodyBuf = StringBuffer();
  _generateLoop(root, bodyBuf, 2, minify);

  if (minify) {
    return '<!DOCTYPE html>'
        '<html lang="${_escapeAttr(lang)}">'
        '<head>${headParts.join()}</head>'
        '<body$bodyAttrs>${bodyBuf.toString()}</body>'
        '</html>';
  }

  final bodyContent = bodyBuf.toString().trimRight();
  return '<!DOCTYPE html>$nl'
      '<html lang="${_escapeAttr(lang)}">$nl'
      '  <head>$nl'
      '${headParts.join('\n')}$nl'
      '  </head>$nl'
      '  <body$bodyAttrs>$nl'
      '${bodyContent.isNotEmpty ? '$bodyContent\n' : ''}'
      '  </body>$nl'
      '</html>$nl';
}

/// Emits a complete HTML page for [root] to `[outputDir]/[fileName].html`.
Future<void> emit(
  Node root, {
  String outputDir = 'build',
  String fileName = 'index',
  String title = '',
  String lang = 'en',
  String? description,
  String? favicon,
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
  final progress = quiet ? null : Logger().progress('Building $fileName.html');
  try {
    final fullHtml = renderDocument(
      root,
      title: title,
      lang: lang,
      description: description,
      favicon: favicon,
      meta: meta,
      stylesheets: stylesheets,
      scripts: scripts,
      styleSheet: styleSheet,
      head: head,
      bodyStyle: bodyStyle,
      bodyClasses: bodyClasses,
      minify: minify,
    );
    final outFile = File('$outputDir/$fileName.html');
    await outFile.parent.create(recursive: true);
    await outFile.writeAsString(fullHtml);
    progress?.complete('Generated $fileName.html → $outputDir');
  } catch (e) {
    progress?.fail('Failed to generate $fileName.html');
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

/// Represents a single route/page in a multi-page static site built with [emitSite].
class SitePage {
  /// Route path relative to output root (e.g. `'index'`, `'about'`, `'blog/post-1'`).
  final String path;
  final String title;
  final Node body;
  final String? description;
  final Map<String, String> meta;
  final List<Node> head;
  final StyleSheet? styleSheet;

  const SitePage({
    required this.path,
    required this.title,
    required this.body,
    this.description,
    this.meta = const {},
    this.head = const [],
    this.styleSheet,
  });
}

/// Generates a complete multi-page static site from [pages] into [outputDir].
///
/// - If [sharedStyleSheet] is provided, writes `[sharedStyleSheetName]` once to
///   [outputDir] and links it automatically from every page (handling nested paths).
/// - If [layout] is provided, wraps every page's [SitePage.body] in a shared shell.
/// - Set [prettyUrls] to `true` to emit `about/index.html` instead of `about.html`.
/// - Set [generateSitemap] to `true` alongside [baseUrl] to emit `sitemap.xml`.
Future<void> emitSite(
  List<SitePage> pages, {
  String outputDir = 'build',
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
  bool prettyUrls = false,
  bool generateSitemap = false,
  String? baseUrl,
  bool minify = false,
  bool quiet = false,
}) async {
  final progress = quiet
      ? null
      : Logger().progress('Building site (${pages.length} pages)');
  try {
    final dir = Directory(outputDir);
    if (!await dir.exists()) await dir.create(recursive: true);

    final cssFileName = sharedStyleSheetName.endsWith('.css')
        ? sharedStyleSheetName
        : '$sharedStyleSheetName.css';

    if (sharedStyleSheet != null) {
      final css = sharedStyleSheet.render(minify: minify);
      final cssFile = File('${dir.path}/$cssFileName');
      await cssFile.parent.create(recursive: true);
      await cssFile.writeAsString(minify ? css : '$css\n');
    }

    final sitemapPaths = <String>[];

    for (final page in pages) {
      var cleanPath = page.path.trim();
      if (cleanPath.startsWith('/')) cleanPath = cleanPath.substring(1);
      if (cleanPath.endsWith('.html')) {
        cleanPath = cleanPath.substring(0, cleanPath.length - 5);
      }
      if (cleanPath.isEmpty) cleanPath = 'index';

      final String relFilePath;
      if (prettyUrls && cleanPath != 'index' && !cleanPath.endsWith('/index')) {
        relFilePath = '$cleanPath/index.html';
        sitemapPaths.add('/$cleanPath/');
      } else {
        relFilePath = '$cleanPath.html';
        sitemapPaths.add(cleanPath == 'index' ? '/' : '/$cleanPath.html');
      }

      final depth = relFilePath.split('/').length - 1;
      final rootPrefix = depth == 0 ? './' : '../' * depth;

      final pageStylesheets = <String>[
        if (sharedStyleSheet != null) '$rootPrefix$cssFileName',
        ...stylesheets,
      ];

      final wrappedBody = layout != null ? layout(page.body, page) : page.body;
      final html = renderDocument(
        wrappedBody,
        title: page.title,
        lang: lang,
        description: page.description,
        favicon: favicon,
        meta: page.meta,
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

    if (generateSitemap && baseUrl != null && baseUrl.isNotEmpty) {
      final trimmedBase = baseUrl.endsWith('/')
          ? baseUrl.substring(0, baseUrl.length - 1)
          : baseUrl;
      final urlsXml = sitemapPaths
          .map(
            (p) =>
                '  <url>\n    <loc>${_escapeHtml('$trimmedBase$p')}</loc>\n  </url>',
          )
          .join('\n');
      final sitemapXml =
          '<?xml version="1.0" encoding="UTF-8"?>\n'
          '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
          '$urlsXml\n'
          '</urlset>\n';
      await File('${dir.path}/sitemap.xml').writeAsString(sitemapXml);
    }

    progress?.complete('Generated ${pages.length} pages → $outputDir');
  } catch (e) {
    progress?.fail('Failed to generate site');
    rethrow;
  }
}
