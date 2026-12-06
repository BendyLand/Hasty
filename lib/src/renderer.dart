import 'markdown.dart';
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

String _escapeHtml(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');

String _escapeAttr(String value) =>
    value.replaceAll('&', '&amp;').replaceAll('"', '&quot;');

String _sanitizeComment(String raw) {
  var safe = raw.replaceAll('--', '- -');
  if (safe.startsWith('>')) safe = ' $safe';
  if (safe.startsWith('->')) safe = ' $safe';
  if (safe.endsWith('-')) safe = '$safe ';
  return safe;
}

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
    final safe = _sanitizeComment(node.content ?? '');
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
      final safe = _sanitizeComment(node.content ?? '');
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

/// Returns the HTML fragment string for [root] without performing disk I/O.
/// Pass `minify: true` to strip indentation, comments, and newlines.
String renderHtml(Node root, {bool minify = false}) {
  final buf = StringBuffer();
  _generateLoop(root, buf, 0, minify);
  return buf.toString();
}

/// Renders a complete `<!DOCTYPE html>` document string for [root] in memory.
String renderDocument(
  Node root, {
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
}) {
  final headPad = minify ? '' : '    ';
  final nl = minify ? '' : '\n';

  final headParts = <String>[
    '$headPad<meta charset="utf-8">',
    '$headPad<meta name="viewport" content="width=device-width, initial-scale=1.0">',
    if (title.isNotEmpty) '$headPad<title>${_escapeHtml(title)}</title>',
    if (description != null && description.isNotEmpty)
      '$headPad<meta name="description" content="${_escapeAttr(description)}">',
    if (canonicalUrl != null && canonicalUrl.isNotEmpty)
      '$headPad<link rel="canonical" href="${_escapeAttr(canonicalUrl)}">',
    for (final entry in meta.entries)
      if (entry.key.startsWith('og:') || entry.key.startsWith('twitter:'))
        '$headPad<meta property="${_escapeAttr(entry.key)}" content="${_escapeAttr(entry.value)}">'
      else
        '$headPad<meta name="${_escapeAttr(entry.key)}" content="${_escapeAttr(entry.value)}">',
    if (rssFeedUrl != null && rssFeedUrl.isNotEmpty)
      '$headPad<link rel="alternate" type="application/rss+xml" title="${_escapeAttr(rssFeedTitle ?? (title.isNotEmpty ? title : 'RSS Feed'))}" href="${_escapeAttr(rssFeedUrl)}">',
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

/// Search engine crawl frequency hints for XML `<sitemap>` entries.
enum SitemapChangeFreq {
  /// Changes every time it is accessed.
  always,

  /// Changes hourly.
  hourly,

  /// Changes daily.
  daily,

  /// Changes weekly.
  weekly,

  /// Changes monthly.
  monthly,

  /// Changes yearly.
  yearly,

  /// Archived / permanent content.
  never,
}

/// Represents a single route/page in a multi-page static site built with `emitSite`.
class SitePage {
  /// Route path relative to output root (e.g. `'index'`, `'about'`, `'blog/post-1'`).
  final String path;

  /// Document `<title>` string.
  final String title;

  /// Root body [Node] for this page.
  final Node body;

  /// Optional SEO `<meta name="description">` summary.
  final String? description;

  /// Additional `<meta>` key-value entries (including `og:*` and `twitter:*`).
  final Map<String, String> meta;

  /// Extra `<head>` nodes specific to this page.
  final List<Node> head;

  /// Optional inline page-specific [StyleSheet].
  final StyleSheet? styleSheet;

  /// Optional last-modified date emitted in `sitemap.xml` (`<lastmod>`).
  final DateTime? lastModified;

  /// Optional crawl frequency emitted in `sitemap.xml` (`<changefreq>`).
  final SitemapChangeFreq? changeFreq;

  /// Optional relative priority (`0.0`–`1.0`) emitted in `sitemap.xml` (`<priority>`).
  final double? priority;

  /// When `true`, omits this page from `sitemap.xml` (e.g. `404` or draft previews).
  final bool excludeFromSitemap;

  /// Optional explicit canonical URL override (`<link rel="canonical">`).
  final String? canonicalUrl;

  /// Creates a [SitePage].
  const SitePage({
    required this.path,
    required this.title,
    required this.body,
    this.description,
    this.meta = const {},
    this.head = const [],
    this.styleSheet,
    this.lastModified,
    this.changeFreq,
    this.priority,
    this.excludeFromSitemap = false,
    this.canonicalUrl,
  });

  /// Constructs a [SitePage] directly from a parsed [MarkdownDocument].
  factory SitePage.fromMarkdown(
    MarkdownDocument doc, {
    String? path,
    String? fallbackTitle,
    Node Function(Node articleNode, MarkdownDocument doc)? wrapper,
    StyleSheet? styleSheet,
    bool headingIds = true,
    bool headingAnchors = false,
  }) {
    final resolvedPath = path ?? doc.slug ?? 'index';
    final resolvedTitle = doc.title ?? fallbackTitle ?? resolvedPath;
    final articleNode = doc.toNode(
      headingIds: headingIds,
      headingAnchors: headingAnchors,
    );
    return SitePage(
      path: resolvedPath,
      title: resolvedTitle,
      description: doc.description ?? doc.excerpt,
      body: wrapper != null ? wrapper(articleNode, doc) : articleNode,
      lastModified: doc.date,
      excludeFromSitemap: doc.draft,
      styleSheet: styleSheet,
    );
  }
}

/// Normalizes a route path into a canonical bare route (e.g. `'/blog/hello.html'` → `'blog/hello'`).
String normalizeSiteRoute(String rawPath) {
  var clean = rawPath.trim();
  while (clean.startsWith('./')) {
    clean = clean.substring(2);
  }
  while (clean.startsWith('/')) {
    clean = clean.substring(1);
  }
  while (clean.endsWith('/') && clean.length > 1) {
    clean = clean.substring(0, clean.length - 1);
  }
  if (clean.endsWith('.html')) {
    clean = clean.substring(0, clean.length - 5);
  }
  if (clean.isEmpty || clean == '/') return 'index';
  return clean;
}

/// Resolves the output relative file path and public route URL for a [SitePage].
(String relFilePath, String publicRoutePath, bool isNotFoundPage)
resolvePagePaths(String rawPath, {required bool prettyUrls}) {
  final clean = normalizeSiteRoute(rawPath);
  if (clean == '404') {
    return ('404.html', '/404.html', true);
  }
  if (prettyUrls && clean != 'index' && !clean.endsWith('/index')) {
    return ('$clean/index.html', '/$clean/', false);
  }
  final pub = clean == 'index' ? '/' : '/$clean.html';
  return ('$clean.html', pub, false);
}

/// Per-page routing and asset context passed to `emitSite(layoutWithContext: ...)`.
///
/// Automatically computes depth-aware relative links so shared navigation bars,
/// footers, and static assets work identically on root and nested pages.
class SiteContext {
  /// The [SitePage] currently being rendered.
  final SitePage page;

  /// Whether `prettyUrls` (`about/index.html`) is enabled for this build.
  final bool prettyUrls;

  /// Optional site base URL (e.g. `'https://example.com'`).
  final String? baseUrl;

  /// Directory nesting depth of the current page (`0` for root `index.html`).
  final int depth;

  /// Relative prefix back to the output root (`'./'` at root, `'../'` per nested folder).
  final String rootPrefix;

  /// Public URL path of the current page (e.g. `'/'`, `'/blog/post/'`).
  final String currentUrlPath;

  /// Creates a [SiteContext].
  const SiteContext({
    required this.page,
    required this.prettyUrls,
    required this.depth,
    required this.rootPrefix,
    required this.currentUrlPath,
    this.baseUrl,
  });

  /// Resolves an internal [route] (such as `'/'`, `'blog/post'`, or `'/#features'`)
  /// into a valid relative `href` from the current page's directory depth.
  String urlFor(String route) {
    final trimmed = route.trim();
    if (trimmed.isEmpty) return rootPrefix;
    if (trimmed.startsWith('#') ||
        trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('mailto:') ||
        trimmed.startsWith('tel:')) {
      return trimmed;
    }

    var pathPart = trimmed;
    var hashPart = '';
    final hashIdx = trimmed.indexOf('#');
    if (hashIdx != -1) {
      pathPart = trimmed.substring(0, hashIdx);
      hashPart = trimmed.substring(hashIdx);
    }

    final clean = normalizeSiteRoute(pathPart);
    if (clean == 'index') {
      final base = prettyUrls ? rootPrefix : '${rootPrefix}index.html';
      return '$base$hashPart';
    }
    if (clean == '404') {
      return '${rootPrefix}404.html$hashPart';
    }
    if (prettyUrls && !clean.endsWith('/index')) {
      return '$rootPrefix$clean/$hashPart';
    }
    return '$rootPrefix$clean.html$hashPart';
  }

  /// Resolves a static asset path (e.g. `'images/logo.svg'`) relative to the
  /// current page's directory depth.
  String asset(String assetPath) {
    var clean = assetPath.trim();
    while (clean.startsWith('./')) {
      clean = clean.substring(2);
    }
    while (clean.startsWith('/')) {
      clean = clean.substring(1);
    }
    return '$rootPrefix$clean';
  }

  /// Returns `true` when [route] refers to the same normalized page as [page].
  bool isActive(String route) {
    final target = normalizeSiteRoute(route);
    final current = normalizeSiteRoute(page.path);
    return target == current;
  }
}

/// Renders an XML `sitemap.xml` string for [pages] under [baseUrl].
String renderSitemap(
  List<SitePage> pages, {
  required String baseUrl,
  bool prettyUrls = false,
}) {
  final trimmedBase = baseUrl.endsWith('/')
      ? baseUrl.substring(0, baseUrl.length - 1)
      : baseUrl;

  final entries = <String>[];
  for (final page in pages) {
    if (page.excludeFromSitemap) continue;
    final (_, pubPath, is404) = resolvePagePaths(
      page.path,
      prettyUrls: prettyUrls,
    );
    if (is404) continue;
    final loc = page.canonicalUrl ?? '$trimmedBase$pubPath';
    final fields = <String>['    <loc>${_escapeHtml(loc)}</loc>'];
    if (page.lastModified != null) {
      final d = page.lastModified!.toUtc();
      final isoDate =
          '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
      fields.add('    <lastmod>$isoDate</lastmod>');
    }
    if (page.changeFreq != null) {
      fields.add('    <changefreq>${page.changeFreq!.name}</changefreq>');
    }
    if (page.priority != null) {
      final clamped = page.priority!.clamp(0.0, 1.0).toStringAsFixed(1);
      fields.add('    <priority>$clamped</priority>');
    }
    entries.add('  <url>\n${fields.join('\n')}\n  </url>');
  }

  return '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n'
      '${entries.join('\n')}${entries.isNotEmpty ? '\n' : ''}'
      '</urlset>\n';
}

/// Single syndicated entry inside an [RssFeed].
class RssItem {
  /// Entry headline.
  final String title;

  /// Absolute permalink URL (or site-relative path resolved against `RssFeed.siteUrl`).
  final String link;

  /// Plain-text or summary description of the entry.
  final String description;

  /// Publication timestamp.
  final DateTime? pubDate;

  /// Optional author name or email.
  final String? author;

  /// Optional unique identifier (defaults to resolved [link]).
  final String? guid;

  /// Optional topic/tag categories.
  final List<String> categories;

  /// Creates an [RssItem].
  const RssItem({
    required this.title,
    required this.link,
    required this.description,
    this.pubDate,
    this.author,
    this.guid,
    this.categories = const [],
  });
}

/// Configuration for generating an RSS 2.0 XML feed (`rss.xml`).
class RssFeed {
  /// Channel title (e.g. `'Hasty Engineering Blog'`).
  final String title;

  /// Absolute site URL (e.g. `'https://example.com'`).
  final String siteUrl;

  /// Channel summary description.
  final String description;

  /// BCP-47 language tag (defaults to `'en'`).
  final String language;

  /// Ordered feed items (typically newest first).
  final List<RssItem> items;

  /// Creates an [RssFeed] definition.
  const RssFeed({
    required this.title,
    required this.siteUrl,
    required this.description,
    this.language = 'en',
    this.items = const [],
  });
}

const _rfc822Weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _rfc822Months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatRfc822Date(DateTime dt) {
  final u = dt.toUtc();
  final wd = _rfc822Weekdays[u.weekday - 1];
  final mon = _rfc822Months[u.month - 1];
  final day = u.day.toString().padLeft(2, '0');
  final hh = u.hour.toString().padLeft(2, '0');
  final mm = u.minute.toString().padLeft(2, '0');
  final ss = u.second.toString().padLeft(2, '0');
  return '$wd, $day $mon ${u.year} $hh:$mm:$ss GMT';
}

/// Renders an [RssFeed] to a valid RSS 2.0 XML document string.
String renderRssFeed(RssFeed feed, {String feedPath = '/rss.xml'}) {
  final trimmedSite = feed.siteUrl.endsWith('/')
      ? feed.siteUrl.substring(0, feed.siteUrl.length - 1)
      : feed.siteUrl;
  final normalizedFeedPath = feedPath.startsWith('/') ? feedPath : '/$feedPath';
  final selfHref = '$trimmedSite$normalizedFeedPath';

  final itemBlocks = <String>[];
  for (final item in feed.items) {
    final resolvedLink =
        item.link.startsWith('http://') || item.link.startsWith('https://')
        ? item.link
        : '$trimmedSite${item.link.startsWith('/') ? item.link : '/${item.link}'}';
    final resolvedGuid = item.guid ?? resolvedLink;
    final fields = <String>[
      '      <title>${_escapeHtml(item.title)}</title>',
      '      <link>${_escapeHtml(resolvedLink)}</link>',
      '      <guid>${_escapeHtml(resolvedGuid)}</guid>',
      '      <description>${_escapeHtml(item.description)}</description>',
      if (item.pubDate != null)
        '      <pubDate>${_formatRfc822Date(item.pubDate!)}</pubDate>',
      if (item.author != null && item.author!.isNotEmpty)
        '      <author>${_escapeHtml(item.author!)}</author>',
      for (final cat in item.categories)
        '      <category>${_escapeHtml(cat)}</category>',
    ];
    itemBlocks.add('    <item>\n${fields.join('\n')}\n    </item>');
  }

  return '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">\n'
      '  <channel>\n'
      '    <title>${_escapeHtml(feed.title)}</title>\n'
      '    <link>${_escapeHtml(trimmedSite)}</link>\n'
      '    <description>${_escapeHtml(feed.description)}</description>\n'
      '    <language>${_escapeHtml(feed.language)}</language>\n'
      '    <atom:link href="${_escapeAttr(selfHref)}" rel="self" type="application/rss+xml"/>\n'
      '${itemBlocks.isNotEmpty ? '${itemBlocks.join('\n')}\n' : ''}'
      '  </channel>\n'
      '</rss>\n';
}

/// Configuration for generating a `robots.txt` crawler policy file.
class RobotsConfig {
  /// Target crawler `User-agent` (defaults to `'*'`).
  final String userAgent;

  /// Explicitly allowed URL prefixes (defaults to `['/']`).
  final List<String> allow;

  /// Disallowed URL prefixes.
  final List<String> disallow;

  /// Optional explicit sitemap URL override.
  final String? sitemapUrl;

  /// Creates a [RobotsConfig].
  const RobotsConfig({
    this.userAgent = '*',
    this.allow = const ['/'],
    this.disallow = const [],
    this.sitemapUrl,
  });
}

/// Renders a standard `robots.txt` file string.
String renderRobotsTxt({
  RobotsConfig config = const RobotsConfig(),
  String? defaultSitemapUrl,
}) {
  final lines = <String>[
    'User-agent: ${config.userAgent}',
    for (final path in config.allow) 'Allow: $path',
    for (final path in config.disallow) 'Disallow: $path',
  ];
  final resolvedSitemap = config.sitemapUrl ?? defaultSitemapUrl;
  if (resolvedSitemap != null && resolvedSitemap.isNotEmpty) {
    lines.add('');
    lines.add('Sitemap: $resolvedSitemap');
  }
  return '${lines.join('\n')}\n';
}
