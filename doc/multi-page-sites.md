# Multi-Page Sites, Routing Context, Sitemaps & Feeds

## `emitSite` & `SiteContext`

When building multi-page sites with nested directories (e.g. `blog/2026/launch/index.html`), use `layoutWithContext` to resolve relative URLs and static assets automatically at any directory depth:

```dart
await emitSite(
  pages,
  outputDir: 'build',
  assetsDir: 'public',        // copies public/* into build/*
  clean: true,                // removes stale files before building
  prettyUrls: true,           // emits about/index.html instead of about.html
  sharedStyleSheet: styles,   // writes build/styles.css once & links relatively
  notFoundPage: SitePage(     // always emitted as build/404.html & omitted from sitemap
    path: '404',
    title: 'Page Not Found',
    body: center(child: h1('404 — Page Not Found')),
  ),
  layoutWithContext: (body, ctx) => vStack(
    children: [
      skipLink(targetId: 'main'),
      header(
        children: [
          img(src: ctx.asset('logo.svg'), alt: 'Logo'),
          navBar(links: [
            navLink(label: 'Home', href: ctx.urlFor('/'), active: ctx.isActive('/')),
            navLink(label: 'Docs', href: ctx.urlFor('/docs'), active: ctx.isActive('/docs')),
          ]),
        ],
      ),
      main_(id: 'main', children: [body]),
    ],
  ),
  baseUrl: 'https://example.com',
  generateSitemap: true,
  generateRobotsTxt: true,
);
```

## SEO Metadata, Sitemaps & RSS 2.0

- **Canonical & OpenGraph URLs**: Supplying `baseUrl` automatically injects `<link rel="canonical" href="...">` and `og:url` into every page (except `404.html`).
- **Fine-grained Sitemaps**: Configure `lastModified`, `changeFreq` (`SitemapChangeFreq`), `priority`, or `excludeFromSitemap: true` per `SitePage`.
- **Syndication**: Pass `rssFeed: RssFeed(...)` to `emitSite` (or call `renderRssFeed` directly) to generate `rss.xml` and auto-link `<link rel="alternate" type="application/rss+xml">` in `<head>`.
