# Hasty

A SwiftUI-inspired static site generator and type-safe HTML/CSS/SVG/Markdown builder for Dart. Compose complete static websites using pure, composable functions — no raw strings, no templates, no CSS stress.

## Highlights

- **SwiftUI / Flutter Layouts** — `vStack`, `hStack`, `zStack`, `grid` (fixed or auto-responsive `minChildWidth`), `wrap`, `container`, `expanded`, `spacer`, `padding`, `center`, `aspectRatio`, `sticky`, `divider`, and `fragment`.
- **Type-Safe CSS, Units & Dark Mode** — Compose `Style` objects with `+` or `copyWith`, mix `px`, `pct(100)`, `rem(1.25)`, `vh(100)`, and `CssSize.auto`, and generate `:root` + dark-mode variables, `@keyframes`, `@font-face`, and `@media` rules with `StyleSheet`.
- **GFM Markdown & Content Collections** — Zero-dependency `markdown()` parser with YAML frontmatter (`parseMarkdownDocument`, `loadMarkdownDirectory`), pipe tables, nested lists, task lists, GitHub-style `> [!NOTE]` callouts, auto-slug headings, and `extractHeadings()`.
- **Typed Inline SVG & Accessible UI Components** — Build vector graphics with `svg`, `svgPath`, `circle`, `rect`, and `linearGradient` without `raw()`, plus ready-made components (`heroSection`, `navBar`, `breadcrumb`, `tableOfContents`, `pagination`, `tabs`, `accordion`, `alert`, `card`, `statCard`, `badge`, `avatar`, `progressBar`, `codeBlock`, `siteFooter`).
- **Full Static Site Pipeline & Live-Reload CLI** — `emitSite` handles shared layouts with depth-aware `SiteContext` links, `public/` static asset copying, `prettyUrls`, `404.html`, `sitemap.xml`, `rss.xml`, and `robots.txt` — paired with `hasty init`, `hasty dev` (watch + SSE live reload), and `hasty serve`.
- **Multi-Platform Core** — Pure rendering (`renderHtml`, `renderDocument`, `renderSitemap`, `renderRssFeed`) runs everywhere Dart runs, including Native VM, Web, and Wasm.

## Installation

Add `hasty` to your `pubspec.yaml`:

```yaml
dependencies:
  hasty: ^1.0.0
```

Or activate the CLI globally to scaffold and preview sites:

```sh
dart pub global activate hasty
hasty init my_site --template blog
```

## Quick Start

```dart
import 'package:hasty/hasty.dart';

Future<void> main() async {
  final page = container(
    maxWidth: 800,
    padding: 24,
    child: vStack(
      id: 'app',
      style: Style(fontFamily: 'system-ui, sans-serif', gap: rem(1)),
      children: [
        h1('Hello, Hasty!', style: const Style(color: Colors.indigo)),
        p([
          txt('Built in '),
          strong('pure Dart'),
          txt(' — visit '),
          a(href: 'https://dart.dev', content: 'dart.dev'),
          txt('.'),
        ]),
      ],
    ),
  );

  await emit(page, title: 'Hello Hasty'); // writes build/index.html
}
```

## Core Concepts

### Layout Primitives

| Function         | HTML / CSS output                 | Description                                           |
|------------------|-----------------------------------|-------------------------------------------------------|
| `vStack`         | `<div>` (flex column)             | Vertical stack                                        |
| `hStack`         | `<div>` (flex row)                | Horizontal stack                                      |
| `zStack`         | `<div>` (`position: relative`)    | Layered stack (children use `Position.absolute`)      |
| `grid`           | `<div>` (CSS grid)                | Fixed `columns` or responsive `minChildWidth` grid    |
| `wrap`           | `<div>` (`flex-wrap: wrap`)       | Wraps chips/buttons onto multiple lines automatically |
| `container`      | `<div>` (`margin: 0 auto`)        | Horizontally centered max-width wrapper               |
| `expanded`       | `<div>` (`flex: n`)               | Expands proportionally inside `hStack` / `vStack`     |
| `spacer`         | `<div>` (`flex: 1` or fixed size) | Flexible or fixed-size space (`spacer(size: 24)`)     |
| `padding`        | `<div>`                           | Wraps a child with configurable padding               |
| `center`         | `<div>` (flex center)             | Centers a child horizontally and vertically           |
| `aspectRatio`    | `<div>` (`aspect-ratio`)          | Locks a child to an intrinsic ratio (`'16 / 9'`)      |
| `sticky`         | `<div>` (`position: sticky`)      | Pins headers or sidebars at `top`                     |
| `divider`        | `<div role="separator">`          | Horizontal or vertical (`Axis.vertical`) separator    |
| `fragment`       | Fragment (no wrapper tag)         | Groups sibling nodes without extra DOM wrappers       |
| `visuallyHidden` | `<span>` (`sr-only`)              | Screen-reader-only accessible label                   |

### Styles, CSS Units & Dark-Mode StyleSheets

Dimension fields accept numbers (`16` → `16px`), typed `CssSize` helpers (`pct(100)`, `rem(1.25)`, `vh(100)`, `CssSize.auto`, `cssCalc('100% - 2rem')`), or CSS strings:

```dart
final styles = StyleSheet(
  includeReset: true,
  variables: {'canvas': '#f8fafc', 'ink': '#1e293b', 'accent': '#6366f1'},
  darkVariables: {'canvas': '#0f172a', 'ink': '#f8fafc', 'accent': '#818cf8'},
  keyframes: [
    const Keyframes('fade-in', {
      'from': Style(opacity: 0),
      'to': Style(opacity: 1),
    }),
  ],
  rules: [
    CssRule(
      'body',
      Style(
        backgroundColor: Color.cssVar('canvas'),
        color: Color.cssVar('ink'),
        minHeight: vh(100),
      ),
    ),
    const CssRule('a:hover', Style(opacity: 0.85, cursor: Cursor.pointer)),
  ],
);
```

### GFM Markdown & YAML Frontmatter

Convert Markdown — including YAML frontmatter, pipe tables, nested lists, task lists (`- [x]`), autolinks, and `> [!NOTE]` callouts — directly into safe Hasty `Node`s:

```dart
final posts = await loadMarkdownDirectory('content/posts'); // excludes draft: true
for (final post in posts) {
  print('${post.title} (${post.readingTime.inMinutes} min read)');
  final toc = tableOfContents(post.headings);
  final articleNode = post.toNode(headingAnchors: true);
}
```

### Typed Inline SVG

Embed crisp vector icons and illustrations without unsafe `raw()` HTML strings:

```dart
final checkIcon = svg(
  width: 20,
  height: 20,
  viewBox: '0 0 24 24',
  fill: Colors.transparent,
  stroke: Colors.emerald,
  strokeWidth: 2,
  children: [
    polyline(points: '20 6 9 17 4 12', strokeLinecap: 'round', strokeLinejoin: 'round'),
  ],
);
```

### Multi-Page Sites, Assets, RSS & Sitemaps

```dart
await emitSite(
  [
    SitePage(path: 'index', title: 'Home', body: homeView()),
    SitePage.fromMarkdown(postDoc, path: 'blog/${postDoc.slug}'),
  ],
  outputDir: 'build',
  assetsDir: 'public',
  clean: true,
  sharedStyleSheet: styles,
  layoutWithContext: (content, ctx) => vStack(
    children: [
      navBar(links: [
        navLink(label: 'Home', href: ctx.urlFor('/'), active: ctx.isActive('/')),
        navLink(label: 'Blog', href: ctx.urlFor('/blog')),
      ]),
      main_(id: 'main', children: [content]),
    ],
  ),
  notFoundPage: SitePage(path: '404', title: 'Not Found', body: h1('404')),
  prettyUrls: true,
  generateSitemap: true,
  generateRobotsTxt: true,
  rssFeed: RssFeed(
    title: 'Engineering Blog',
    siteUrl: 'https://example.com',
    description: 'Updates and release notes.',
    items: [
      RssItem(
        title: 'Hasty 1.0',
        link: '/blog/hasty-1-0/',
        description: 'Static sites in pure Dart.',
      ),
    ],
  ),
  baseUrl: 'https://example.com',
);
```

## CLI Workflow

```sh
# Scaffold a starter project (minimal | blog | docs)
hasty init my_site --template docs

# Watch files, rebuild on save, and live-reload open browser tabs via SSE
hasty dev site.dart --port 8080

# Run a production build forwarding flags to your script
hasty site.dart --output dist --minify

# Serve any static directory locally
hasty serve dist --port 8080 --host 127.0.0.1
```

## Guides & Full Showcase

- [Layouts, Units & Dark-Mode Styling](doc/layout-and-styling.md)
- [GFM Markdown, Frontmatter & Content Collections](doc/markdown-and-content.md)
- [Multi-Page Sites, Routing Context, Sitemaps & Feeds](doc/multi-page-sites.md)
- [CLI Reference (`init`, `dev`, `build`, `serve`) & Argument Parsing](doc/cli.md)
- [`example/hasty_example.dart`](example/hasty_example.dart) — Complete multi-page feature showcase.
