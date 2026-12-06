import 'dart:io';

import 'package:hasty/hasty.dart';
import 'package:test/test.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Color, Shadows & Style merging
  // ---------------------------------------------------------------------------

  group('Color extensions & Style composition', () {
    test('Color.hsl, Color.hsla, and Color.cssVar', () {
      expect(const Color.hsl(210, 80, 50).toString(), 'hsl(210, 80%, 50%)');
      expect(
        const Color.hsla(210, 80, 50, 0.5).toString(),
        'hsla(210, 80%, 50%, 0.5)',
      );
      expect(Color.cssVar('accent').toString(), 'var(--accent)');
      expect(Color.cssVar('--surface').toString(), 'var(--surface)');
    });

    test('Color.withOpacity converts hex and rgb colors to rgba', () {
      expect(
        Colors.blue.withOpacity(0.2).toString(),
        'rgba(59, 130, 246, 0.2)',
      );
      expect(
        const Color.hex('#f0a').withOpacity(0.5).toString(),
        'rgba(255, 0, 170, 0.5)',
      );
      expect(
        const Color.rgb(10, 20, 30).withOpacity(0.75).toString(),
        'rgba(10, 20, 30, 0.75)',
      );
      expect(
        Color.cssVar('accent').withOpacity(0.25).toString(),
        'color-mix(in srgb, var(--accent) 25%, transparent)',
      );
    });

    test('Style new properties render valid CSS', () {
      final s = Style(
        fontStyle: FontStyle.italic,
        textTransform: TextTransform.uppercase,
        whiteSpace: WhiteSpace.nowrap,
        borderStyle: BorderStyle.dashed,
        boxShadow: Shadows.md,
        cursor: Cursor.pointer,
        boxSizing: BoxSizing.borderBox,
        objectFit: ObjectFit.cover,
        transition: 'opacity 0.2s ease',
        gridTemplateColumns: 'repeat(3, 1fr)',
      );
      expect(s.inlineStyle, contains('font-style: italic'));
      expect(s.inlineStyle, contains('text-transform: uppercase'));
      expect(s.inlineStyle, contains('white-space: nowrap'));
      expect(s.inlineStyle, contains('border-style: dashed'));
      expect(s.inlineStyle, contains('box-shadow: ${Shadows.md}'));
      expect(s.inlineStyle, contains('cursor: pointer'));
      expect(s.inlineStyle, contains('box-sizing: border-box'));
      expect(s.inlineStyle, contains('object-fit: cover'));
      expect(s.inlineStyle, contains('transition: opacity 0.2s ease'));
      expect(s.inlineStyle, contains('grid-template-columns: repeat(3, 1fr)'));
    });

    test('Style.merge and + override fields without duplicate CSS keys', () {
      const base = Style(padding: 16, color: Colors.black, borderRadius: 8);
      const override = Style(padding: 24, color: Colors.indigo);
      final combined = base + override;

      expect(combined.padding, 24);
      expect(combined.color, Colors.indigo);
      expect(combined.borderRadius, 8);
      expect('padding:'.allMatches(combined.inlineStyle).length, 1);

      final stackHtml = renderHtml(
        vStack(style: const Style(display: Display.inlineFlex)),
      );
      expect(stackHtml, contains('display: inline-flex'));
      expect('display:'.allMatches(stackHtml).length, 1);

      final navHtml = renderHtml(
        navBar(links: const [], style: const Style(gap: 24)),
      );
      expect(navHtml, contains('gap: 24px'));
      expect('gap:'.allMatches(navHtml).length, 1);
    });
  });

  // ---------------------------------------------------------------------------
  // StyleSheet, CssRule & MediaQuery
  // ---------------------------------------------------------------------------

  group('StyleSheet', () {
    test('renders reset, :root variables, rules, and media queries', () {
      final sheet = StyleSheet(
        includeReset: true,
        variables: {'accent': '#6366f1', '--bg': '#ffffff'},
        rules: [
          const CssRule('body', Style(fontFamily: 'sans-serif'), {
            'background': 'var(--bg)',
          }),
          const CssRule(
            '.btn:hover',
            Style(opacity: 0.9, cursor: Cursor.pointer),
          ),
        ],
        mediaQueries: [
          const MediaQuery(
            maxWidth: 768,
            rules: [CssRule('.grid', Style(gridTemplateColumns: '1fr'))],
          ),
        ],
      );

      final css = sheet.render();
      expect(css, contains('box-sizing: border-box;'));
      expect(css, contains(':root {'));
      expect(css, contains('--accent: #6366f1;'));
      expect(css, contains('--bg: #ffffff;'));
      expect(css, contains('.btn:hover {'));
      expect(css, contains('cursor: pointer;'));
      expect(css, contains('@media (max-width: 768px) {'));
      expect(css, contains('grid-template-columns: 1fr;'));

      final minified = sheet.render(minify: true);
      expect(minified, isNot(contains('\n')));
      expect(minified, contains('@media (max-width: 768px){.grid{'));
    });
  });

  // ---------------------------------------------------------------------------
  // New Layout Primitives
  // ---------------------------------------------------------------------------

  group('Extended layout primitives', () {
    test('grid supports fixed columns and responsive minChildWidth', () {
      final fixed = renderHtml(grid(columns: 3, gap: 16, children: [p('A')]));
      expect(fixed, contains('display: grid'));
      expect(
        fixed,
        contains('grid-template-columns: repeat(3, minmax(0, 1fr))'),
      );
      expect(fixed, contains('gap: 16px'));

      final responsive = renderHtml(grid(minChildWidth: 240, gap: 12));
      expect(
        responsive,
        contains('grid-template-columns: repeat(auto-fit, minmax(240px, 1fr))'),
      );
    });

    test('wrap renders a flex-wrap row with gap', () {
      final html = renderHtml(
        wrap(gap: 8, children: [badge('One', color: Colors.blue)]),
      );
      expect(html, contains('display: flex'));
      expect(html, contains('flex-wrap: wrap'));
      expect(html, contains('gap: 8px'));
    });

    test('container centers content with auto horizontal margins', () {
      final html = renderHtml(
        container(maxWidth: 1024, padding: 24, child: p('Centered')),
      );
      expect(html, contains('max-width: 1024px'));
      expect(html, contains('margin-left: auto'));
      expect(html, contains('margin-right: auto'));
      expect(html, contains('padding-left: 24px'));
      expect(html, contains('<p>Centered</p>'));
    });

    test('expanded and fixed-size spacer', () {
      final exp = renderHtml(expanded(flex: 2, child: p('Wide')));
      expect(exp, contains('flex: 2'));
      expect(exp, contains('min-width: 0px'));

      final sp = renderHtml(spacer(size: 20));
      expect(sp, contains('width: 20px'));
      expect(sp, contains('height: 20px'));
    });

    test('divider supports horizontal and vertical axes', () {
      final horiz = renderHtml(divider(spacing: 16));
      expect(horiz, contains('role="separator"'));
      expect(horiz, contains('border-top: 1px solid #d1d5db'));

      final vert = renderHtml(divider(axis: Axis.vertical));
      expect(vert, contains('align-self: stretch'));
      expect(vert, contains('width: 1px'));
    });

    test('fragment renders sibling children without wrapper tag', () {
      final html = renderHtml(
        div(
          children: [
            fragment([p('First'), p('Second')]),
          ],
        ),
      );
      expect(html, equals('<div>\n  <p>First</p>\n  <p>Second</p>\n</div>\n'));
    });
  });

  // ---------------------------------------------------------------------------
  // Rich Inline Text & New Semantic Tags
  // ---------------------------------------------------------------------------

  group('Rich inline content & semantic HTML5 tags', () {
    test('p and li render mixed inline nodes cleanly without stray spaces', () {
      final html = renderHtml(
        p([
          txt('Hi, I am '),
          strong('Ben'),
          txt(' and I use '),
          a(href: 'https://dart.dev', content: 'Dart'),
          txt('.'),
        ]),
      );
      expect(
        html.trim(),
        '<p>Hi, I am <strong>Ben</strong> and I use <a href="https://dart.dev">Dart</a>.</p>',
      );
    });

    test(
      'pre + code preserves exact code whitespace without extra leading newline',
      () {
        final html = renderHtml(pre(code('void main() {\n  print(1);\n}')));
        expect(html, '<pre><code>void main() {\n  print(1);\n}</code></pre>\n');
      },
    );

    test('comment escapes double hyphens and is omitted when minified', () {
      final html = renderHtml(comment('section -- header'));
      expect(html.trim(), '<!-- section - - header -->');
      expect(renderHtml(comment('note'), minify: true), isEmpty);
    });

    test('details, summary, dialog, aside, figure, and dl tags', () {
      final disclosure = renderHtml(
        details(
          summaryText: 'More info',
          open: true,
          children: [p('Hidden details')],
        ),
      );
      expect(disclosure, contains('<details open>'));
      expect(disclosure, contains('<summary>More info</summary>'));

      final modal = renderHtml(
        dialog(open: true, aria: {'modal': 'true'}, children: [p('Hello')]),
      );
      expect(modal, contains('<dialog aria-modal="true" open>'));

      final fig = renderHtml(
        figure(
          children: [
            img(src: 'chart.png', alt: 'Chart', loading: 'lazy'),
            figcaption('Figure 1'),
          ],
        ),
      );
      expect(fig, contains('loading="lazy"'));
      expect(fig, contains('<figcaption>Figure 1</figcaption>'));

      final specs = renderHtml(dl(children: [dt('OS'), dd('Linux')]));
      expect(specs, contains('<dl>'));
      expect(specs, contains('<dt>OS</dt>'));
      expect(specs, contains('<dd>Linux</dd>'));
    });

    test('new ButtonVariants (outline, danger, ghost) and disabled state', () {
      final outlineBtn = renderHtml(
        button('Outline', variant: ButtonVariant.outline),
      );
      expect(outlineBtn, contains('border: 1px solid #3b82f6'));

      final dangerBtn = renderHtml(
        button('Delete', variant: ButtonVariant.danger, disabled: true),
      );
      expect(dangerBtn, contains('background-color: #ef4444'));
      expect(dangerBtn, contains(' disabled>'));
    });

    test(
      'script preserves JS operators while preventing </script> breakout (case-insensitive)',
      () {
        final js = renderHtml(
          script(
            content: 'if (a < b && c > d) { const s = "</script></SCRIPT>"; }',
          ),
        );
        expect(js, contains('if (a < b && c > d)'));
        expect(js, contains(r'<\/script>'));
        expect(js, contains(r'<\/SCRIPT>'));
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Extended Components
  // ---------------------------------------------------------------------------

  group('Extended UI components', () {
    test('badge subtle and outline variants', () {
      final subtle = renderHtml(
        badge('Beta', color: Colors.indigo, variant: BadgeVariant.subtle),
      );
      expect(subtle, contains('rgba(99, 102, 241, 0.15)'));
      expect(subtle, contains('color: #6366f1'));

      final outline = renderHtml(
        badge('Tag', color: Colors.teal, variant: BadgeVariant.outline),
      );
      expect(outline, contains('border: 1px solid #14b8a6'));
    });

    test('alert renders role="alert", title, and variant styling', () {
      final html = renderHtml(
        alert(
          'Deployment succeeded.',
          title: 'Success',
          variant: AlertVariant.success,
        ),
      );
      expect(html, contains('role="alert"'));
      expect(html, contains('>Success</strong>'));
      expect(html, contains('Deployment succeeded.'));
      expect(html, contains('border-left: 4px solid #22c55e'));
    });

    test('accordion and accordionItem render details/summary elements', () {
      final html = renderHtml(
        accordion(
          items: [
            accordionItem(
              title: 'What is Hasty?',
              open: true,
              children: [p('A static site generator.')],
            ),
          ],
        ),
      );
      expect(html, contains('<details'));
      expect(html, contains(' open>'));
      expect(html, contains('What is Hasty?'));
    });

    test('breadcrumb marks final item with aria-current="page"', () {
      final html = renderHtml(
        breadcrumb(
          items: const [
            BreadcrumbItem('Home', href: '/'),
            BreadcrumbItem('Docs', href: '/docs'),
            BreadcrumbItem('Components'),
          ],
        ),
      );
      expect(html, contains('aria-label="Breadcrumb"'));
      expect(html, contains('href="/docs"'));
      expect(html, contains('aria-current="page"'));
      expect(html, contains('>Components</span>'));
    });

    test('heroSection, avatar, progressBar, and codeBlock', () {
      final hero = renderHtml(
        heroSection(
          eyebrow: 'v0.0.4',
          title: 'Build Faster',
          subtitle: 'Zero CSS stress.',
          actions: [button('Get Started', variant: ButtonVariant.primary)],
        ),
      );
      expect(hero, contains('Build Faster'));
      expect(hero, contains('v0.0.4'));
      expect(hero, contains('Get Started'));

      final initialsAvatar = renderHtml(avatar(initials: 'BL', size: 48));
      expect(initialsAvatar, contains('>BL<'));
      expect(initialsAvatar, contains('border-radius: 24px'));

      final bar = renderHtml(
        progressBar(value: 75, max: 100, label: 'Build', showPercentage: true),
      );
      expect(bar, contains('role="progressbar"'));
      expect(bar, contains('width: 75%'));
      expect(bar, contains('>75%<'));

      final snippet = renderHtml(
        codeBlock('final x = 1 < 2;', language: 'dart', filename: 'main.dart'),
      );
      expect(snippet, contains('main.dart'));
      expect(snippet, contains('class="language-dart"'));
      expect(snippet, contains('final x = 1 &lt; 2;'));
    });
  });

  // ---------------------------------------------------------------------------
  // Markdown-to-Node Converter
  // ---------------------------------------------------------------------------

  group('markdown()', () {
    test('converts headings with auto-slug IDs and deduplicates slugs', () {
      final html = renderHtml(
        markdown('# Hello, World!\n\n## Intro\n\n## Intro'),
      );
      expect(html, contains('<h1 id="hello-world">Hello, World!</h1>'));
      expect(html, contains('<h2 id="intro">Intro</h2>'));
      expect(html, contains('<h2 id="intro-2">Intro</h2>'));
    });

    test('parses inline formatting while preserving snake_case identifiers', () {
      final html = renderHtml(
        markdown(
          'Functions: display_board, play_round, and check_win are _quietly_ **fast** with `code` and ~~old~~ [links](https://example.com).',
        ),
      );
      expect(html, contains('display_board, play_round, and check_win'));
      expect(html, contains('<em>quietly</em>'));
      expect(html, contains('<strong>fast</strong>'));
      expect(html, contains('<code>code</code>'));
      expect(html, contains('<del>old</del>'));
      expect(html, contains('<a href="https://example.com">links</a>'));
    });

    test('parses fenced code blocks, lists, blockquotes, images, and hr', () {
      const md = '''
> A wise quote.

- First item
- Second item

1. Step one
2. Step two

---

![Diagram](./diagram.png)

```dart
void main() {
  print('<safe>');
}
```
''';
      final html = renderHtml(markdown(md));
      expect(html, contains('<blockquote>'));
      expect(html, contains('<ul>'));
      expect(html, contains('<ol>'));
      expect(html, contains('<hr>'));
      expect(html, contains('<img src="./diagram.png" alt="Diagram">'));
      expect(html, contains('<code class="language-dart">'));
      expect(html, contains('&lt;safe&gt;'));
    });

    test('escapes raw HTML in untrusted markdown input', () {
      final html = renderHtml(markdown('Hello <script>alert(1)</script>!'));
      expect(html, isNot(contains('<script>')));
      expect(html, contains('&lt;script&gt;alert(1)&lt;/script&gt;'));
    });
  });

  // ---------------------------------------------------------------------------
  // Document rendering & Multi-page Site Generation
  // ---------------------------------------------------------------------------

  group('renderDocument & emitSite', () {
    test(
      'renderDocument includes SEO meta, stylesheets, scripts, and escapes title',
      () {
        final doc = renderDocument(
          h1('Home'),
          title: 'Ben & Co <Site>',
          description: 'Portfolio & blog',
          favicon: '/favicon.ico',
          meta: {'author': 'Ben', 'og:title': 'Ben & Co'},
          stylesheets: ['./app.css'],
          scripts: ['./app.js'],
          styleSheet: const StyleSheet(
            rules: [CssRule('body', Style(margin: 0))],
            rawCss: '/* </STYLE> */',
          ),
          bodyStyle: const Style(backgroundColor: Colors.white),
        );

        expect(doc, contains('<!DOCTYPE html>'));
        expect(doc, contains(r'<\/STYLE>'));
        expect(doc, contains('<title>Ben &amp; Co &lt;Site&gt;</title>'));
        expect(
          doc,
          contains('<meta name="description" content="Portfolio &amp; blog">'),
        );
        expect(doc, contains('<meta name="author" content="Ben">'));
        expect(
          doc,
          contains('<meta property="og:title" content="Ben &amp; Co">'),
        );
        expect(doc, contains('<link rel="icon" href="/favicon.ico">'));
        expect(doc, contains('<link rel="stylesheet" href="./app.css">'));
        expect(doc, contains('<script src="./app.js" defer></script>'));
        expect(doc, contains('<style>'));
        expect(doc, contains('margin: 0px;'));
        expect(doc, contains('<body style="background-color: #ffffff">'));
      },
    );

    test(
      'emitSite writes pages, shared CSS with relative paths, layout, and sitemap.xml',
      () async {
        final tmp = await Directory.systemTemp.createTemp('hasty_site_test_');
        addTearDown(() async {
          if (await tmp.exists()) await tmp.delete(recursive: true);
        });

        await emitSite(
          [
            SitePage(path: 'index', title: 'Home', body: p('Welcome')),
            SitePage(
              path: 'blog/first-post',
              title: 'First Post',
              body: markdown('# First Post\n\nHello world.'),
            ),
          ],
          outputDir: tmp.path,
          sharedStyleSheet: const StyleSheet(
            includeReset: true,
            rules: [CssRule('body', Style(fontFamily: 'sans-serif'))],
          ),
          layout: (body, page) => main_(id: 'shell', children: [body]),
          prettyUrls: true,
          generateSitemap: true,
          baseUrl: 'https://example.com',
          quiet: true,
        );

        final cssFile = File('${tmp.path}/styles.css');
        final indexFile = File('${tmp.path}/index.html');
        final postFile = File('${tmp.path}/blog/first-post/index.html');
        final sitemapFile = File('${tmp.path}/sitemap.xml');

        expect(await cssFile.exists(), isTrue);
        expect(await indexFile.exists(), isTrue);
        expect(await postFile.exists(), isTrue);
        expect(await sitemapFile.exists(), isTrue);

        final indexHtml = await indexFile.readAsString();
        expect(indexHtml, contains('href="./styles.css"'));
        expect(indexHtml, contains('id="shell"'));

        final postHtml = await postFile.readAsString();
        expect(postHtml, contains('href="../../styles.css"'));
        expect(postHtml, contains('<h1 id="first-post">First Post</h1>'));

        final sitemapXml = await sitemapFile.readAsString();
        expect(sitemapXml, contains('<loc>https://example.com/</loc>'));
        expect(
          sitemapXml,
          contains('<loc>https://example.com/blog/first-post/</loc>'),
        );
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Parser enhancements
  // ---------------------------------------------------------------------------

  group('Parser aliases, defaults, and URL values', () {
    test(
      'supports aliases, defaultsTo, option<T>(), flag(), and rest args',
      () {
        final parser = Parser()
          ..register(
            '--output',
            'Output directory',
            type: String,
            defaultsTo: 'build',
            aliases: ['-o', 'output'],
          )
          ..register('--minify', 'Minify HTML', aliases: ['-m']);

        expect(parser.anyFlagsParsed(), isFalse);
        expect(parser.option<String>('--output'), 'build');
        expect(parser.flag('--minify'), isFalse);

        parser.parse(['-o', 'public', '-m', '--', 'extra1', 'extra2']);
        expect(parser.anyFlagsParsed(), isTrue);
        expect(parser.option<String>('--output'), 'public');
        expect(parser.option<String>('output'), 'public');
        expect(parser.flag('--minify'), isTrue);
        expect(parser.rest, ['extra1', 'extra2']);
      },
    );

    test(
      'preserves = and : inside flag values regardless of separator order',
      () {
        final parser = Parser()..register('--url', 'Base URL', type: String);
        parser.parse(['--url=https://example.com:8080/path?a=1&b=2']);
        expect(
          parser.option<String>('--url'),
          'https://example.com:8080/path?a=1&b=2',
        );

        parser.parse(['--url:https://example.com?a=1&b=2']);
        expect(parser.option<String>('--url'), 'https://example.com?a=1&b=2');
      },
    );

    test('formatHelp includes aliases, types, and defaults', () {
      final parser = Parser()
        ..register(
          '--output',
          'Output directory',
          type: String,
          defaultsTo: 'build',
          aliases: ['-o'],
        );
      final help = parser.formatHelp();
      expect(help, contains('--output, -o'));
      expect(help, contains('argument type: `String`'));
      expect(help, contains('default: `build`'));
    });
  });

  // ---------------------------------------------------------------------------
  // CLI Runner (bin/hasty.dart -> runHastyCli)
  // ---------------------------------------------------------------------------

  group('runHastyCli', () {
    test(
      'returns 0 for --help and --version, 64 for empty args, 1 for missing file',
      () async {
        expect(await runHastyCli(['--help']), 0);
        expect(await runHastyCli(['--version']), 0);
        expect(await runHastyCli([]), 64);
        expect(await runHastyCli(['non_existent_script.dart']), 1);
      },
    );

    test('executes target build script and forwards CLI flags', () async {
      final tmp = await Directory.systemTemp.createTemp('hasty_cli_test_');
      addTearDown(() async {
        if (await tmp.exists()) await tmp.delete(recursive: true);
      });

      final code = await runHastyCli([
        'example/hasty_example.dart',
        '--output',
        tmp.path,
        '-mc',
      ]);
      expect(code, 0);
      expect(await File('${tmp.path}/index.html').exists(), isTrue);
      expect(await File('${tmp.path}/markdown-guide.html').exists(), isTrue);
      expect(await File('${tmp.path}/blog.html').exists(), isTrue);
      expect(await File('${tmp.path}/blog/release-1-0.html').exists(), isTrue);
      expect(
        await File('${tmp.path}/blog/zero-js-architecture.html').exists(),
        isTrue,
      );
      expect(
        await File('${tmp.path}/blog/upcoming-roadmap-draft.html').exists(),
        isFalse,
      );
      expect(await File('${tmp.path}/404.html').exists(), isTrue);
      expect(await File('${tmp.path}/styles.css').exists(), isTrue);
      expect(await File('${tmp.path}/sitemap.xml').exists(), isTrue);
      expect(await File('${tmp.path}/rss.xml').exists(), isTrue);
      expect(await File('${tmp.path}/robots.txt').exists(), isTrue);

      final indexHtml = await File('${tmp.path}/index.html').readAsString();
      expect(indexHtml, contains('hasty-tabs-arch-tabs'));
      expect(indexHtml, contains('<svg xmlns="http://www.w3.org/2000/svg"'));
      expect(indexHtml, contains('type="application/rss+xml"'));

      final guideHtml = await File(
        '${tmp.path}/markdown-guide.html',
      ).readAsString();
      expect(guideHtml, contains('aria-label="Table of contents"'));
      expect(guideHtml, contains('markdown-alert-note'));
      expect(guideHtml, contains('task-list-item'));

      final nestedPostHtml = await File(
        '${tmp.path}/blog/release-1-0.html',
      ).readAsString();
      expect(nestedPostHtml, contains('href="../styles.css"'));
      expect(nestedPostHtml, contains('href="../index.html"'));

      final cssText = await File('${tmp.path}/styles.css').readAsString();
      expect(cssText, contains('prefers-color-scheme: dark'));
      expect(cssText, contains('@keyframes pulse-glow'));
    });
  });
}
