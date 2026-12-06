# GFM Markdown, Frontmatter & Content Collections

## Safe GitHub-Flavored Markdown (`markdown()`)

`markdown(source)` parses Markdown into Hasty `Node` trees with zero external dependencies:

- **Headings** (`#`–`######`) with automatic deduplicated URL-friendly `id` slugs and optional clickable anchor links (`headingAnchors: true`)
- **Inline formatting**: `**bold**`, `_italic_` (preserving `snake_case_names`), `~~strikethrough~~`, `` `code` ``, `[links](url "Title")`, `![images](src "Title")`, and `<https://...>` / `<user@example.com>` autolinks
- **GFM Pipe Tables** with `:---` (left), `:---:` (center), and `---:` (right) column alignments
- **Lists**: Nested `<ul>`/`<ol>` hierarchies and `- [x]` / `- [ ]` task lists
- **Admonitions**: GitHub-style `> [!NOTE]`, `> [!TIP]`, `> [!IMPORTANT]`, `> [!WARNING]`, and `> [!CAUTION]` callouts
- **XSS Protection by Default**: Raw HTML is entity-escaped, and `javascript:`, `vbscript:`, and unsafe `data:` URLs are neutralized automatically unless `allowUnsafeUrls: true` is passed

## YAML Frontmatter & Content Directories

Use `parseMarkdownDocument` (in-memory) or `loadMarkdownDirectory` (`dart:io`) to load Markdown content collections:

```dart
final docs = await loadMarkdownDirectory('content/blog'); // skips draft: true, sorts newest first

for (final doc in docs) {
  final page = SitePage.fromMarkdown(
    doc,
    path: 'blog/${doc.slug}',
    headingAnchors: true,
    wrapper: (articleNode, meta) => hStack(
      crossAxisAlignment: CrossAxisAlignment.start,
      style: const Style(gap: 32),
      children: [
        expanded(flex: 3, child: articleNode),
        expanded(flex: 1, child: tableOfContents(meta.headings)),
      ],
    ),
  );
}
```
