import 'dart:io';

import 'package:hasty/hasty.dart';

// =============================================================================
// 1. Shared Site StyleSheet
//    - :root light variables + automatic & manual dark-mode `darkVariables`
//    - @keyframes animations (`Keyframes`)
//    - Zero-JS CSS tab rules (`tabsStyleSheet`) merged via `+`
//    - CssSize units (`rem`, `pct`, `ch`, `vh`, `px`) & `@media` breakpoints
// =============================================================================

final siteStyles =
    StyleSheet(
      includeReset: true,
      variables: const {
        'brand': '#6366f1',
        'brand-accent': '#14b8a6',
        'canvas': '#f8fafc',
        'surface': '#ffffff',
        'surface-muted': '#f1f5f9',
        'ink': '#0f172a',
        'ink-body': '#334155',
        'ink-muted': '#64748b',
        'border': '#cbd5e1',
        'code-inline-bg': 'rgba(99, 102, 241, 0.12)',
      },
      darkVariables: const {
        'brand': '#818cf8',
        'brand-accent': '#2dd4bf',
        'canvas': '#0b1120',
        'surface': '#1e293b',
        'surface-muted': '#0f172a',
        'ink': '#f8fafc',
        'ink-body': '#cbd5e1',
        'ink-muted': '#94a3b8',
        'border': '#334155',
        'code-inline-bg': 'rgba(129, 140, 248, 0.20)',
      },
      keyframes: const [
        Keyframes('pulse-glow', {
          '0%, 100%': Style(opacity: 1, transform: 'scale(1)'),
          '50%': Style(opacity: 0.78, transform: 'scale(1.04)'),
        }),
      ],
      rules: [
        const CssRule(
          'html',
          Style(
            fontFamily:
                'system-ui, -apple-system, BlinkMacSystemFont, sans-serif',
          ),
          {'scroll-behavior': 'smooth'},
        ),
        CssRule(
          'body',
          Style(
            backgroundColor: Color.cssVar('canvas'),
            color: Color.cssVar('ink-body'),
            minHeight: dvh(100),
            lineHeight: 1.65,
            transition: 'background-color 0.2s ease, color 0.2s ease',
          ),
        ),
        CssRule(
          'h1, h2, h3, h4',
          Style(
            color: Color.cssVar('ink'),
            scrollMarginTop: px(88),
            lineHeight: 1.25,
          ),
        ),
        CssRule('a', Style(color: Color.cssVar('brand'))),
        const CssRule('a:hover', Style(opacity: 0.85)),
        const CssRule(
          '.skip-link',
          Style(
            position: Position.fixed,
            top: -100,
            left: 16,
            zIndex: 100,
            transition: 'top 0.15s ease',
          ),
        ),
        const CssRule('.skip-link:focus', Style(top: 12)),
        const CssRule(
          'button',
          Style(transition: 'opacity 0.15s ease, transform 0.15s ease'),
        ),
        const CssRule(
          'button:hover:not(:disabled)',
          Style(
            opacity: 0.92,
            cursor: Cursor.pointer,
            transform: 'translateY(-1px)',
          ),
        ),
        const CssRule(
          '.hover-card',
          Style(transition: 'transform 0.18s ease, box-shadow 0.18s ease'),
        ),
        const CssRule(
          '.hover-card:hover',
          Style(transform: 'translateY(-3px)', boxShadow: Shadows.lg),
        ),
        const CssRule(
          '.pulse-badge',
          Style(animation: 'pulse-glow 3s ease-in-out infinite'),
        ),
        const CssRule(
          'dialog::backdrop',
          Style(
            backgroundColor: Color.rgba(15, 23, 42, 0.65),
            backdropFilter: 'blur(3px)',
          ),
        ),
        // Markdown prose typography & GFM table / task-list / anchor styling
        CssRule(
          '.markdown-prose h1, .markdown-prose h2, .markdown-prose h3',
          Style(
            color: Color.cssVar('ink'),
            marginTop: rem(1.5),
            marginBottom: rem(0.6),
            scrollMarginTop: px(88),
          ),
        ),
        CssRule(
          '.markdown-prose p, .markdown-prose ul, .markdown-prose ol, '
          '.markdown-prose blockquote, .markdown-prose pre, '
          '.markdown-prose table, .markdown-prose .markdown-alert',
          Style(marginBottom: rem(1)),
        ),
        const CssRule(
          '.markdown-prose ul, .markdown-prose ol',
          Style(paddingLeft: 22),
        ),
        const CssRule('.markdown-prose li', Style(marginBottom: 4)),
        CssRule(
          '.markdown-prose code',
          Style(
            fontFamily: 'ui-monospace, SFMono-Regular, Menlo, monospace',
            fontSize: rem(0.85),
            paddingTop: 2,
            paddingBottom: 2,
            paddingLeft: 6,
            paddingRight: 6,
            borderRadius: 4,
            backgroundColor: Color.cssVar('code-inline-bg'),
          ),
        ),
        const CssRule(
          '.markdown-prose pre',
          Style(
            backgroundColor: Colors.slate,
            color: Colors.offWhite,
            padding: 16,
            borderRadius: 8,
            overflowX: 'auto',
          ),
        ),
        const CssRule(
          '.markdown-prose pre code',
          Style(
            backgroundColor: Colors.transparent,
            color: Colors.offWhite,
            padding: 0,
          ),
        ),
        CssRule(
          '.markdown-prose blockquote',
          Style(
            borderLeft: '4px solid ${Color.cssVar('brand')}',
            paddingLeft: 14,
            color: Color.cssVar('ink-muted'),
            fontStyle: FontStyle.italic,
          ),
        ),
        CssRule(
          '.markdown-prose table',
          Style(
            width: pct(100),
            fontSize: 14,
            border: '1px solid ${Color.cssVar('border')}',
            borderRadius: 8,
            custom: const {'border-collapse': 'collapse'},
          ),
        ),
        CssRule(
          '.markdown-prose th, .markdown-prose td',
          Style(
            paddingTop: 8,
            paddingBottom: 8,
            paddingLeft: 12,
            paddingRight: 12,
            borderBottom: '1px solid ${Color.cssVar('border')}',
          ),
        ),
        CssRule(
          '.markdown-prose thead th',
          Style(
            backgroundColor: Color.cssVar('surface-muted'),
            color: Color.cssVar('ink'),
            fontWeight: FontWeight.semibold,
          ),
        ),
        CssRule(
          '.heading-anchor',
          Style(
            color: Color.cssVar('ink-muted'),
            textDecoration: TextDecoration.none,
            fontWeight: FontWeight.normal,
            opacity: 0.55,
            fontSize: rem(0.85),
          ),
        ),
        const CssRule('.heading-anchor:hover', Style(opacity: 1)),
      ],
      mediaQueries: const [
        MediaQuery(
          maxWidth: 820,
          rules: [
            CssRule(
              '.split-row',
              Style(display: Display.flex, flexWrap: FlexWrap.wrap),
            ),
            CssRule('.split-col', Style(minWidth: 280)),
            CssRule('.nav-links-wrap', Style(flexWrap: FlexWrap.wrap)),
          ],
        ),
      ],
    ) +
    tabsStyleSheet(groupName: 'arch-tabs') +
    tabsStyleSheet(groupName: 'cli-tabs', accentColor: Colors.teal);

// Reusable themed surface styles composed with `+` and `copyWith`
final _surfaceCardStyle = Style(
  backgroundColor: Color.cssVar('surface'),
  border: '1px solid ${Color.cssVar('border')}',
  boxShadow: Shadows.sm,
);

final _accentCardStyle =
    _surfaceCardStyle +
    Style(
      border: '1px solid ${Colors.indigo.withOpacity(0.55)}',
      boxShadow: Shadows.md,
    );

final _inputStyle = Style(
  padding: 9,
  borderRadius: 6,
  backgroundColor: Color.cssVar('canvas'),
  color: Color.cssVar('ink'),
  border: '1px solid ${Color.cssVar('border')}',
  fontSize: 14,
  width: pct(100),
  boxSizing: BoxSizing.borderBox,
);

// =============================================================================
// 2. Typed Inline SVG Illustrations & Icons (Zero `raw()` HTML Needed!)
// =============================================================================

Node _brandLogoSvg({int size = 32}) => svg(
  width: size,
  height: size,
  viewBox: '0 0 36 36',
  role: 'img',
  children: [
    svgTitle('Hasty Logo'),
    defs(
      children: [
        linearGradient(
          id: 'brand-grad',
          x1: '0%',
          y1: '0%',
          x2: '100%',
          y2: '100%',
          children: [
            stop(offset: '0%', stopColor: Colors.indigo),
            stop(offset: '100%', stopColor: Colors.teal),
          ],
        ),
      ],
    ),
    rect(
      width: 36,
      height: 36,
      rx: 9,
      style: const Style(custom: {'fill': 'url(#brand-grad)'}),
    ),
    svgPath(
      d: 'M11 10v16M25 10v16M11 18h14',
      stroke: Colors.white,
      strokeWidth: 3.2,
      strokeLinecap: 'round',
    ),
    circle(cx: 25, cy: 10, r: 2.4, fill: Colors.amber),
  ],
);

Node _architectureDiagramSvg() => svg(
  viewBox: '0 0 560 245',
  role: 'img',
  style: Style(width: pct(100), height: CssSize.auto, display: Display.block),
  children: [
    svgTitle('Hasty Static Compilation Pipeline Diagram'),
    defs(
      children: [
        linearGradient(
          id: 'hero-canvas',
          x1: '0%',
          y1: '0%',
          x2: '100%',
          y2: '100%',
          children: [
            stop(offset: '0%', stopColor: const Color.hex('#1e1b4b')),
            stop(offset: '55%', stopColor: const Color.hex('#312e81')),
            stop(offset: '100%', stopColor: const Color.hex('#134e4a')),
          ],
        ),
      ],
    ),
    rect(
      width: 560,
      height: 245,
      rx: 12,
      style: const Style(custom: {'fill': 'url(#hero-canvas)'}),
    ),
    // Decorative grid lines
    g(
      stroke: Colors.white,
      opacity: 0.08,
      strokeWidth: 1,
      children: [
        for (var y = 40; y < 240; y += 40) line(x1: 0, y1: y, x2: 560, y2: y),
        for (var x = 70; x < 560; x += 70) line(x1: x, y1: 0, x2: x, y2: 245),
      ],
    ),
    // Pipeline Stage Nodes (Dart DSL -> Pure Renderer -> Static Bundle)
    g(
      children: [
        rect(
          x: 34,
          y: 72,
          width: 136,
          height: 100,
          rx: 10,
          fill: const Color.rgba(255, 255, 255, 0.12),
          stroke: Colors.cyan,
          strokeWidth: 1.5,
        ),
        circle(cx: 62, cy: 100, r: 8, fill: Colors.cyan),
        polyline(
          points: '52 136 64 148 88 124',
          fill: Colors.transparent,
          stroke: Colors.emerald,
          strokeWidth: 3,
          strokeLinecap: 'round',
          strokeLinejoin: 'round',
        ),
        line(
          x1: 170,
          y1: 122,
          x2: 212,
          y2: 122,
          stroke: Colors.teal,
          strokeWidth: 2.5,
          strokeLinecap: 'round',
        ),
        polygon(points: '212,122 203,116 203,128', fill: Colors.teal),
        rect(
          x: 216,
          y: 58,
          width: 136,
          height: 128,
          rx: 12,
          fill: const Color.rgba(99, 102, 241, 0.28),
          stroke: Colors.indigo,
          strokeWidth: 2,
        ),
        circle(
          cx: 284,
          cy: 122,
          r: 28,
          fill: const Color.rgba(255, 255, 255, 0.14),
        ),
        svgPath(
          d: 'M274 122l7 7 15-15',
          fill: Colors.transparent,
          stroke: Colors.white,
          strokeWidth: 3,
          strokeLinecap: 'round',
          strokeLinejoin: 'round',
        ),
        line(
          x1: 352,
          y1: 122,
          x2: 394,
          y2: 122,
          stroke: Colors.amber,
          strokeWidth: 2.5,
          strokeLinecap: 'round',
        ),
        polygon(points: '394,122 385,116 385,128', fill: Colors.amber),
        rect(
          x: 398,
          y: 72,
          width: 128,
          height: 100,
          rx: 10,
          fill: const Color.rgba(20, 184, 166, 0.22),
          stroke: Colors.emerald,
          strokeWidth: 1.5,
        ),
        rect(x: 418, y: 94, width: 88, height: 10, rx: 5, fill: Colors.emerald),
        rect(
          x: 418,
          y: 114,
          width: 68,
          height: 8,
          rx: 4,
          fill: const Color.rgba(255, 255, 255, 0.65),
        ),
        rect(
          x: 418,
          y: 130,
          width: 78,
          height: 8,
          rx: 4,
          fill: const Color.rgba(255, 255, 255, 0.45),
        ),
        rect(
          x: 418,
          y: 146,
          width: 54,
          height: 8,
          rx: 4,
          fill: const Color.rgba(255, 255, 255, 0.35),
        ),
      ],
    ),
  ],
);

Node _sparkIconSvg({Color color = Colors.indigo}) => svg(
  width: 18,
  height: 18,
  viewBox: '0 0 24 24',
  fill: Colors.transparent,
  stroke: color,
  strokeWidth: 2,
  ariaHidden: true,
  children: [
    polygon(
      points: '13 2 3 14 12 14 11 22 21 10 12 10 13 2',
      fill: color.withOpacity(0.18),
      stroke: color,
      strokeWidth: 2,
    ),
  ],
);

// =============================================================================
// 3. Markdown Content Collection (YAML Frontmatter, Excerpts, GFM, Drafts)
// =============================================================================

const _rawBlogPosts = <String>[
  r'''
---
title: "Announcing Hasty 1.0: Pure-Dart Static Sites"
slug: release-1-0
description: Multi-platform rendering, GFM tables, dark-mode StyleSheets, typed SVG, and live-reload CLI.
date: 2026-12-06
author: Bland Logic Engineering
tags: [release, dart, ssg, web]
---

Hasty 1.0 brings a complete, zero-template static site pipeline to Dart — compiling pages on the Dart VM, Web, and Wasm with **zero HTML or Markdown parser dependencies**.

<!-- more -->

## Why Build Static Sites in Pure Dart?

Traditional static site generators split your mental model across liquid/jinja templates, YAML configuration mazes, and fragile string interpolation. With Hasty, every layout, stylesheet rule, SVG icon, and Markdown document is an ordinary typed Dart value.

> [!TIP]
> Run `hasty dev example/hasty_example.dart` while editing this file to see debounced rebuilds and Server-Sent Events (`/__hasty_reload`) browser refresh in action.

## What's New in 1.0

- [x] Conditional `dart:io` exports so `renderHtml` and `renderDocument` compile to JS/Wasm
- [x] YAML frontmatter (`parseMarkdownDocument`) + `loadMarkdownDirectory` content collections
- [x] Depth-aware `SiteContext` (`urlFor`, `asset`, `isActive`) for nested routes
- [x] Built-in `sitemap.xml`, `rss.xml` (`RssFeed`), `robots.txt`, and `404.html` support
- [x] Typed inline `<svg>` builders (`svg`, `svgPath`, `circle`, `rect`, `linearGradient`)

## Performance & Footprint

| Metric | Hasty 1.0 | Typical Node SSG |
| :--- | :---: | ---: |
| Runtime dependencies | **1 (`mason_logger`)** | 400+ npm packages |
| Template syntax to learn | `None` (Pure Dart) | MDX / Liquid / Nunjucks |
| HTML & URL XSS escaping | Automatic | Manual / Plugin-based |

Read more in the [GFM Markdown Guide](../markdown-guide.html "Full Markdown & TOC Guide") or visit <https://dart.dev>.
''',
  '''
---
title: "Zero-JS Interactive UI with CSS Radio Tabs & Native Dialogs"
slug: zero-js-architecture
description: How Hasty delivers tabs, accordions, dark mode, and responsive grids without shipping client framework bundles.
date: 2026-11-22
author: Ada Lovelace
tags: [css, accessibility, components]
---

Modern browsers ship remarkably capable layout and interaction primitives natively. Hasty wraps those primitives in ergonomic, SwiftUI-inspired Dart functions so content sites load instantaneously.

<!-- more -->

## Native Browser Primitives First

1. **Responsive Auto-Fit Grids**
   - Pass `minChildWidth: 240` to `grid()` and CSS Grid wraps columns automatically without media-query boilerplate.
   - Combine with `expanded(flex: 3)` and `sticky(top: 88)` for documentation sidebars.
2. **Zero-JS Disclosure & Tabs**
   - `accordion()` emits semantic `<details>` and `<summary>` tags.
   - `tabs()` + `tabsStyleSheet()` pairs hidden radio inputs with `:checked` sibling selectors.

> [!IMPORTANT]
> Keeping interactive documentation zero-JS means pages remain 100% functional in strict Content-Security-Policy environments and terminal/reader browsers.

## System + Manual Dark Mode

Define `variables` and `darkVariables` once on `StyleSheet`:

```dart
final theme = StyleSheet(
  variables: {'canvas': '#f8fafc', 'ink': '#0f172a'},
  darkVariables: {'canvas': '#0b1120', 'ink': '#f8fafc'},
);
```

Hasty emits both `@media (prefers-color-scheme: dark)` and `[data-theme="dark"]` selectors automatically.
''',
  '''
---
title: "Upcoming v1.1 Ideas (Internal Draft)"
slug: upcoming-roadmap-draft
description: Unreleased draft article demonstrating automatic draft filtering unless --include-drafts is passed.
date: 2026-12-15
author: Hasty Core Team
draft: true
tags: [roadmap, draft]
---

> [!NOTE]
> You are viewing a `draft: true` document because `--include-drafts` was enabled on the CLI!

- [ ] Search index JSON emitter
- [ ] Syntax highlighting token themes
''',
];

List<MarkdownDocument> _loadShowcasePosts({
  required bool includeDrafts,
  required List<String> filterTags,
}) {
  final docs = _rawBlogPosts
      .map(parseMarkdownDocument)
      .where((doc) => includeDrafts || !doc.draft)
      .where(
        (doc) =>
            filterTags.isEmpty ||
            filterTags.any((t) => doc.tags.contains(t.toLowerCase())),
      )
      .toList();

  docs.sort(
    (a, b) => (b.date ?? DateTime(2000)).compareTo(a.date ?? DateTime(2000)),
  );
  return docs;
}

// =============================================================================
// 4. Shared Depth-Aware Site Layout (`SiteContext` + `skipLink` + `siteFooter`)
// =============================================================================

Node buildSiteShell(
  Node pageContent,
  SiteContext ctx, {
  required int postCount,
}) {
  final isBlogSection =
      ctx.isActive('blog') || ctx.page.path.startsWith('blog/');

  Node navItem(String labelText, String route, {bool? forceActive}) {
    final active = forceActive ?? ctx.isActive(route);
    return navLink(
      label: labelText,
      href: ctx.urlFor(route),
      active: active,
      style: Style(
        color: active ? Color.cssVar('brand') : Color.cssVar('ink-body'),
        fontWeight: active ? FontWeight.bold : FontWeight.medium,
        textDecoration: TextDecoration.none,
        fontSize: 14,
      ),
    );
  }

  return div(
    children: [
      skipLink(targetId: 'main-content'),
      comment(
        'Depth-aware shared header powered by emitSite(layoutWithContext: ...)',
      ),
      sticky(
        top: 0,
        zIndex: 30,
        child: header(
          style: Style(
            backgroundColor: Color.cssVar('surface'),
            borderBottom: '1px solid ${Color.cssVar('border')}',
            boxShadow: Shadows.sm,
          ),
          children: [
            container(
              maxWidth: 1040,
              padding: 24,
              child: padding(
                vertical: 12,
                child: hStack(
                  classes: 'nav-links-wrap',
                  style: const Style(gap: 12),
                  children: [
                    a(
                      href: ctx.urlFor('/'),
                      style: const Style(textDecoration: TextDecoration.none),
                      children: [
                        hStack(
                          style: const Style(gap: 10),
                          children: [
                            _brandLogoSvg(),
                            strong(
                              'Hasty',
                              style: Style(
                                fontSize: 20,
                                color: Color.cssVar('ink'),
                              ),
                            ),
                            badge(
                              'v1.0.0',
                              color: Colors.indigo,
                              variant: BadgeVariant.subtle,
                            ),
                          ],
                        ),
                      ],
                    ),
                    spacer(),
                    navBar(
                      ariaLabel: 'Main navigation',
                      links: [
                        navItem('Showcase', '/'),
                        navItem('Layouts', '/#layouts', forceActive: false),
                        navItem(
                          'Tabs & SVG',
                          '/#interactive',
                          forceActive: false,
                        ),
                        navItem('Markdown & GFM', 'markdown-guide'),
                        navLink(
                          label: [
                            txt('Blog '),
                            badge(
                              '$postCount',
                              color: Colors.teal,
                              variant: BadgeVariant.subtle,
                            ),
                          ],
                          href: ctx.urlFor('blog'),
                          active: isBlogSection,
                          style: Style(
                            color: isBlogSection
                                ? Color.cssVar('brand')
                                : Color.cssVar('ink-body'),
                            fontWeight: isBlogSection
                                ? FontWeight.bold
                                : FontWeight.medium,
                            textDecoration: TextDecoration.none,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    button(
                      [
                        span('🌗', aria: const {'hidden': 'true'}),
                        visuallyHidden('Toggle color theme'),
                        txt(' Theme'),
                      ],
                      id: 'theme-toggle',
                      variant: ButtonVariant.outline,
                      title: 'Switch between light and dark theme',
                      style: Style(
                        paddingTop: 6,
                        paddingBottom: 6,
                        paddingLeft: 10,
                        paddingRight: 10,
                        fontSize: 13,
                        color: Color.cssVar('ink'),
                        border: '1px solid ${Color.cssVar('border')}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      main_(
        id: 'main-content',
        children: [
          container(
            maxWidth: 1040,
            padding: 24,
            child: padding(vertical: 32, child: pageContent),
          ),
        ],
      ),
      siteFooter(
        maxWidth: 1040,
        style: Style(
          backgroundColor: Color.cssVar('surface'),
          borderTop: '1px solid ${Color.cssVar('border')}',
          marginTop: 48,
        ),
        brand: hStack(
          style: const Style(gap: 8),
          children: [
            _brandLogoSvg(size: 26),
            strong(
              'Hasty Static Site Generator',
              style: Style(fontSize: 16, color: Color.cssVar('ink')),
            ),
          ],
        ),
        description: [
          txt('SwiftUI-inspired HTML, CSS, SVG & GFM Markdown in pure Dart. '),
          txt('Compiled on VM, Web & Wasm.'),
        ],
        columns: [
          FooterColumn(
            heading: 'Explore',
            links: [
              a(href: ctx.urlFor('/'), content: 'Component Showcase'),
              a(href: ctx.urlFor('/#layouts'), content: 'CSS Grid & Flexbox'),
              a(href: ctx.urlFor('/#interactive'), content: 'Zero-JS CSS Tabs'),
            ],
          ),
          FooterColumn(
            heading: 'Content Engine',
            links: [
              a(href: ctx.urlFor('markdown-guide'), content: 'GFM & TOC Guide'),
              a(href: ctx.urlFor('blog'), content: 'Markdown Blog Archive'),
              a(
                href: ctx.urlFor('blog/release-1-0'),
                content: 'Hasty 1.0 Release Post',
              ),
            ],
          ),
          FooterColumn(
            heading: 'Generated Artifacts',
            links: [
              a(href: ctx.asset('sitemap.xml'), content: 'Sitemap XML'),
              a(href: ctx.asset('rss.xml'), content: 'RSS 2.0 Feed'),
              a(href: ctx.asset('robots.txt'), content: 'robots.txt'),
              a(href: ctx.urlFor('404'), content: 'Custom 404 Page'),
            ],
          ),
        ],
        copyright: [
          txt('© 2026 Bland Logic LLC · Built in pure Dart with '),
          strong('Hasty v1.0.0'),
          txt(' · Updated '),
          time('December 2026', datetime: '2026-12-06'),
        ],
      ),
      // Progressive-enhancement script for native <dialog> & manual theme toggle
      script(
        content: '''
(() => {
  const root = document.documentElement;
  const saved = localStorage.getItem('hasty-theme');
  if (saved === 'dark' || saved === 'light') root.dataset.theme = saved;

  const toggle = document.getElementById('theme-toggle');
  if (toggle) {
    toggle.addEventListener('click', () => {
      const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
      const current = root.dataset.theme || (prefersDark ? 'dark' : 'light');
      const next = current === 'dark' ? 'light' : 'dark';
      root.dataset.theme = next;
      localStorage.setItem('hasty-theme', next);
    });
  }

  document.querySelectorAll('[data-dialog-open]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const dlg = document.getElementById(btn.dataset.dialogOpen);
      if (dlg && dlg.showModal) dlg.showModal();
    });
  });
  document.querySelectorAll('[data-dialog-close]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const dlg = btn.closest('dialog');
      if (dlg && dlg.close) dlg.close();
    });
  });
})();
''',
      ),
    ],
  );
}

// =============================================================================
// 5. Page 1: Flagship Feature, SVG, Tabs & Component Showcase (`index`)
// =============================================================================

Node buildHomePage({required bool prettyUrls}) {
  final mdHref = prettyUrls ? './markdown-guide/' : './markdown-guide.html';
  final blogHref = prettyUrls ? './blog/' : './blog.html';

  return vStack(
    style: Style(gap: rem(2.5)),
    children: [
      breadcrumb(
        items: const [
          BreadcrumbItem('Hasty', href: './index.html'),
          BreadcrumbItem('v1.0.0 Flagship Showcase'),
        ],
      ),

      // Hero section with animated pulse eyebrow, rich subtitle, and CTAs
      card(
        padding: rem(2.25),
        style: Style(
          background:
              'linear-gradient(135deg, ${Colors.indigo.withOpacity(0.12)}, ${Colors.teal.withOpacity(0.12)})',
          border: '1px solid ${Colors.indigo.withOpacity(0.30)}',
          borderRadius: 16,
        ),
        children: [
          heroSection(
            eyebrow: [
              span('✦ ', classes: 'pulse-badge'),
              txt('Hasty 1.0 · VM, Web & Wasm Ready'),
            ],
            title: 'Ship complete static sites in pure, type-safe Dart.',
            subtitle: [
              txt('Compose Flexbox & CSS Grid layouts, '),
              code('CssSize'),
              txt(' units, dark-mode '),
              code('StyleSheet'),
              txt('s, GFM Markdown collections, typed inline '),
              code('<svg>'),
              txt(', and RSS/Sitemap feeds — with zero templates.'),
            ],
            style: const Style(paddingTop: 8, paddingBottom: 8),
            actions: [
              a(
                href: mdHref,
                style: const Style(textDecoration: TextDecoration.none),
                content: button([
                  span('📖 '),
                  txt('GFM & TOC Guide'),
                ], variant: ButtonVariant.primary),
              ),
              a(
                href: blogHref,
                style: const Style(textDecoration: TextDecoration.none),
                content: button([
                  span('📰 '),
                  txt('Explore Markdown Blog'),
                ], variant: ButtonVariant.secondary),
              ),
              button(
                [span('✨ '), txt('Inspect Modal Dialog')],
                variant: ButtonVariant.outline,
                data: const {'dialog-open': 'release-modal'},
              ),
            ],
          ),
        ],
      ),

      // Native HTML <dialog> modal
      dialog(
        id: 'release-modal',
        aria: const {'labelledby': 'modal-heading'},
        style: Style(
          backgroundColor: Color.cssVar('surface'),
          color: Color.cssVar('ink-body'),
          border: '1px solid ${Color.cssVar('border')}',
          borderRadius: 12,
          padding: 24,
          maxWidth: 480,
          boxShadow: Shadows.xl,
        ),
        children: [
          vStack(
            style: const Style(gap: 14),
            children: [
              hStack(
                children: [
                  h3(
                    'What Ships in Hasty 1.0',
                    id: 'modal-heading',
                    style: const Style(margin: 0),
                  ),
                  spacer(),
                  button(
                    '✕',
                    variant: ButtonVariant.ghost,
                    aria: const {'label': 'Close dialog'},
                    data: const {'dialog-close': 'true'},
                  ),
                ],
              ),
              p([
                txt('Built with native '),
                code('dialog(...)'),
                txt(', '),
                code('backdropFilter'),
                txt(' on '),
                code('dialog::backdrop'),
                txt(', and theme-aware '),
                code('Color.cssVar(...)'),
                txt(' tokens that adapt to Light and Dark mode automatically.'),
              ]),
              hStack(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  button(
                    'Close Preview',
                    variant: ButtonVariant.primary,
                    data: const {'dialog-close': 'true'},
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // Metric Stat Cards
      section(
        id: 'metrics',
        children: [
          grid(
            minChildWidth: 210,
            gap: 16,
            children: [
              statCard(
                icon: '⚡',
                value: '1 dep',
                label: 'Zero HTML/Markdown AST bloat',
                color: Colors.indigo,
                classes: 'hover-card',
              ),
              statCard(
                icon: '🌐',
                value: 'Web + VM',
                label: 'Conditional dart:io core split',
                color: Colors.teal,
                classes: 'hover-card',
              ),
              statCard(
                icon: '🎨',
                value: 'Dark Mode',
                label: 'Auto prefers-color-scheme + toggle',
                color: Colors.purple,
                classes: 'hover-card',
              ),
              statCard(
                icon: '🛡️',
                value: 'XSS-Safe',
                label: 'Escaped HTML & URL scheme guards',
                color: Colors.emerald,
                classes: 'hover-card',
              ),
            ],
          ),
        ],
      ),

      divider(),

      // Zero-JS CSS Tabs & Typed Inline SVG Showcase
      section(
        id: 'interactive',
        children: [
          hStack(
            children: [
              _sparkIconSvg(),
              spacer(size: 8),
              h2(
                'Zero-JS CSS Tabs & Typed Inline SVG',
                style: const Style(margin: 0),
              ),
            ],
          ),
          spacer(size: 8),
          p([
            txt('Switch code views below with '),
            strong('zero client-side JavaScript'),
            txt(' using '),
            code('tabs()'),
            txt(' + '),
            code('tabsStyleSheet()'),
            txt(', paired with a vector architecture diagram built via '),
            code('svg()'),
            txt(', '),
            code('linearGradient()'),
            txt(', and '),
            code('svgPath()'),
            txt('.'),
          ]),
          spacer(size: 16),
          card(
            style: _surfaceCardStyle,
            padding: 24,
            children: [
              tabs(
                groupName: 'arch-tabs',
                items: [
                  TabItem(
                    label: '1. Layout & CssSize Units',
                    content: grid(
                      minChildWidth: 320,
                      gap: 20,
                      alignItems: CrossAxisAlignment.center,
                      children: [
                        codeBlock(
                          '''final hero = container(
  maxWidth: ch(72),
  padding: rem(1.5),
  child: vStack(
    style: Style(gap: rem(1), minHeight: vh(40)),
    children: [
      h1('Fluid CSS Units in Dart'),
      p('Mix px(16), pct(100), rem(1.25), and CssSize.auto!'),
    ],
  ),
);''',
                          language: 'dart',
                          filename: 'layout_units.dart',
                        ),
                        vStack(
                          style: const Style(gap: 10),
                          children: [
                            badge(
                              'Phase 3 Ergonomics',
                              color: Colors.indigo,
                              variant: BadgeVariant.subtle,
                            ),
                            h4(
                              'First-Class Non-Pixel Dimensions',
                              style: const Style(margin: 0),
                            ),
                            p(
                              'Every dimension property on Style accepts numbers (16 → 16px), typed CssSize values (pct, rem, emSize, vh, vw, dvh, ch, cssCalc, CssSize.auto), or raw CSS strings.',
                              style: const Style(margin: 0, fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  TabItem(
                    label: '2. Dark-Mode StyleSheet',
                    content: codeBlock(
                      '''final sheet = StyleSheet(
  includeReset: true,
  variables: {'canvas': '#f8fafc', 'ink': '#0f172a'},
  darkVariables: {'canvas': '#0b1120', 'ink': '#f8fafc'},
  keyframes: [
    const Keyframes('pulse-glow', {
      '0%, 100%': Style(opacity: 1),
      '50%': Style(opacity: 0.75),
    }),
  ],
); // Emits :root, @media (prefers-color-scheme: dark), and [data-theme="dark"]!''',
                      language: 'dart',
                      filename: 'theme_stylesheet.dart',
                    ),
                  ),
                  TabItem(
                    label: '3. Typed SVG Pipeline',
                    content: figure(
                      children: [
                        zStack(
                          children: [
                            aspectRatio(
                              ratio: '560 / 245',
                              style: const Style(borderRadius: 12),
                              child: _architectureDiagramSvg(),
                            ),
                            div(
                              style: const Style(
                                position: Position.absolute,
                                top: 12,
                                right: 12,
                              ),
                              children: [
                                badge(
                                  '100% Typed Dart <svg>',
                                  color: Colors.emerald,
                                ),
                              ],
                            ),
                          ],
                        ),
                        spacer(size: 8),
                        figcaption(
                          [
                            txt('Built with '),
                            code('svg()'),
                            txt(', '),
                            code('defs()'),
                            txt(', '),
                            code('linearGradient()'),
                            txt(', '),
                            code('rect()'),
                            txt(', '),
                            code('circle()'),
                            txt(', '),
                            code('polyline()'),
                            txt(', and '),
                            code('polygon()'),
                            txt(' — zero '),
                            code('raw()'),
                            txt(' strings.'),
                          ],
                          style: Style(
                            fontSize: 12,
                            color: Color.cssVar('ink-muted'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      divider(),

      // Layout Primitives & Semantic Prose Specs
      section(
        id: 'layouts',
        children: [
          h2('Layout Primitives & Semantic HTML5'),
          spacer(size: 14),
          grid(
            minChildWidth: 220,
            gap: 16,
            children: [
              _pillarCard(
                badgeText: 'SiteContext',
                badgeColor: Colors.indigo,
                title: 'Depth-Aware Routing',
                body:
                    'ctx.urlFor() and ctx.asset() resolve relative links automatically at any folder depth.',
                featured: true,
              ),
              _pillarCard(
                badgeText: 'MarkdownDocument',
                badgeColor: Colors.teal,
                title: 'YAML Frontmatter',
                body:
                    'Parse titles, dates, tags, drafts, excerpts, readingTime, and TOC headings.',
              ),
              _pillarCard(
                badgeText: 'RssFeed + Sitemap',
                badgeColor: Colors.purple,
                title: 'Syndication Built In',
                body:
                    'Generate sitemap.xml, rss.xml, robots.txt, canonical URLs, and 404.html in one call.',
              ),
              _pillarCard(
                badgeText: 'hasty dev',
                badgeColor: Colors.amber,
                title: 'Watch & Live Reload',
                body:
                    'File watcher rebuilds on save and refreshes open browser tabs via SSE.',
              ),
            ],
          ),
          spacer(size: 20),
          hStack(
            classes: 'split-row',
            crossAxisAlignment: CrossAxisAlignment.stretch,
            style: const Style(gap: 20),
            children: [
              expanded(
                flex: 3,
                classes: 'split-col',
                child: card(
                  style: _surfaceCardStyle,
                  children: [
                    h3(
                      'CLI Workflow Preview',
                      style: const Style(marginTop: 0),
                    ),
                    tabs(
                      groupName: 'cli-tabs',
                      items: [
                        TabItem(
                          label: 'Scaffold & Dev',
                          content: codeBlock(
                            '''# Initialize a blog or docs starter project
hasty init my_docs --template docs

# Watch files, rebuild on save & live-reload browser
hasty dev site.dart --port 8080''',
                            language: 'sh',
                            filename: 'terminal',
                          ),
                        ),
                        TabItem(
                          label: 'Production Build',
                          content: codeBlock(
                            '''# Minify HTML/CSS, clean output, and emit pretty URLs
hasty example/hasty_example.dart --output build --clean --minify --pretty-urls''',
                            language: 'sh',
                            filename: 'deploy.sh',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              expanded(
                flex: 2,
                classes: 'split-col',
                child: aside(
                  children: [
                    card(
                      style: _surfaceCardStyle.copyWith(
                        borderLeft: '4px solid ${Colors.teal}',
                      ),
                      children: [
                        h3(
                          'Semantic Prose & Gauges',
                          style: const Style(marginTop: 0),
                        ),
                        p([
                          txt('Rich inline nodes support '),
                          mark('highlights'),
                          txt(', '),
                          del('string templates'),
                          txt(' '),
                          ins('typed functions'),
                          txt(', '),
                          abbr('GFM', title: 'GitHub-Flavored Markdown'),
                          txt(', CO'),
                          sub('2'),
                          txt(', and 2'),
                          sup('10'),
                          txt('.'),
                        ]),
                        p([
                          txt('Dev reload shortcut: '),
                          kbd('Ctrl'),
                          txt(' + '),
                          kbd('S'),
                        ]),
                        divider(spacing: 12),
                        dl(
                          style: const Style(fontSize: 13),
                          children: [
                            _specPair('SDK Constraint', 'Dart ^3.8.0'),
                            _specPair(
                              'Platforms',
                              'Linux, macOS, Windows, Web, Wasm',
                            ),
                            _specPair(
                              'Pub Score Readiness',
                              meter(
                                value: 160,
                                min: 0,
                                max: 160,
                                low: 100,
                                high: 140,
                                optimum: 160,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      divider(),

      // UI Component Library Showcase
      section(
        id: 'components',
        children: [
          h2('Accessible UI Component Library'),
          spacer(size: 16),
          vStack(
            style: const Style(gap: 24),
            children: [
              // Buttons, Badges, Avatars & Progress Bars
              grid(
                minChildWidth: 320,
                gap: 20,
                children: [
                  card(
                    style: _surfaceCardStyle,
                    children: [
                      h3(
                        'Buttons, Badges & Avatars',
                        style: const Style(marginTop: 0),
                      ),
                      wrap(
                        gap: 8,
                        children: [
                          button('Primary', variant: ButtonVariant.primary),
                          button('Secondary', variant: ButtonVariant.secondary),
                          button('Outline', variant: ButtonVariant.outline),
                          button('Danger', variant: ButtonVariant.danger),
                          button('Ghost', variant: ButtonVariant.ghost),
                          button(
                            'Disabled',
                            variant: ButtonVariant.secondary,
                            disabled: true,
                          ),
                        ],
                      ),
                      divider(spacing: 14),
                      wrap(
                        gap: 10,
                        children: [
                          avatar(
                            initials: 'BL',
                            size: 38,
                            backgroundColor: Colors.indigo,
                          ),
                          avatar(
                            initials: 'AL',
                            size: 38,
                            backgroundColor: Colors.teal,
                          ),
                          badge('Solid', color: Colors.emerald),
                          badge(
                            'Subtle',
                            color: Colors.indigo,
                            variant: BadgeVariant.subtle,
                          ),
                          badge(
                            'Outline',
                            color: Colors.rose,
                            variant: BadgeVariant.outline,
                          ),
                        ],
                      ),
                    ],
                  ),
                  card(
                    style: _surfaceCardStyle,
                    children: [
                      h3(
                        'Progress Bars & Pagination',
                        style: const Style(marginTop: 0),
                      ),
                      vStack(
                        style: const Style(gap: 12),
                        children: [
                          progressBar(
                            value: 100,
                            label: 'Public API Dartdoc Coverage',
                            showPercentage: true,
                            color: Colors.emerald,
                          ),
                          progressBar(
                            value: 96,
                            label: 'Lighthouse Accessibility & SEO',
                            showPercentage: true,
                            color: Colors.indigo,
                          ),
                          divider(spacing: 6),
                          small(
                            'Accessible pagination() component:',
                            style: Style(color: Color.cssVar('ink-muted')),
                          ),
                          pagination(
                            currentPage: 2,
                            totalPages: 4,
                            hrefBuilder: (p) => '$blogHref#page-$p',
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),

              // Contextual Alerts with Rich Inline Nodes
              card(
                style: _surfaceCardStyle,
                children: [
                  h3(
                    'Contextual Alerts (Rich Node Content)',
                    style: const Style(marginTop: 0),
                  ),
                  spacer(size: 10),
                  grid(
                    minChildWidth: 320,
                    gap: 12,
                    children: [
                      alert(
                        [
                          txt('Generated '),
                          code('sitemap.xml'),
                          txt(', '),
                          code('rss.xml'),
                          txt(', '),
                          code('robots.txt'),
                          txt(', and '),
                          code('404.html'),
                          txt(' alongside 5 HTML pages.'),
                        ],
                        title: 'Site Pipeline Active',
                        variant: AlertVariant.info,
                      ),
                      alert(
                        'Strict analyzer (strict-casts, strict-inference, public_member_api_docs) passed with 0 issues.',
                        title: 'Release Ready',
                        variant: AlertVariant.success,
                      ),
                      alert(
                        [
                          txt('Try clicking '),
                          strong('🌗 Theme'),
                          txt(' in the sticky top bar to test '),
                          code('darkVariables'),
                          txt(' live.'),
                        ],
                        title: 'Interactive Dark Mode',
                        variant: AlertVariant.warning,
                      ),
                      alert(
                        [
                          txt('Untrusted '),
                          code('javascript:'),
                          txt(' and '),
                          code('data:text/html'),
                          txt(' links in Markdown are neutralized by default.'),
                        ],
                        title: 'URL Sanitization',
                        variant: AlertVariant.error,
                      ),
                    ],
                  ),
                ],
              ),

              // Zero-JS Accordions & Interactive Feedback Form
              grid(
                minChildWidth: 340,
                gap: 20,
                alignItems: CrossAxisAlignment.start,
                children: [
                  div(
                    children: [
                      h3(
                        'Zero-JS Accordions',
                        style: const Style(marginTop: 0),
                      ),
                      accordion(
                        items: [
                          accordionItem(
                            title: 'Does Hasty compile to Dart Web and Wasm?',
                            open: true,
                            children: [
                              p([
                                txt('Yes! '),
                                code('renderHtml'),
                                txt(', '),
                                code('renderDocument'),
                                txt(', '),
                                code('renderSitemap'),
                                txt(', and '),
                                code('renderRssFeed'),
                                txt(' have zero '),
                                code('dart:io'),
                                txt(
                                  ' imports, so you can render HTML in browsers, edge workers, or CLI scripts.',
                                ),
                              ]),
                            ],
                          ),
                          accordionItem(
                            title: 'How do nested pages link to shared assets?',
                            children: [
                              p([
                                txt('Use '),
                                code('layoutWithContext: (body, ctx) => ...'),
                                txt('. Calling '),
                                code("ctx.urlFor('blog')"),
                                txt(' or '),
                                code("ctx.asset('logo.svg')"),
                                txt(' automatically prepends '),
                                code('./'),
                                txt(' or '),
                                code('../../'),
                                txt(' based on route depth.'),
                              ]),
                            ],
                          ),
                          accordionItem(
                            title: 'Can Markdown files drive multi-page blogs?',
                            children: [
                              p([
                                txt('Yes — '),
                                code('loadMarkdownDirectory()'),
                                txt(' parses YAML frontmatter, filters '),
                                code('draft: true'),
                                txt(', sorts by date, and pairs with '),
                                code('SitePage.fromMarkdown()'),
                                txt('.'),
                              ]),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  card(
                    id: 'contact',
                    style: _surfaceCardStyle,
                    children: [
                      h3(
                        'Typed Form Controls',
                        style: const Style(marginTop: 0),
                      ),
                      form(
                        action: '/subscribe',
                        method: 'post',
                        data: const {'controller': 'newsletter'},
                        children: [
                          vStack(
                            style: const Style(gap: 12),
                            children: [
                              vStack(
                                style: const Style(gap: 4),
                                children: [
                                  label(htmlFor: 'email', content: 'Email'),
                                  input(
                                    id: 'email',
                                    name: 'email',
                                    type: 'email',
                                    placeholder: 'ada@analytical-engine.org',
                                    required: true,
                                    style: _inputStyle,
                                  ),
                                ],
                              ),
                              vStack(
                                style: const Style(gap: 4),
                                children: [
                                  label(
                                    htmlFor: 'template',
                                    content: 'Starter Template',
                                  ),
                                  select(
                                    id: 'template',
                                    name: 'template',
                                    style: _inputStyle,
                                    children: [
                                      option(
                                        value: 'docs',
                                        content: 'hasty init --template docs',
                                        selected: true,
                                      ),
                                      option(
                                        value: 'blog',
                                        content: 'hasty init --template blog',
                                      ),
                                      option(
                                        value: 'minimal',
                                        content:
                                            'hasty init --template minimal',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              button(
                                'Test Form Control',
                                type: 'submit',
                                variant: ButtonVariant.primary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

Node _pillarCard({
  required String badgeText,
  required Color badgeColor,
  required String title,
  required String body,
  bool featured = false,
}) => card(
  classes: 'hover-card',
  style: featured ? _accentCardStyle : _surfaceCardStyle,
  children: [
    vStack(
      crossAxisAlignment: CrossAxisAlignment.start,
      style: const Style(gap: 8),
      children: [
        badge(badgeText, color: badgeColor, variant: BadgeVariant.subtle),
        h4(title, style: const Style(margin: 0)),
        p(body, style: const Style(margin: 0, fontSize: 14)),
      ],
    ),
  ],
);

Node _specPair(String term, Object definition) => fragment([
  dt(
    term,
    style: Style(
      fontWeight: FontWeight.semibold,
      color: Color.cssVar('ink'),
      marginTop: 6,
    ),
  ),
  dd(definition, style: Style(marginLeft: 0, color: Color.cssVar('ink-muted'))),
]);

// =============================================================================
// 6. Page 2: GFM Markdown, Frontmatter & Sticky TOC Guide (`markdown-guide`)
// =============================================================================

const _guideRawDocument = r'''
---
title: Authoring GFM Content & Frontmatter
description: Complete guide to GFM pipe tables, nested task lists, admonitions, YAML frontmatter, and automatic Tables of Contents.
date: 2026-12-06
author: Hasty Core Team
tags: [markdown, gfm, frontmatter, security]
---

# Authoring Content with GFM Markdown

Hasty's zero-dependency `markdown()` and `parseMarkdownDocument()` functions turn plain Markdown files into safe, composable `Node` trees — complete with YAML frontmatter metadata, deduplicated heading slugs, and clickable `#` anchor links.

> [!NOTE]
> Every heading on this page has `headingAnchors: true` enabled, and the sticky sidebar on the right is generated automatically via `tableOfContents(guideDoc.headings)`.

## GFM Pipe Tables & Alignment

Use `:---`, `:---:`, and `---:` delimiter markers to control column alignment, and escape literal pipes inside inline code with `\|`:

| Construct | Syntax Example | Output Tag |
| :--- | :---: | ---: |
| Pipe cell escape | `` `a \| b` `` | `<code>` |
| Task list item | `- [x] Shipped` | `<input type="checkbox">` |
| Autolink | `<https://pub.dev>` | `<a href="...">` |
| Callout banner | `> [!WARNING]` | `<div role="alert">` |

## Nested Lists & Task Checklists

Track release milestones or nested documentation hierarchies naturally:

- [x] **Phase 1**: Security & multi-platform `dart:io` split
  - Sanitize `javascript:` and `data:text/html` links in untrusted prose
  - Preserve `snake_case_identifiers` like `parse_markdown_nodes`
- [x] **Phase 2**: Content collections & feeds
  1. Parse YAML frontmatter (`title`, `date`, `tags`, `draft`)
  2. Extract `<!-- more -->` summary excerpts & reading time
  3. Emit `sitemap.xml`, `rss.xml`, and `robots.txt`
- [ ] **Your Next Site**: Run `hasty init my_site --template blog`!

---

## Code Blocks & XSS Protection

Fenced code blocks attach `language-*` classes and escape `<script>` or `&` automatically:

```dart
final doc = await loadMarkdownFile('content/guide.md');
final page = SitePage.fromMarkdown(
  doc,
  headingAnchors: true,
  wrapper: (article, meta) => hStack(
    children: [
      expanded(flex: 3, child: article),
      expanded(flex: 1, child: tableOfContents(meta.headings)),
    ],
  ),
);
```

> [!WARNING]
> Links with dangerous schemes such as `[click](javascript:alert(1))` are stripped to plain text automatically when `allowUnsafeUrls` is `false` (the default).

## Autolinks & Link Titles

Hover over [Dart Package Repository](https://pub.dev "Browse Dart & Flutter packages on pub.dev") to inspect the parsed `title` attribute, or reference <https://github.com/BendyLand/Hasty> directly.
''';

final _parsedGuideDoc = parseMarkdownDocument(
  _guideRawDocument,
  fallbackSlug: 'markdown-guide',
);

Node buildMarkdownGuidePage({required bool prettyUrls}) {
  final homeHref = prettyUrls ? '/' : './index.html';

  return vStack(
    style: const Style(gap: 24),
    children: [
      breadcrumb(
        items: [
          BreadcrumbItem('Hasty', href: homeHref),
          const BreadcrumbItem('GFM Markdown & Frontmatter Guide'),
        ],
      ),
      hStack(
        classes: 'split-row',
        crossAxisAlignment: CrossAxisAlignment.start,
        style: const Style(gap: 24),
        children: [
          expanded(
            flex: 3,
            classes: 'split-col',
            child: card(
              padding: 32,
              style: _surfaceCardStyle,
              children: [
                wrap(
                  gap: 8,
                  children: [
                    for (final tag in _parsedGuideDoc.tags)
                      badge(
                        '#$tag',
                        color: Colors.teal,
                        variant: BadgeVariant.subtle,
                      ),
                    small(
                      '· ${_parsedGuideDoc.wordCount} words · '
                      '${_parsedGuideDoc.readingTime.inMinutes} min read',
                      style: Style(color: Color.cssVar('ink-muted')),
                    ),
                  ],
                ),
                spacer(size: 12),
                _parsedGuideDoc.toNode(
                  classes: 'markdown-prose',
                  headingAnchors: true,
                ),
              ],
            ),
          ),
          expanded(
            flex: 1,
            classes: 'split-col',
            child: sticky(
              top: 88,
              child: aside(
                children: [
                  card(
                    style: _surfaceCardStyle,
                    children: [
                      tableOfContents(_parsedGuideDoc.headings),
                      divider(spacing: 14),
                      dl(
                        style: const Style(fontSize: 12),
                        children: [
                          _specPair(
                            'Author',
                            _parsedGuideDoc.author ?? 'Hasty',
                          ),
                          _specPair('Updated', '2026-12-06'),
                        ],
                      ),
                      divider(spacing: 14),
                      a(href: homeHref, content: '← Back to Showcase'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

// =============================================================================
// 7. Page 3 & Nested Routes: Blog Archive (`blog`) + Posts (`blog/<slug>`)
// =============================================================================

Node buildBlogIndexPage(
  List<MarkdownDocument> posts, {
  required bool prettyUrls,
  required bool includeDrafts,
}) {
  final homeHref = prettyUrls ? '../' : './index.html';

  String postHref(String slug) {
    if (prettyUrls) return './$slug/';
    return './blog/$slug.html';
  }

  return vStack(
    style: const Style(gap: 24),
    children: [
      breadcrumb(
        items: [
          BreadcrumbItem('Hasty', href: homeHref),
          const BreadcrumbItem('Engineering Blog'),
        ],
      ),
      hStack(
        children: [
          vStack(
            style: const Style(gap: 4),
            children: [
              h1('Engineering Blog', style: const Style(margin: 0)),
              p(
                'Powered by parseMarkdownDocument(), YAML frontmatter, excerpts, and RSS 2.0.',
                style: Style(margin: 0, color: Color.cssVar('ink-muted')),
              ),
            ],
          ),
          spacer(),
          a(
            href: prettyUrls ? '../rss.xml' : './rss.xml',
            style: const Style(textDecoration: TextDecoration.none),
            content: badge('RSS 2.0 Feed', color: Colors.orange),
          ),
        ],
      ),
      if (!includeDrafts)
        alert([
          txt('1 unpublished post with '),
          code('draft: true'),
          txt(' in frontmatter was excluded automatically. Pass '),
          code('--include-drafts'),
          txt(' to preview drafts.'),
        ], variant: AlertVariant.info),
      vStack(
        style: const Style(gap: 16),
        children: [
          for (final post in posts)
            card(
              classes: 'hover-card',
              padding: 24,
              style: post.draft ? _accentCardStyle : _surfaceCardStyle,
              children: [
                vStack(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  style: const Style(gap: 10),
                  children: [
                    wrap(
                      gap: 8,
                      children: [
                        if (post.draft) badge('DRAFT', color: Colors.amber),
                        for (final t in post.tags)
                          badge(
                            t,
                            color: Colors.indigo,
                            variant: BadgeVariant.subtle,
                          ),
                        if (post.date != null)
                          time(
                            post.date!.toIso8601String().split('T').first,
                            datetime: post.date!
                                .toIso8601String()
                                .split('T')
                                .first,
                            style: Style(
                              fontSize: 13,
                              color: Color.cssVar('ink-muted'),
                            ),
                          ),
                        small(
                          '· ${post.readingTime.inMinutes} min read',
                          style: Style(color: Color.cssVar('ink-muted')),
                        ),
                      ],
                    ),
                    h2(
                      a(
                        href: postHref(post.slug!),
                        content: post.title ?? post.slug!,
                        style: const Style(textDecoration: TextDecoration.none),
                      ),
                      style: const Style(margin: 0, fontSize: 22),
                    ),
                    if (post.excerpt != null)
                      p(post.excerpt!, style: const Style(margin: 0)),
                    a(
                      href: postHref(post.slug!),
                      content: 'Read full article →',
                      style: const Style(
                        fontSize: 14,
                        fontWeight: FontWeight.semibold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
      pagination(
        currentPage: 1,
        totalPages: 1,
        hrefBuilder: (_) => prettyUrls ? './' : './blog.html',
      ),
    ],
  );
}

SitePage buildBlogPostSitePage(
  MarkdownDocument doc, {
  required bool prettyUrls,
}) {
  final blogIndexHref = prettyUrls ? '../' : '../blog.html';
  final dateStr = doc.date?.toIso8601String().split('T').first;

  return SitePage.fromMarkdown(
    doc,
    path: 'blog/${doc.slug}',
    headingAnchors: true,
    wrapper: (articleNode, meta) => vStack(
      style: const Style(gap: 24),
      children: [
        breadcrumb(
          items: [
            BreadcrumbItem(
              'Hasty',
              href: prettyUrls ? '../../' : '../index.html',
            ),
            BreadcrumbItem('Blog', href: blogIndexHref),
            BreadcrumbItem(meta.title ?? 'Article'),
          ],
        ),
        hStack(
          classes: 'split-row',
          crossAxisAlignment: CrossAxisAlignment.start,
          style: const Style(gap: 24),
          children: [
            expanded(
              flex: 3,
              classes: 'split-col',
              child: card(
                padding: 32,
                style: _surfaceCardStyle,
                children: [
                  vStack(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    style: const Style(gap: 10),
                    children: [
                      wrap(
                        gap: 8,
                        children: [
                          if (meta.draft) badge('DRAFT', color: Colors.amber),
                          for (final t in meta.tags)
                            badge(
                              t,
                              color: Colors.indigo,
                              variant: BadgeVariant.subtle,
                            ),
                        ],
                      ),
                      h1(meta.title ?? '', style: const Style(margin: 0)),
                      p(
                        [
                          if (meta.author != null) ...[
                            txt('By '),
                            strong(meta.author!),
                            txt(' · '),
                          ],
                          if (dateStr != null) ...[
                            time(dateStr, datetime: dateStr),
                            txt(' · '),
                          ],
                          txt(
                            '${meta.wordCount} words · ${meta.readingTime.inMinutes} min read',
                          ),
                        ],
                        style: Style(
                          margin: 0,
                          fontSize: 13,
                          color: Color.cssVar('ink-muted'),
                        ),
                      ),
                      divider(spacing: 12),
                    ],
                  ),
                  div(classes: 'markdown-prose', children: [articleNode]),
                ],
              ),
            ),
            if (meta.headings.isNotEmpty)
              expanded(
                flex: 1,
                classes: 'split-col',
                child: sticky(
                  top: 88,
                  child: card(
                    style: _surfaceCardStyle,
                    children: [
                      tableOfContents(meta.headings),
                      divider(spacing: 14),
                      a(href: blogIndexHref, content: '← All Blog Posts'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

// =============================================================================
// 8. Custom 404 Page (`notFoundPage` — always `404.html`, excluded from sitemap)
// =============================================================================

SitePage buildNotFoundPage() => SitePage(
  path: '404',
  title: '404 — Page Not Found | Hasty',
  description: 'The requested page could not be found.',
  body: center(
    style: Style(minHeight: vh(50)),
    child: card(
      padding: 40,
      style: _surfaceCardStyle.copyWith(
        maxWidth: 520,
        textAlign: TextAlign.center,
      ),
      children: [
        vStack(
          crossAxisAlignment: CrossAxisAlignment.center,
          style: const Style(gap: 16),
          children: [
            svg(
              width: 64,
              height: 64,
              viewBox: '0 0 64 64',
              fill: Colors.transparent,
              stroke: Colors.indigo,
              strokeWidth: 2.5,
              children: [
                svgTitle('Compass 404 Icon'),
                circle(cx: 32, cy: 32, r: 26),
                polygon(
                  points: '24,40 28,26 42,22 38,36',
                  fill: Colors.indigo.withOpacity(0.18),
                  stroke: Colors.indigo,
                  strokeWidth: 2,
                ),
              ],
            ),
            badge('HTTP 404', color: Colors.rose, variant: BadgeVariant.subtle),
            h1('Page not found', style: const Style(margin: 0)),
            p(
              'This route does not exist — served via Hasty\'s custom 404.html support and automatically excluded from sitemap.xml.',
              style: Style(margin: 0, color: Color.cssVar('ink-muted')),
            ),
            a(
              href: './index.html',
              style: const Style(textDecoration: TextDecoration.none),
              content: button(
                'Return to Showcase',
                variant: ButtonVariant.primary,
              ),
            ),
          ],
        ),
      ],
    ),
  ),
);

// =============================================================================
// 9. CLI Entrypoint (`Parser` with negation, clustering, repeatable `--tag`)
// =============================================================================

Future<void> main(List<String> args) async {
  final parser = Parser()
    ..register(
      '--output',
      'Output directory for generated static files',
      type: String,
      defaultsTo: 'build',
      aliases: ['-o', 'output'],
    )
    ..register(
      '--base-url',
      'Canonical base URL used for sitemap.xml, rss.xml, and og:url',
      type: String,
      defaultsTo: 'https://bendyland.github.io/Hasty',
    )
    ..register('--minify', 'Minify emitted HTML and CSS files', aliases: ['-m'])
    ..register(
      '--pretty-urls',
      'Emit route/index.html directories instead of route.html',
      aliases: ['-p'],
    )
    ..register(
      '--clean',
      'Clean output directory before generating site',
      aliases: ['-c'],
    )
    ..register(
      '--include-drafts',
      'Include draft Markdown posts (draft: true) in output',
    )
    ..register(
      '--tag',
      'Filter blog posts by frontmatter tag (repeatable)',
      type: String,
      multiple: true,
    )
    ..register('--help', 'Show CLI usage information', aliases: ['-h']);

  try {
    parser.parse(args);
  } catch (e) {
    print(e);
    parser.printFlags();
    exit(1);
  }

  if (parser.flag('--help')) {
    print(
      parser.formatHelp(header: 'Hasty v1.0.0 Flagship Site Builder — Flags:'),
    );
    return;
  }

  final outDir = parser.option<String>('--output')!;
  final baseUrl = parser.option<String>('--base-url')!;
  final minify = parser.flag('--minify');
  final prettyUrls = parser.flag('--pretty-urls');
  final clean = parser.flag('--clean');
  final includeDrafts = parser.flag('--include-drafts');
  final filterTags = parser.options<String>('--tag');

  final posts = _loadShowcasePosts(
    includeDrafts: includeDrafts,
    filterTags: filterTags,
  );

  final pages = <SitePage>[
    SitePage(
      path: 'index',
      title: 'Hasty 1.0 — SwiftUI-Inspired Static Site Generator for Dart',
      description:
          'Interactive showcase of Hasty layouts, CssSize units, dark-mode StyleSheets, GFM Markdown, typed SVG, and accessible components.',
      priority: 1.0,
      changeFreq: SitemapChangeFreq.weekly,
      lastModified: DateTime.utc(2026, 12, 6),
      meta: const {
        'og:title': 'Hasty 1.0 — Static Site Generator for Dart',
        'og:type': 'website',
      },
      body: buildHomePage(prettyUrls: prettyUrls),
    ),
    SitePage(
      path: 'markdown-guide',
      title: 'GFM Markdown, Frontmatter & TOC Guide — Hasty',
      description: _parsedGuideDoc.description,
      priority: 0.9,
      changeFreq: SitemapChangeFreq.monthly,
      lastModified: _parsedGuideDoc.date,
      meta: const {
        'og:title': 'Authoring GFM Content & Frontmatter in Hasty',
        'og:type': 'article',
      },
      body: buildMarkdownGuidePage(prettyUrls: prettyUrls),
    ),
    SitePage(
      path: 'blog',
      title: 'Engineering Blog — Hasty',
      description:
          'Release notes, architecture deep-dives, and static web guides.',
      priority: 0.8,
      changeFreq: SitemapChangeFreq.weekly,
      lastModified: posts.isNotEmpty ? posts.first.date : null,
      body: buildBlogIndexPage(
        posts,
        prettyUrls: prettyUrls,
        includeDrafts: includeDrafts,
      ),
    ),
    for (final post in posts)
      buildBlogPostSitePage(post, prettyUrls: prettyUrls),
  ];

  final rssFeed = RssFeed(
    title: 'Hasty Engineering Blog',
    siteUrl: baseUrl,
    description: 'Updates and architecture guides from the Hasty SSG project.',
    items: [
      for (final post in posts.where((p) => !p.draft))
        RssItem(
          title: post.title ?? post.slug!,
          link: prettyUrls ? '/blog/${post.slug}/' : '/blog/${post.slug}.html',
          description: post.description ?? post.excerpt ?? '',
          pubDate: post.date,
          author: post.author,
          categories: post.tags,
        ),
    ],
  );

  await emitSite(
    pages,
    outputDir: outDir,
    clean: clean,
    sharedStyleSheet: siteStyles,
    layoutWithContext: (body, ctx) =>
        buildSiteShell(body, ctx, postCount: posts.length),
    notFoundPage: buildNotFoundPage(),
    prettyUrls: prettyUrls,
    generateSitemap: true,
    generateRobotsTxt: true,
    rssFeed: rssFeed,
    baseUrl: baseUrl,
    minify: minify,
  );
}
