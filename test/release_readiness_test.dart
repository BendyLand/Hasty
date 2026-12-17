import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:hasty/cli.dart' show startStaticServer;
import 'package:hasty/hasty.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:test/test.dart';

Future<(int statusCode, String body, String contentType)> _httpGet(
  int port,
  String path,
) async {
  final client = HttpClient();
  try {
    final req = await client.get('127.0.0.1', port, path);
    final res = await req.close();
    final body = await utf8.decoder.bind(res).join();
    final ct = res.headers.contentType?.toString() ?? '';
    return (res.statusCode, body, ct);
  } finally {
    client.close(force: true);
  }
}

void main() {
  // ---------------------------------------------------------------------------
  // Phase 1 & 3: Units, Shorthand Overrides, Dark Mode, Keyframes & FontFace
  // ---------------------------------------------------------------------------

  group('CssSize units, shorthand Style overrides, and StyleSheet theming', () {
    test(
      'formats whole numbers without .0 and preserves fractional values',
      () {
        const whole = Style(padding: 16, lineHeight: 1.5, borderRadius: 2.5);
        expect(whole.inlineStyle, contains('padding: 16px'));
        expect(whole.inlineStyle, contains('line-height: 1.5'));
        expect(whole.inlineStyle, contains('border-radius: 2.5px'));
      },
    );

    test(
      'supports CssSize helpers (pct, rem, emSize, vh, vw, dvh, ch, calc)',
      () {
        final s = Style(
          width: pct(100),
          maxWidth: ch(65),
          minHeight: dvh(100),
          height: vh(50),
          padding: rem(1.25),
          marginLeft: CssSize.auto,
          fontSize: emSize(1.125),
          gap: vw(2),
          top: cssCalc('100% - 24px'),
          scrollMarginTop: px(80),
          aspectRatio: '16 / 9',
          pointerEvents: PointerEvents.none,
          userSelect: UserSelect.none,
        );
        final css = s.inlineStyle;
        expect(css, contains('width: 100%'));
        expect(css, contains('max-width: 65ch'));
        expect(css, contains('min-height: 100dvh'));
        expect(css, contains('height: 50vh'));
        expect(css, contains('padding: 1.25rem'));
        expect(css, contains('margin-left: auto'));
        expect(css, contains('font-size: 1.125em'));
        expect(css, contains('gap: 2vw'));
        expect(css, contains('top: calc(100% - 24px)'));
        expect(css, contains('scroll-margin-top: 80px'));
        expect(css, contains('aspect-ratio: 16 / 9'));
        expect(css, contains('pointer-events: none'));
        expect(css, contains('user-select: none'));
      },
    );

    test(
      'shorthand padding/margin/border/gap overrides clear stale longhands',
      () {
        const withLonghand = Style(
          paddingTop: 8,
          paddingBottom: 8,
          marginLeft: 12,
          borderColor: Colors.red,
          borderWidth: 2,
          rowGap: 10,
        );
        final overridden = withLonghand.copyWith(
          padding: 20,
          margin: 0,
          border: '1px solid #000',
          gap: 16,
        );
        final map = overridden.toMap();
        expect(map['padding'], '20px');
        expect(map.containsKey('padding-top'), isFalse);
        expect(map.containsKey('padding-bottom'), isFalse);
        expect(map['margin'], '0px');
        expect(map.containsKey('margin-left'), isFalse);
        expect(map['border'], '1px solid #000');
        expect(map.containsKey('border-color'), isFalse);
        expect(map.containsKey('border-width'), isFalse);
        expect(map['gap'], '16px');
        expect(map.containsKey('row-gap'), isFalse);
      },
    );

    test('Style and StyleSheet value equality and hashCode', () {
      const a = Style(padding: 16, color: Colors.indigo);
      final b = Style(padding: px(16), color: const Color.hex('#6366f1'));
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('StyleSheet renders darkVariables, FontFace, and Keyframes', () {
      final sheet = StyleSheet(
        fontFaces: const [
          FontFace(
            family: 'Inter',
            src: "url('/fonts/inter.woff2') format('woff2')",
            weight: FontWeight.semibold,
          ),
        ],
        variables: const {'bg': '#ffffff', 'fg': '#0f172a'},
        darkVariables: const {'bg': '#0f172a', 'fg': '#f8fafc'},
        keyframes: const [
          Keyframes('fade-in', {
            'from': Style(opacity: 0),
            'to': Style(opacity: 1),
          }),
        ],
        rules: [
          CssRule(
            'body',
            Style(
              backgroundColor: Color.cssVar('bg', fallback: '#fff'),
              color: Color.cssVar('fg'),
              animation: 'fade-in 0.2s ease',
            ),
          ),
        ],
      );

      final css = sheet.render();
      expect(css, contains('@font-face {'));
      expect(css, contains("font-family: 'Inter';"));
      expect(css, contains('font-weight: 600;'));
      expect(css, contains('@media (prefers-color-scheme: dark) {'));
      expect(css, contains(':root:not([data-theme="light"]) {'));
      expect(css, contains('[data-theme="dark"] {'));
      expect(css, contains('--bg: #0f172a;'));
      expect(css, contains('@keyframes fade-in {'));
      expect(css, contains('var(--bg, #fff)'));

      final minified = sheet.render(minify: true);
      expect(minified, isNot(contains('\n')));
      expect(
        minified,
        contains('@keyframes fade-in{from{opacity:0}to{opacity:1}}'),
      );
    });

    test('aspectRatio, sticky, and visuallyHidden layout/a11y helpers', () {
      final ar = renderHtml(
        aspectRatio(
          ratio: '16 / 9',
          child: img(src: 'v.jpg'),
        ),
      );
      expect(ar, contains('aspect-ratio: 16 / 9'));
      expect(ar, contains('overflow: hidden'));

      final st = renderHtml(sticky(top: 12, child: p('Pinned')));
      expect(st, contains('position: sticky'));
      expect(st, contains('top: 12px'));

      final sr = renderHtml(visuallyHidden('Close menu'));
      expect(sr, contains('clip: rect(0, 0, 0, 0)'));
      expect(sr, contains('Close menu'));
    });
  });

  // ---------------------------------------------------------------------------
  // Phase 2 & 4.1: GFM Markdown, Frontmatter, Content Loader & Security
  // ---------------------------------------------------------------------------

  group('GFM Markdown, frontmatter, and URL security', () {
    test('parses GFM pipe tables with column alignments and escaped pipes', () {
      const md = r'''
| Package | Align Center | Size |
| :--- | :---: | ---: |
| `hasty \| core` | **Yes** | 12 KB |
| other | No | 180 KB |
''';
      final html = renderHtml(markdown(md));
      expect(html, contains('<table>'));
      expect(html, contains('<thead>'));
      expect(html, contains('<tbody>'));
      expect(html, contains('text-align: left'));
      expect(html, contains('text-align: center'));
      expect(html, contains('text-align: right'));
      expect(html, contains('<code>hasty | core</code>'));
      expect(html, contains('<strong>Yes</strong>'));
    });

    test('parses nested lists and GFM task list checkboxes', () {
      const md = '''
- [x] Ship core renderer
- [ ] Write docs
  - Nested guide A
  - Nested guide B
    1. Sub-step 1
    2. Sub-step 2
''';
      final html = renderHtml(markdown(md));
      expect(html, contains('class="task-list-item"'));
      expect(html, contains('<input type="checkbox" disabled checked>'));
      expect(html, contains('<input type="checkbox" disabled>'));
      expect('<ul>'.allMatches(html).length, 2);
      expect(html, contains('<ol>'));
      expect(html, contains('Sub-step 2'));
    });

    test(
      'parses link/image titles, autolinks, heading anchors, and admonitions',
      () {
        const md = '''
## Quick Links

Visit [Dart](https://dart.dev "Dart SDK") or <https://pub.dev> or <team@example.com>.
![Logo](/logo.png "Brand Logo")

> [!WARNING]
> Always escape untrusted input.
''';
        final html = renderHtml(markdown(md, headingAnchors: true));
        expect(html, contains('href="#quick-links"'));
        expect(html, contains('class="heading-anchor"'));
        expect(
          html,
          contains('<a href="https://dart.dev" title="Dart SDK">Dart</a>'),
        );
        expect(html, contains('<a href="https://pub.dev">https://pub.dev</a>'));
        expect(
          html,
          contains('<a href="mailto:team@example.com">team@example.com</a>'),
        );
        expect(
          html,
          contains('<img src="/logo.png" alt="Logo" title="Brand Logo">'),
        );
        expect(html, contains('role="alert"'));
        expect(html, contains('markdown-alert-warning'));
      },
    );

    test('blocks javascript:, vbscript:, and unsafe data: URLs by default', () {
      const untrusted = '''
[XSS Link](javascript:alert(1))
[Spaced XSS](  JaVaScRiPt:alert(2) )
[Data HTML](data:text/html,<script>alert(3)</script>)
![SVG XSS](data:image/svg+xml,<svg onload="alert(4)">)
''';
      final html = renderHtml(markdown(untrusted));
      expect(html, isNot(contains('javascript:')));
      expect(html, isNot(contains('data:text/html')));
      expect(html, isNot(contains('data:image/svg+xml')));
      expect(html, contains('XSS Link'));
    });

    test(
      'parses YAML frontmatter, excerpts, reading time, and directory loader',
      () async {
        const rawDoc = '''
---
title: "Release 1.0"
description: Full static site pipeline.
date: 2026-12-06
draft: false
tags:
  - dart
  - ssg
---

First summary paragraph before the fold.

<!-- more -->

## Architecture

### Rendering

Detailed body content here.
''';
        final doc = parseMarkdownDocument(rawDoc, fallbackSlug: 'release-1-0');
        expect(doc.title, 'Release 1.0');
        expect(doc.description, 'Full static site pipeline.');
        expect(doc.date, DateTime.parse('2026-12-06'));
        expect(doc.draft, isFalse);
        expect(doc.tags, ['dart', 'ssg']);
        expect(doc.slug, 'release-1-0');
        expect(doc.excerpt, 'First summary paragraph before the fold.');
        expect(doc.readingTime.inMinutes, greaterThanOrEqualTo(1));
        expect(
          doc.headings,
          equals(const [
            MarkdownHeading(level: 2, text: 'Architecture', id: 'architecture'),
            MarkdownHeading(level: 3, text: 'Rendering', id: 'rendering'),
          ]),
        );

        final tmp = await Directory.systemTemp.createTemp('hasty_md_dir_');
        addTearDown(() async {
          if (await tmp.exists()) await tmp.delete(recursive: true);
        });

        await File(
          '${tmp.path}/older.md',
        ).writeAsString('---\ntitle: Older\ndate: 2026-01-01\n---\nOld body.');
        await File(
          '${tmp.path}/newer.md',
        ).writeAsString('---\ntitle: Newer\ndate: 2026-11-15\n---\nNew body.');
        await File(
          '${tmp.path}/secret-draft.md',
        ).writeAsString('---\ntitle: Secret\ndraft: true\n---\nDraft body.');

        final published = await loadMarkdownDirectory(tmp.path);
        expect(published.map((d) => d.title).toList(), ['Newer', 'Older']);

        final withDrafts = await loadMarkdownDirectory(
          tmp.path,
          includeDrafts: true,
        );
        expect(withDrafts.length, 3);
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Phase 2.3–2.5: emit, emitCss, emitSite (Assets, Context, RSS, Robots, 404)
  // ---------------------------------------------------------------------------

  group('emit, emitCss, and full emitSite pipeline', () {
    test('emit and emitCss write HTML and CSS files cleanly', () async {
      final tmp = await Directory.systemTemp.createTemp('hasty_emit_single_');
      addTearDown(() async {
        if (await tmp.exists()) await tmp.delete(recursive: true);
      });

      await emit(
        h1('Standalone'),
        outputDir: tmp.path,
        fileName: 'hello',
        title: 'Standalone Page',
        canonicalUrl: 'https://example.com/hello.html',
        quiet: true,
      );
      await emitCss(
        const StyleSheet(rules: [CssRule('h1', Style(color: Colors.indigo))]),
        outputDir: tmp.path,
        fileName: 'theme.css',
        quiet: true,
      );

      final html = await File('${tmp.path}/hello.html').readAsString();
      final css = await File('${tmp.path}/theme.css').readAsString();
      expect(
        html,
        contains(
          '<link rel="canonical" href="https://example.com/hello.html">',
        ),
      );
      expect(css, contains('color: #6366f1;'));
    });

    test(
      'emitSite supports clean, assetsDir, SiteContext, 404.html, RSS, and robots.txt',
      () async {
        final tmp = await Directory.systemTemp.createTemp('hasty_full_site_');
        addTearDown(() async {
          if (await tmp.exists()) await tmp.delete(recursive: true);
        });

        final assetsDir = Directory('${tmp.path}/public/img');
        await assetsDir.create(recursive: true);
        await File('${assetsDir.path}/logo.svg').writeAsString('<svg></svg>');

        final outDir = '${tmp.path}/dist';
        await Directory(outDir).create(recursive: true);
        final staleFile = File('$outDir/stale.html');
        await staleFile.writeAsString('stale');

        await emitSite(
          [
            SitePage(
              path: 'index',
              title: 'Home',
              body: p('Welcome'),
              priority: 1.0,
              changeFreq: SitemapChangeFreq.weekly,
              lastModified: DateTime.utc(2026, 12, 6),
            ),
            SitePage(
              path: 'blog/deep/post',
              title: 'Deep Post',
              body: p('Article'),
            ),
          ],
          outputDir: outDir,
          assetsDir: '${tmp.path}/public',
          clean: true,
          prettyUrls: true,
          notFoundPage: SitePage(
            path: '404',
            title: 'Not Found',
            body: h1('404 Missing'),
          ),
          layoutWithContext: (body, ctx) => div(
            children: [
              img(src: ctx.asset('img/logo.svg'), alt: 'Logo'),
              navBar(
                links: [
                  navLink(
                    label: 'Home',
                    href: ctx.urlFor('/'),
                    active: ctx.isActive('/'),
                  ),
                  navLink(
                    label: 'Post',
                    href: ctx.urlFor('blog/deep/post'),
                    active: ctx.isActive('blog/deep/post'),
                  ),
                ],
              ),
              body,
            ],
          ),
          baseUrl: 'https://example.com',
          generateSitemap: true,
          generateRobotsTxt: true,
          rssFeed: RssFeed(
            title: 'Blog Feed',
            siteUrl: 'https://example.com',
            description: 'Latest articles',
            items: [
              RssItem(
                title: 'Deep Post',
                link: '/blog/deep/post/',
                description: 'Summary',
                pubDate: DateTime.utc(2026, 12, 6, 12),
                categories: const ['dart'],
              ),
            ],
          ),
          quiet: true,
        );

        expect(await staleFile.exists(), isFalse);
        expect(await File('$outDir/img/logo.svg').exists(), isTrue);
        expect(await File('$outDir/404.html').exists(), isTrue);
        expect(await Directory('$outDir/404').exists(), isFalse);

        final deepHtml = await File(
          '$outDir/blog/deep/post/index.html',
        ).readAsString();
        expect(deepHtml, contains('src="../../../img/logo.svg"'));
        expect(deepHtml, contains('href="../../../"'));
        expect(deepHtml, contains('aria-current="page"'));
        expect(
          deepHtml,
          contains(
            '<link rel="canonical" href="https://example.com/blog/deep/post/">',
          ),
        );
        expect(deepHtml, contains('type="application/rss+xml"'));

        final sitemap = await File('$outDir/sitemap.xml').readAsString();
        expect(sitemap, contains('<lastmod>2026-12-06</lastmod>'));
        expect(sitemap, contains('<changefreq>weekly</changefreq>'));
        expect(sitemap, contains('<priority>1.0</priority>'));
        expect(sitemap, isNot(contains('404')));

        final rss = await File('$outDir/rss.xml').readAsString();
        expect(rss, contains('<rss version="2.0"'));
        expect(
          rss,
          contains('<link>https://example.com/blog/deep/post/</link>'),
        );
        expect(rss, contains('<category>dart</category>'));

        final robots = await File('$outDir/robots.txt').readAsString();
        expect(robots, contains('User-agent: *'));
        expect(robots, contains('Sitemap: https://example.com/sitemap.xml'));
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Phase 4.2 & 4.3: Typed SVG & New Static-Site Components
  // ---------------------------------------------------------------------------

  group('Typed inline SVG and new static-site components', () {
    test('renders typed svg, gradients, shapes, and paths without raw()', () {
      final graphic = svg(
        width: 24,
        height: 24,
        viewBox: '0 0 24 24',
        fill: Colors.transparent,
        stroke: Colors.indigo,
        strokeWidth: 2,
        children: [
          svgTitle('Checkmark'),
          defs(
            children: [
              linearGradient(
                id: 'grad',
                children: [
                  stop(offset: '0%', stopColor: Colors.indigo),
                  stop(offset: '100%', stopColor: Colors.teal),
                ],
              ),
            ],
          ),
          circle(cx: 12, cy: 12, r: 10),
          svgPath(d: 'M9 12l2 2 4-4', strokeLinecap: 'round'),
        ],
      );
      final html = renderHtml(graphic);
      expect(html, contains('<svg xmlns="http://www.w3.org/2000/svg"'));
      expect(html, contains('viewBox="0 0 24 24"'));
      expect(html, contains('<title>Checkmark</title>'));
      expect(html, contains('<linearGradient id="grad">'));
      expect(html, contains('<circle cx="12" cy="12" r="10"></circle>'));
      expect(html, contains('<path d="M9 12l2 2 4-4"'));
    });

    test('tableOfContents, pagination, tabs, skipLink, and siteFooter', () {
      final toc = renderHtml(
        tableOfContents(const [
          MarkdownHeading(level: 2, text: 'Setup', id: 'setup'),
          MarkdownHeading(level: 3, text: 'CLI', id: 'cli'),
        ]),
      );
      expect(toc, contains('aria-label="Table of contents"'));
      expect(toc, contains('href="#setup"'));
      expect(toc, contains('padding-left: 14px'));

      final pager = renderHtml(
        pagination(
          currentPage: 2,
          totalPages: 3,
          hrefBuilder: (p) => '/page/$p',
        ),
      );
      expect(pager, contains('aria-label="Pagination"'));
      expect(pager, contains('href="/page/1"'));
      expect(pager, contains('aria-current="page"'));
      expect(pager, contains('href="/page/3"'));

      final tabCss = tabsStyleSheet(groupName: 'demo').render();
      final tabNode = renderHtml(
        tabs(
          groupName: 'demo',
          items: [
            TabItem(label: 'Dart', content: p('Dart code')),
            TabItem(label: 'HTML', content: p('Generated HTML')),
          ],
        ),
      );
      expect(tabCss, contains('#demo-input-0:checked ~ #demo-panel-0'));
      expect(tabNode, contains('id="demo-input-0"'));
      expect(tabNode, contains('role="tabpanel"'));

      expect(renderHtml(skipLink()), contains('href="#main"'));

      final foot = renderHtml(
        siteFooter(
          brand: strong('Hasty'),
          description: 'Typed SSG for Dart.',
          columns: [
            FooterColumn(
              heading: 'Docs',
              links: [a(href: '/docs', content: 'Getting Started')],
            ),
          ],
          copyright: '© 2026 Bland Logic LLC',
        ),
      );
      expect(foot, contains('<footer'));
      expect(foot, contains('Getting Started'));
      expect(foot, contains('© 2026 Bland Logic LLC'));
    });
  });

  // ---------------------------------------------------------------------------
  // Phase 5 & 6: Parser Upgrades, HTTP Server, Live-Reload Dev, Init & Security
  // ---------------------------------------------------------------------------

  group('Parser upgrades, CLI serve/dev/init, security & metadata sync', () {
    test(
      'Parser supports positional args, --no-flag, -mp clustering, required, and multiple',
      () {
        final parser = Parser(allowPositional: true)
          ..register('--minify', 'Minify', defaultsTo: true, aliases: ['-m'])
          ..register('--pretty', 'Pretty', aliases: ['-p'])
          ..register('--tag', 'Tag', type: String, multiple: true)
          ..register('--env', 'Environment', type: String, required: true)
          ..register('--offset', 'Signed int', type: int);

        parser.parse([
          'site.dart',
          '--no-minify',
          '-p',
          '--tag',
          'a',
          '--tag=b',
          '--env',
          'prod',
          '--offset',
          '-10',
        ]);

        expect(parser.positional, ['site.dart']);
        expect(parser.flag('--minify'), isFalse);
        expect(parser.flag('--pretty'), isTrue);
        expect(parser.options<String>('--tag'), ['a', 'b']);
        expect(parser.option<String>('--env'), 'prod');
        expect(parser.option<int>('--offset'), -10);

        final clusterParser = Parser()
          ..register('--minify', 'M', aliases: ['-m'])
          ..register('--quiet', 'Q', aliases: ['-q']);
        clusterParser.parse(['-mq']);
        expect(clusterParser.flag('-m'), isTrue);
        expect(clusterParser.flag('-q'), isTrue);

        // Rejects another flag mistakenly consumed as a missing value
        final strictVal = Parser()
          ..register('--output', 'Out', type: String)
          ..register('--minify', 'Min');
        expect(
          () => strictVal.parse(['--output', '--minify']),
          throwsA(isA<ArgParseException>()),
        );
        // Allows Windows drive-letter positional paths without confusing `C:` for a flag
        final winPosParser = Parser(allowPositional: true)
          ..register('--port', 'Port', type: int, defaultsTo: 8080)
          ..register(
            '--template',
            'Template',
            type: String,
            aliases: ['template'],
          );
        winPosParser.parse([
          r'C:\Users\runneradmin\AppData\Local\Temp\my-blog',
          '--port',
          '0',
          'template:blog',
        ]);
        expect(winPosParser.positional, [
          r'C:\Users\runneradmin\AppData\Local\Temp\my-blog',
        ]);
        expect(winPosParser.option<int>('--port'), 0);
        expect(winPosParser.option<String>('--template'), 'blog');

        // Still rejects unknown hyphenated flags with `:` or `=`
        expect(
          () => winPosParser.parse(['--unknown:val']),
          throwsA(isA<ArgParseException>()),
        );
        expect(
          () => winPosParser.parse(['-u=val']),
          throwsA(isA<ArgParseException>()),
        );
      },
    );

    test(
      'hasty serve handles --host, MIME types, custom 404.html, and blocks traversal',
      () async {
        final tmp = await Directory.systemTemp.createTemp('hasty_serve_test_');
        addTearDown(() async {
          if (await tmp.exists()) await tmp.delete(recursive: true);
        });

        await File('${tmp.path}/index.html').writeAsString('<h1>Served</h1>');
        await File('${tmp.path}/styles.css').writeAsString('body{}');
        await File('${tmp.path}/404.html').writeAsString('<h1>Custom 404</h1>');
        await Directory('${tmp.path}/docs').create();
        await File(
          '${tmp.path}/docs/index.html',
        ).writeAsString('<h1>Docs</h1>');

        final stopCompleter = Completer<void>();
        final portCompleter = Completer<int>();
        final quietLog = Logger(level: Level.quiet);

        final cliFuture = runHastyCli(
          ['serve', '--host', '127.0.0.1', '--port', '0', tmp.path],
          logger: quietLog,
          stopSignal: stopCompleter.future,
          onServerListening: portCompleter.complete,
        );
        addTearDown(() {
          if (!stopCompleter.isCompleted) stopCompleter.complete();
        });

        final port = await Future.any<int>([
          portCompleter.future,
          cliFuture.then(
            (code) => throw StateError(
              '`hasty serve` exited prematurely with code $code before binding.',
            ),
          ),
        ]);
        final (okCode, okBody, okCt) = await _httpGet(port, '/');
        expect(okCode, 200);
        expect(okBody, contains('<h1>Served</h1>'));
        expect(okCt, contains('text/html'));

        final (cssCode, _, cssCt) = await _httpGet(port, '/styles.css');
        expect(cssCode, 200);
        expect(cssCt, contains('text/css'));

        final (dirCode, dirBody, _) = await _httpGet(port, '/docs');
        expect(dirCode, 200);
        expect(dirBody, contains('<h1>Docs</h1>'));

        final (notFoundCode, notFoundBody, _) = await _httpGet(
          port,
          '/missing-page',
        );
        expect(notFoundCode, 404);
        expect(notFoundBody, contains('Custom 404'));

        final (travCode, _, _) = await _httpGet(
          port,
          '/..%2F..%2Fetc%2Fpasswd',
        );
        expect(travCode, 403);

        stopCompleter.complete();
        expect(await cliFuture, 0);
      },
    );

    test(
      'startStaticServer injects liveReload SSE script in memory only',
      () async {
        final tmp = await Directory.systemTemp.createTemp('hasty_lr_test_');
        addTearDown(() async {
          if (await tmp.exists()) await tmp.delete(recursive: true);
        });

        final htmlFile = File('${tmp.path}/index.html');
        await htmlFile.writeAsString('<html><body><h1>Hi</h1></body></html>');

        final reloadCtrl = StreamController<void>.broadcast();
        final server = await startStaticServer(
          dirPath: tmp.path,
          host: '127.0.0.1',
          port: 0,
          liveReload: true,
          reloadEvents: reloadCtrl.stream,
        );
        addTearDown(() async {
          await reloadCtrl.close();
          await server.close(force: true);
        });

        final (code, servedHtml, _) = await _httpGet(server.port, '/');
        expect(code, 200);
        expect(servedHtml, contains('/__hasty_reload'));
        // File on disk must remain untouched!
        expect(
          await htmlFile.readAsString(),
          '<html><body><h1>Hi</h1></body></html>',
        );
      },
    );

    test(
      'hasty init scaffolds minimal, blog, and docs templates safely',
      () async {
        final tmp = await Directory.systemTemp.createTemp('hasty_init_test_');
        addTearDown(() async {
          if (await tmp.exists()) await tmp.delete(recursive: true);
        });

        final quietLog = Logger(level: Level.quiet);
        final blogDir = '${tmp.path}/my-blog';
        expect(
          await runHastyCli([
            'init',
            blogDir,
            '--template',
            'blog',
          ], logger: quietLog),
          0,
        );
        expect(await File('$blogDir/pubspec.yaml').exists(), isTrue);
        expect(await File('$blogDir/site.dart').exists(), isTrue);
        expect(
          await File('$blogDir/content/posts/welcome.md').exists(),
          isTrue,
        );

        // Refuses overwrite without --force
        expect(await runHastyCli(['init', blogDir], logger: quietLog), 1);
        // Allows overwrite with --force
        expect(
          await runHastyCli([
            'init',
            blogDir,
            '--template',
            'docs',
            '--force',
          ], logger: quietLog),
          0,
        );
        expect(
          await File('$blogDir/content/docs/getting-started.md').exists(),
          isTrue,
        );
      },
    );

    test('HTML comment and attribute escaping resist breakout payloads', () {
      final maliciousComment = renderHtml(
        comment('a --> <script>x</script> --!> -'),
      );
      expect(maliciousComment, isNot(contains('--> <script>')));
      expect(maliciousComment, isNot(contains('--!>')));

      final attrEscape = renderHtml(
        div(title: '"><img src=x onerror="alert(1)">'),
      );
      expect(
        attrEscape,
        equals(
          '<div title="&quot;><img src=x onerror=&quot;alert(1)&quot;>"></div>\n',
        ),
      );
    });

    test('pubspec.yaml version stays synchronized with hastyVersion', () async {
      final pubspec = await File('pubspec.yaml').readAsString();
      final match = RegExp(
        r'^version:\s*(\S+)',
        multiLine: true,
      ).firstMatch(pubspec);
      expect(match, isNotNull);
      expect(match!.group(1), equals(hastyVersion));
    });
  });
}
