import 'package:hasty/src/node.dart';
import 'package:hasty/src/style.dart';
import 'package:hasty/src/tags.dart';

final _headingRe = RegExp(r'^(#{1,6})\s+(.+?)\s*#*\s*$');
final _fenceOpenRe = RegExp(r'^(`{3,}|~{3,})\s*([^\s`~]*)\s*$');
final _hrRe = RegExp(r'^\s*(?:(-\s*){3,}|(\*\s*){3,}|(_\s*){3,})\s*$');
final _ulItemIndentRe = RegExp(r'^(\s*)([-*+])\s+(.*)$');
final _olItemIndentRe = RegExp(r'^(\s*)(\d+)\.\s+(.*)$');
final _blockquoteRe = RegExp(r'^\s*>\s?(.*)$');
final _taskMarkerRe = RegExp(r'^\[([ xX])\]\s+(.*)$');
final _admonitionRe = RegExp(
  r'^\[!(NOTE|TIP|IMPORTANT|WARNING|CAUTION)\]\s*$',
  caseSensitive: false,
);
final _autolinkUrlRe = RegExp(r'^<(https?://[^\s<>]+)>$', caseSensitive: false);
final _autolinkEmailRe = RegExp(
  r'^<([a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,})>$',
);

/// Represents an ATX heading extracted from a Markdown document for building
/// sidebars and Tables of Contents.
class MarkdownHeading {
  /// Heading depth from `1` (`<h1>`) to `6` (`<h6>`).
  final int level;

  /// Plain-text heading label with inline Markdown formatting stripped.
  final String text;

  /// Deduplicated URL-safe `id` slug generated for this heading.
  final String id;

  /// Creates a [MarkdownHeading].
  const MarkdownHeading({
    required this.level,
    required this.text,
    required this.id,
  });

  @override
  bool operator ==(Object other) =>
      other is MarkdownHeading &&
      other.level == level &&
      other.text == text &&
      other.id == id;

  @override
  int get hashCode => Object.hash(level, text, id);

  @override
  String toString() => 'MarkdownHeading(h$level #$id: $text)';
}

/// Parsed Markdown document containing YAML frontmatter metadata, stripped
/// Markdown [content], computed reading metrics, and extracted [headings].
class MarkdownDocument {
  /// Parsed key-value metadata from the leading `--- ... ---` block.
  final Map<String, Object?> frontmatter;

  /// Markdown body with any leading frontmatter removed.
  final String content;

  /// Extracted ATX headings for Table-of-Contents generation.
  final List<MarkdownHeading> headings;

  /// Total word count of the prose body.
  final int wordCount;

  /// Estimated reading duration (at ~200 words per minute).
  final Duration readingTime;

  /// Plain-text or summary excerpt extracted before `<!-- more -->` or from
  /// the opening paragraph.
  final String? excerpt;

  /// Fallback route slug (populated from frontmatter `slug` or file path).
  final String? fallbackSlug;

  /// Creates a [MarkdownDocument].
  const MarkdownDocument({
    required this.frontmatter,
    required this.content,
    required this.headings,
    required this.wordCount,
    required this.readingTime,
    this.excerpt,
    this.fallbackSlug,
  });

  /// Document `title` from frontmatter (or the first `<h1>` heading if unset).
  String? get title {
    final raw = frontmatter['title'];
    if (raw is String && raw.isNotEmpty) return raw;
    for (final h in headings) {
      if (h.level == 1) return h.text;
    }
    return null;
  }

  /// Document `description` from frontmatter, if present.
  String? get description {
    final raw = frontmatter['description'];
    return raw is String && raw.isNotEmpty ? raw : null;
  }

  /// Parsed `date` from frontmatter (when formatted as ISO-8601 `YYYY-MM-DD`).
  DateTime? get date {
    final raw = frontmatter['date'];
    if (raw is DateTime) return raw;
    if (raw is String && raw.isNotEmpty) return DateTime.tryParse(raw);
    return null;
  }

  /// List of `tags` from frontmatter (`[]` when unset).
  List<String> get tags {
    final raw = frontmatter['tags'];
    if (raw is List) return raw.map((e) => e.toString()).toList();
    if (raw is String && raw.isNotEmpty) {
      return raw
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return const [];
  }

  /// Whether `draft: true` is set in frontmatter.
  bool get draft => frontmatter['draft'] == true;

  /// Route `slug` from frontmatter, falling back to [fallbackSlug].
  String? get slug {
    final raw = frontmatter['slug'];
    if (raw is String && raw.isNotEmpty) return raw;
    return fallbackSlug;
  }

  /// Optional `author` string from frontmatter.
  String? get author {
    final raw = frontmatter['author'];
    return raw is String && raw.isNotEmpty ? raw : null;
  }

  /// Optional `layout` name from frontmatter.
  String? get layout {
    final raw = frontmatter['layout'];
    return raw is String && raw.isNotEmpty ? raw : null;
  }

  /// Returns a copy of this document with [fallbackSlug] set if not already present.
  MarkdownDocument withFallbackSlug(String newSlug) => MarkdownDocument(
    frontmatter: frontmatter,
    content: content,
    headings: headings,
    wordCount: wordCount,
    readingTime: readingTime,
    excerpt: excerpt,
    fallbackSlug: fallbackSlug ?? newSlug,
  );

  /// Renders [content] into a Hasty container [Node].
  Node toNode({
    String tag = 'article',
    String? id,
    String? classes,
    Style? style,
    bool headingIds = true,
    bool headingAnchors = false,
    bool allowUnsafeUrls = false,
  }) {
    return markdown(
      content,
      tag: tag,
      id: id,
      classes: classes,
      style: style,
      headingIds: headingIds,
      headingAnchors: headingAnchors,
      allowUnsafeUrls: allowUnsafeUrls,
    );
  }
}

/// Parses a Markdown [rawSource] containing optional YAML `--- ... ---`
/// frontmatter into a [MarkdownDocument].
MarkdownDocument parseMarkdownDocument(
  String rawSource, {
  String? fallbackSlug,
}) {
  final normalized = rawSource.replaceAll('\r\n', '\n');
  final (meta, body) = _extractFrontmatter(normalized);
  final headings = extractHeadings(body);
  final plainWords = _stripMarkdownToWords(body);
  final wordCount = plainWords.length;
  final minutes = wordCount == 0 ? 0 : ((wordCount + 199) ~/ 200);
  final excerpt =
      (meta['excerpt'] is String && (meta['excerpt'] as String).isNotEmpty)
      ? meta['excerpt'] as String
      : _extractExcerpt(body);

  return MarkdownDocument(
    frontmatter: Map.unmodifiable(meta),
    content: body,
    headings: List.unmodifiable(headings),
    wordCount: wordCount,
    readingTime: Duration(minutes: minutes),
    excerpt: excerpt,
    fallbackSlug: fallbackSlug,
  );
}

/// Alias for [parseMarkdownDocument] that extracts YAML frontmatter and body
/// metadata from [rawSource].
MarkdownDocument parseFrontmatter(String rawSource, {String? fallbackSlug}) =>
    parseMarkdownDocument(rawSource, fallbackSlug: fallbackSlug);

/// Extracts all ATX headings (`#`–`######`) from [source] along with their
/// deduplicated `id` slugs, skipping frontmatter and fenced code blocks.
List<MarkdownHeading> extractHeadings(String source) {
  final normalized = source.replaceAll('\r\n', '\n');
  final (_, body) = _extractFrontmatter(normalized);
  final lines = body.split('\n');
  final slugCounts = <String, int>{};
  final result = <MarkdownHeading>[];

  var i = 0;
  while (i < lines.length) {
    final line = lines[i];
    final fenceMatch = _fenceOpenRe.firstMatch(line.trimLeft());
    if (fenceMatch != null) {
      final marker = fenceMatch.group(1)!;
      final ch = marker[0];
      i++;
      while (i < lines.length) {
        final trimmed = lines[i].trimLeft();
        if (trimmed.startsWith(ch * marker.length) &&
            trimmed.replaceAll(ch, '').trim().isEmpty) {
          i++;
          break;
        }
        i++;
      }
      continue;
    }

    final headingMatch = _headingRe.firstMatch(line);
    if (headingMatch != null) {
      final level = headingMatch.group(1)!.length;
      final rawText = headingMatch.group(2)!;
      final cleanText = _stripMarkdownFormatting(rawText).trim();
      final baseSlug = _slugify(cleanText);
      var slug = '';
      if (baseSlug.isNotEmpty) {
        final count = (slugCounts[baseSlug] ?? 0) + 1;
        slugCounts[baseSlug] = count;
        slug = count == 1 ? baseSlug : '$baseSlug-$count';
      }
      result.add(MarkdownHeading(level: level, text: cleanText, id: slug));
    }
    i++;
  }
  return result;
}

/// Converts a Markdown [source] document into a container [Node] (`<div>` or `<article>`).
///
/// - All text and attribute values are rendered through Hasty's typed [Node] tree,
///   meaning raw HTML in untrusted Markdown is escaped automatically.
/// - Dangerous `javascript:`, `vbscript:`, and non-image `data:` URLs are neutralized
///   unless [allowUnsafeUrls] is explicitly set to `true`.
/// - Supports GFM pipe tables, nested lists, task lists (`- [x]`), autolinks,
///   and GitHub-style `> [!NOTE]` callout blockquotes.
Node markdown(
  String source, {
  String tag = 'div',
  String? id,
  String? classes,
  Style? style,
  bool headingIds = true,
  bool headingAnchors = false,
  bool allowUnsafeUrls = false,
}) {
  final children = parseMarkdownNodes(
    source,
    headingIds: headingIds,
    headingAnchors: headingAnchors,
    allowUnsafeUrls: allowUnsafeUrls,
  );
  return Node(
    tag: tag,
    attrs: {
      'id': id,
      'class': classes,
      'style': style != null && style.inlineStyle.isNotEmpty
          ? style.inlineStyle
          : null,
    },
    children: children,
  );
}

/// Parses a Markdown [source] string into a list of top-level Hasty [Node]s.
List<Node> parseMarkdownNodes(
  String source, {
  bool headingIds = true,
  bool headingAnchors = false,
  bool allowUnsafeUrls = false,
}) {
  final slugCounts = <String, int>{};
  final normalized = source.replaceAll('\r\n', '\n');
  final (_, body) = _extractFrontmatter(normalized);
  return _parseBlocks(
    body.split('\n'),
    headingIds: headingIds,
    headingAnchors: headingAnchors,
    allowUnsafeUrls: allowUnsafeUrls,
    slugCounts: slugCounts,
  );
}

List<Node> _parseBlocks(
  List<String> lines, {
  required bool headingIds,
  required bool headingAnchors,
  required bool allowUnsafeUrls,
  required Map<String, int> slugCounts,
}) {
  final nodes = <Node>[];
  var i = 0;

  while (i < lines.length) {
    final line = lines[i];

    // Skip blank lines and <!-- more --> markers.
    if (line.trim().isEmpty || line.trim() == '<!-- more -->') {
      i++;
      continue;
    }

    // Fenced code block (``` or ~~~).
    final fenceMatch = _fenceOpenRe.firstMatch(line.trimLeft());
    if (fenceMatch != null) {
      final fenceMarker = fenceMatch.group(1)!;
      final fenceChar = fenceMarker[0];
      final lang = fenceMatch.group(2)!;
      final codeLines = <String>[];
      i++;
      while (i < lines.length) {
        final trimmed = lines[i].trimLeft();
        if (trimmed.startsWith(fenceChar * fenceMarker.length) &&
            trimmed.replaceAll(fenceChar, '').trim().isEmpty) {
          i++;
          break;
        }
        codeLines.add(lines[i]);
        i++;
      }
      final codeNode = code(
        codeLines.join('\n'),
        classes: lang.isNotEmpty ? 'language-$lang' : null,
      );
      nodes.add(pre(codeNode));
      continue;
    }

    // ATX Headings (# .. ######).
    final headingMatch = _headingRe.firstMatch(line);
    if (headingMatch != null) {
      final level = headingMatch.group(1)!.length;
      final rawHeading = headingMatch.group(2)!;
      final parsedInline = parseInlineMarkdown(
        rawHeading,
        allowUnsafeUrls: allowUnsafeUrls,
      );
      String? slug;
      if (headingIds) {
        final baseSlug = _slugify(_stripMarkdownFormatting(rawHeading));
        if (baseSlug.isNotEmpty) {
          final count = (slugCounts[baseSlug] ?? 0) + 1;
          slugCounts[baseSlug] = count;
          slug = count == 1 ? baseSlug : '$baseSlug-$count';
        }
      }
      final Object headingContent;
      if (headingAnchors && slug != null) {
        headingContent = <Node>[
          ...parsedInline,
          txt(' '),
          a(
            href: '#$slug',
            content: '#',
            classes: 'heading-anchor',
            aria: const {'hidden': 'true'},
          ),
        ];
      } else {
        headingContent = _collapseSingleText(parsedInline);
      }
      nodes.add(switch (level) {
        1 => h1(headingContent, id: slug),
        2 => h2(headingContent, id: slug),
        3 => h3(headingContent, id: slug),
        4 => h4(headingContent, id: slug),
        5 => h5(headingContent, id: slug),
        _ => h6(headingContent, id: slug),
      });
      i++;
      continue;
    }

    // Horizontal rule (---, ***, ___).
    if (_hrRe.hasMatch(line)) {
      nodes.add(hr());
      i++;
      continue;
    }

    // GFM Pipe Table.
    final tableResult = _tryParseTable(
      lines,
      i,
      allowUnsafeUrls: allowUnsafeUrls,
    );
    if (tableResult != null) {
      final (tableNode, nextIdx) = tableResult;
      nodes.add(tableNode);
      i = nextIdx;
      continue;
    }

    // Blockquote (> ...) including GitHub-style > [!NOTE] admonitions.
    if (_blockquoteRe.hasMatch(line)) {
      final quoteLines = <String>[];
      while (i < lines.length && _blockquoteRe.hasMatch(lines[i])) {
        quoteLines.add(_blockquoteRe.firstMatch(lines[i])!.group(1)!);
        i++;
      }
      final admonitionMatch = quoteLines.isNotEmpty
          ? _admonitionRe.firstMatch(quoteLines.first.trim())
          : null;
      if (admonitionMatch != null) {
        final kind = admonitionMatch.group(1)!.toUpperCase();
        final bodyNodes = _parseBlocks(
          quoteLines.sublist(1),
          headingIds: headingIds,
          headingAnchors: headingAnchors,
          allowUnsafeUrls: allowUnsafeUrls,
          slugCounts: slugCounts,
        );
        nodes.add(_renderAdmonition(kind, bodyNodes));
      } else {
        final inner = _parseBlocks(
          quoteLines,
          headingIds: headingIds,
          headingAnchors: headingAnchors,
          allowUnsafeUrls: allowUnsafeUrls,
          slugCounts: slugCounts,
        );
        nodes.add(blockquote(inner));
      }
      continue;
    }

    // Unordered or Ordered List (with nested sub-lists and task items).
    if (_ulItemIndentRe.hasMatch(line) || _olItemIndentRe.hasMatch(line)) {
      final (listNode, nextIdx) = _parseList(
        lines,
        i,
        allowUnsafeUrls: allowUnsafeUrls,
      );
      nodes.add(listNode);
      i = nextIdx;
      continue;
    }

    // Paragraph (consume consecutive non-special, non-blank lines).
    final paraLines = <String>[];
    while (i < lines.length) {
      final cur = lines[i];
      if (cur.trim().isEmpty ||
          cur.trim() == '<!-- more -->' ||
          _fenceOpenRe.hasMatch(cur.trimLeft()) ||
          _headingRe.hasMatch(cur) ||
          _hrRe.hasMatch(cur) ||
          _blockquoteRe.hasMatch(cur) ||
          _ulItemIndentRe.hasMatch(cur) ||
          _olItemIndentRe.hasMatch(cur) ||
          _tryParseTable(lines, i, allowUnsafeUrls: allowUnsafeUrls) != null) {
        break;
      }
      paraLines.add(cur);
      i++;
    }
    nodes.add(
      p(_parseParagraphLines(paraLines, allowUnsafeUrls: allowUnsafeUrls)),
    );
  }

  return nodes;
}

Node _renderAdmonition(String kind, List<Node> bodyNodes) {
  final (accent, icon, labelText) = switch (kind) {
    'TIP' => (Colors.emerald, '💡', 'Tip'),
    'IMPORTANT' => (Colors.purple, '📌', 'Important'),
    'WARNING' => (Colors.amber, '⚠️', 'Warning'),
    'CAUTION' => (Colors.red, '⛔', 'Caution'),
    _ => (Colors.blue, 'ℹ️', 'Note'),
  };
  return div(
    role: 'alert',
    classes: 'markdown-alert markdown-alert-${kind.toLowerCase()}',
    style: Style(
      backgroundColor: accent.withOpacity(0.1),
      borderLeft: '4px solid $accent',
      borderRadius: 6,
      padding: 14,
      color: Colors.darkGray,
    ),
    children: [
      p([
        span('$icon '),
        strong(labelText, style: Style(color: accent)),
      ], style: const Style(marginTop: 0, marginBottom: 6)),
      ...bodyNodes,
    ],
  );
}

int _measureIndent(String line) {
  var cols = 0;
  for (var i = 0; i < line.length; i++) {
    if (line[i] == ' ') {
      cols++;
    } else if (line[i] == '\t') {
      cols += 4;
    } else {
      break;
    }
  }
  return cols;
}

(Node, int) _parseList(
  List<String> lines,
  int startIndex, {
  required bool allowUnsafeUrls,
}) {
  final firstLine = lines[startIndex];
  final ulFirst = _ulItemIndentRe.firstMatch(firstLine);
  final olFirst = _olItemIndentRe.firstMatch(firstLine);
  final isOrdered = olFirst != null && ulFirst == null;
  final baseIndent = _measureIndent(firstLine);
  final startNum = isOrdered ? int.tryParse(olFirst.group(2)!) : null;

  final items = <Node>[];
  var i = startIndex;

  while (i < lines.length) {
    if (lines[i].trim().isEmpty) {
      // Allow a single blank line inside a loose list if the next line continues at >= baseIndent.
      if (i + 1 < lines.length &&
          lines[i + 1].trim().isNotEmpty &&
          _measureIndent(lines[i + 1]) >= baseIndent &&
          (_ulItemIndentRe.hasMatch(lines[i + 1]) ||
              _olItemIndentRe.hasMatch(lines[i + 1]))) {
        i++;
        continue;
      }
      break;
    }

    if (_hrRe.hasMatch(lines[i])) break;

    final indent = _measureIndent(lines[i]);
    if (indent < baseIndent) break;

    final ulMatch = _ulItemIndentRe.firstMatch(lines[i]);
    final olMatch = _olItemIndentRe.firstMatch(lines[i]);

    // Stop if the item at baseIndent switches from ul to ol or vice-versa.
    if (indent == baseIndent) {
      if (isOrdered && olMatch == null) break;
      if (!isOrdered && ulMatch == null) break;
    } else if (ulMatch == null && olMatch == null) {
      break;
    }

    final rawFirstText = isOrdered
        ? (olMatch?.group(3) ?? ulMatch!.group(3)!)
        : (ulMatch?.group(3) ?? olMatch!.group(3)!);

    final textParts = <String>[rawFirstText];
    final nestedLists = <Node>[];
    i++;

    while (i < lines.length) {
      final nextLine = lines[i];
      if (nextLine.trim().isEmpty) break;
      if (_hrRe.hasMatch(nextLine)) break;

      final nextIndent = _measureIndent(nextLine);
      final nextIsUl = _ulItemIndentRe.hasMatch(nextLine);
      final nextIsOl = _olItemIndentRe.hasMatch(nextLine);

      if (nextIsUl || nextIsOl) {
        if (nextIndent > baseIndent) {
          final (subList, afterSub) = _parseList(
            lines,
            i,
            allowUnsafeUrls: allowUnsafeUrls,
          );
          nestedLists.add(subList);
          i = afterSub;
          continue;
        }
        break;
      }

      if (nextIndent > baseIndent) {
        textParts.add(nextLine.trim());
        i++;
      } else {
        break;
      }
    }

    final joinedText = textParts.join(' ');
    final taskMatch = _taskMarkerRe.firstMatch(joinedText);

    if (taskMatch != null) {
      final isChecked = taskMatch.group(1)!.toLowerCase() == 'x';
      final taskBody = taskMatch.group(2)!;
      final inlineNodes = parseInlineMarkdown(
        taskBody,
        allowUnsafeUrls: allowUnsafeUrls,
      );
      items.add(
        li(
          <Node>[
            input(type: 'checkbox', checked: isChecked, disabled: true),
            txt(' '),
            ...inlineNodes,
            ...nestedLists,
          ],
          classes: 'task-list-item',
          style: const Style(listStyle: 'none'),
        ),
      );
    } else if (nestedLists.isNotEmpty) {
      final inlineNodes = parseInlineMarkdown(
        joinedText,
        allowUnsafeUrls: allowUnsafeUrls,
      );
      items.add(li(<Node>[...inlineNodes, ...nestedLists]));
    } else {
      items.add(
        li(_inlineContent(joinedText, allowUnsafeUrls: allowUnsafeUrls)),
      );
    }
  }

  if (isOrdered) {
    return (
      ol(
        start: (startNum != null && startNum != 1) ? startNum : null,
        children: items,
      ),
      i,
    );
  }
  return (ul(children: items), i);
}

(Node, int)? _tryParseTable(
  List<String> lines,
  int startIndex, {
  required bool allowUnsafeUrls,
}) {
  if (startIndex + 1 >= lines.length) return null;
  final headerLine = lines[startIndex];
  final delimLine = lines[startIndex + 1];
  if (!headerLine.contains('|') || !delimLine.contains('|')) return null;

  final alignments = _parseTableAlignments(delimLine);
  if (alignments == null || alignments.isEmpty) return null;

  final headerCells = _splitTableCells(headerLine);
  if (headerCells.length != alignments.length) return null;

  final headerNodes = <Node>[
    for (var c = 0; c < headerCells.length; c++)
      th(
        content: _inlineContent(
          headerCells[c],
          allowUnsafeUrls: allowUnsafeUrls,
        ),
        scope: Scope.col,
        style: alignments[c] != null ? Style(textAlign: alignments[c]) : null,
      ),
  ];

  final bodyRows = <Node>[];
  var i = startIndex + 2;
  while (i < lines.length) {
    final rowLine = lines[i];
    if (rowLine.trim().isEmpty || !rowLine.contains('|')) break;
    if (_fenceOpenRe.hasMatch(rowLine.trimLeft()) ||
        _headingRe.hasMatch(rowLine) ||
        _blockquoteRe.hasMatch(rowLine)) {
      break;
    }
    final rawCells = _splitTableCells(rowLine);
    final rowCells = <Node>[
      for (var c = 0; c < alignments.length; c++)
        td(
          content: c < rawCells.length
              ? _inlineContent(rawCells[c], allowUnsafeUrls: allowUnsafeUrls)
              : '',
          style: alignments[c] != null ? Style(textAlign: alignments[c]) : null,
        ),
    ];
    bodyRows.add(tr(children: rowCells));
    i++;
  }

  return (
    table(
      children: [
        thead(children: [tr(children: headerNodes)]),
        if (bodyRows.isNotEmpty) tbody(children: bodyRows),
      ],
    ),
    i,
  );
}

List<TextAlign?>? _parseTableAlignments(String delimLine) {
  final cells = _splitTableCells(delimLine);
  if (cells.isEmpty) return null;
  final alignments = <TextAlign?>[];
  for (final raw in cells) {
    final cell = raw.trim();
    if (!RegExp(r'^:?-{1,}:?$').hasMatch(cell)) return null;
    final left = cell.startsWith(':');
    final right = cell.endsWith(':');
    if (left && right) {
      alignments.add(TextAlign.center);
    } else if (right) {
      alignments.add(TextAlign.right);
    } else if (left) {
      alignments.add(TextAlign.left);
    } else {
      alignments.add(null);
    }
  }
  return alignments;
}

List<String> _splitTableCells(String line) {
  var trimmed = line.trim();
  if (trimmed.startsWith('|')) trimmed = trimmed.substring(1);
  if (trimmed.endsWith('|') && !trimmed.endsWith(r'\|')) {
    trimmed = trimmed.substring(0, trimmed.length - 1);
  }

  final cells = <String>[];
  final buf = StringBuffer();
  var inCode = false;
  for (var i = 0; i < trimmed.length; i++) {
    final ch = trimmed[i];
    if (ch == r'\' && i + 1 < trimmed.length && trimmed[i + 1] == '|') {
      buf.write('|');
      i++;
      continue;
    }
    if (ch == '`') {
      inCode = !inCode;
      buf.write(ch);
      continue;
    }
    if (ch == '|' && !inCode) {
      cells.add(buf.toString().trim());
      buf.clear();
      continue;
    }
    buf.write(ch);
  }
  cells.add(buf.toString().trim());
  return cells;
}

Object _parseParagraphLines(
  List<String> lines, {
  required bool allowUnsafeUrls,
}) {
  if (lines.length == 1) {
    return _inlineContent(lines.first.trim(), allowUnsafeUrls: allowUnsafeUrls);
  }
  final out = <Node>[];
  for (var idx = 0; idx < lines.length; idx++) {
    final rawLine = lines[idx];
    final hardBreak = rawLine.endsWith('  ') || rawLine.endsWith(r'\');
    final cleaned = rawLine.endsWith(r'\')
        ? rawLine.substring(0, rawLine.length - 1).trim()
        : rawLine.trim();
    out.addAll(parseInlineMarkdown(cleaned, allowUnsafeUrls: allowUnsafeUrls));
    if (idx < lines.length - 1) {
      if (hardBreak) {
        out.add(br());
      } else {
        _appendText(out, ' ');
      }
    }
  }
  return _collapseSingleText(out);
}

Object _inlineContent(String input, {required bool allowUnsafeUrls}) =>
    _collapseSingleText(
      parseInlineMarkdown(input, allowUnsafeUrls: allowUnsafeUrls),
    );

Object _collapseSingleText(List<Node> nodes) {
  if (nodes.isEmpty) return '';
  if (nodes.length == 1 && nodes.first.isText && !nodes.first.rawHtml) {
    return nodes.first.content!;
  }
  return nodes;
}

void _appendText(List<Node> nodes, String s) {
  if (s.isEmpty) return;
  if (nodes.isNotEmpty && nodes.last.isText && !nodes.last.rawHtml) {
    final prev = nodes.removeLast();
    nodes.add(txt('${prev.content}$s'));
  } else {
    nodes.add(txt(s));
  }
}

bool _isWordChar(int codeUnit) =>
    (codeUnit >= 0x30 && codeUnit <= 0x39) || // 0-9
    (codeUnit >= 0x41 && codeUnit <= 0x5A) || // A-Z
    (codeUnit >= 0x61 && codeUnit <= 0x7A); // a-z

bool _isSafeMarkdownUrl(String rawUrl, {required bool isImage}) {
  final stripped = rawUrl.replaceAll(RegExp(r'[\x00-\x20]+'), '').toLowerCase();
  if (stripped.startsWith('javascript:') || stripped.startsWith('vbscript:')) {
    return false;
  }
  if (stripped.startsWith('data:')) {
    if (!isImage) return false;
    return stripped.startsWith('data:image/png;') ||
        stripped.startsWith('data:image/jpeg;') ||
        stripped.startsWith('data:image/jpg;') ||
        stripped.startsWith('data:image/gif;') ||
        stripped.startsWith('data:image/webp;');
  }
  return true;
}

(String, String?) _splitDestinationAndTitle(String rawTarget) {
  final trimmed = rawTarget.trim();
  if (trimmed.isEmpty) return ('', null);

  // Angle-bracket destination: <https://example.com/a b> "Title"
  if (trimmed.startsWith('<')) {
    final closeAngle = trimmed.indexOf('>');
    if (closeAngle != -1) {
      final url = trimmed.substring(1, closeAngle).trim();
      final rest = trimmed.substring(closeAngle + 1).trim();
      return (url, _extractQuotedTitle(rest));
    }
  }

  // Trailing "title" or 'title' separated by whitespace
  final titleMatch = RegExp(
    r'''^(\S+)\s+(?:"((?:[^"\\]|\\.)*)"|'((?:[^'\\]|\\.)*)')$''',
  ).firstMatch(trimmed);
  if (titleMatch != null) {
    final url = titleMatch.group(1)!;
    final rawTitle = (titleMatch.group(2) ?? titleMatch.group(3) ?? '')
        .replaceAll(r'\"', '"')
        .replaceAll(r"\'", "'");
    return (url, rawTitle);
  }

  return (trimmed, null);
}

String? _extractQuotedTitle(String rest) {
  if (rest.length < 2) return null;
  if ((rest.startsWith('"') && rest.endsWith('"')) ||
      (rest.startsWith("'") && rest.endsWith("'"))) {
    return rest.substring(1, rest.length - 1);
  }
  return null;
}

/// Parses inline Markdown formatting (`**bold**`, `*italic*`, `_italic_`,
/// `` `code` ``, `~~del~~`, `[links](url "title")`, `![images](src "title")`,
/// and `<https://...>` autolinks) into [Node]s.
List<Node> parseInlineMarkdown(String input, {bool allowUnsafeUrls = false}) {
  final nodes = <Node>[];
  final buf = StringBuffer();
  var i = 0;

  void flush() {
    if (buf.isNotEmpty) {
      _appendText(nodes, buf.toString());
      buf.clear();
    }
  }

  while (i < input.length) {
    final ch = input[i];

    // Backslash escape (\*, \_, \`, \[, \!, \\).
    if (ch == r'\' && i + 1 < input.length) {
      const escapable = r'\`*_{}[]()#+-.!~|<>';
      if (escapable.contains(input[i + 1])) {
        buf.write(input[i + 1]);
        i += 2;
        continue;
      }
    }

    // Inline code (`...`).
    if (ch == '`') {
      var ticks = 1;
      while (i + ticks < input.length && input[i + ticks] == '`') {
        ticks++;
      }
      final delimiter = '`' * ticks;
      final closeIdx = input.indexOf(delimiter, i + ticks);
      if (closeIdx != -1) {
        flush();
        var snippet = input.substring(i + ticks, closeIdx);
        if (snippet.length >= 2 &&
            snippet.startsWith(' ') &&
            snippet.endsWith(' ')) {
          snippet = snippet.substring(1, snippet.length - 1);
        }
        nodes.add(code(snippet));
        i = closeIdx + ticks;
        continue;
      }
      buf.write(delimiter);
      i += ticks;
      continue;
    }

    // Autolinks (<https://...> or <user@example.com>).
    if (ch == '<') {
      final closeAngle = input.indexOf('>', i + 1);
      if (closeAngle != -1) {
        final candidate = input.substring(i, closeAngle + 1);
        final urlMatch = _autolinkUrlRe.firstMatch(candidate);
        if (urlMatch != null) {
          final url = urlMatch.group(1)!;
          flush();
          nodes.add(a(href: url, content: url));
          i = closeAngle + 1;
          continue;
        }
        final emailMatch = _autolinkEmailRe.firstMatch(candidate);
        if (emailMatch != null) {
          final email = emailMatch.group(1)!;
          flush();
          nodes.add(a(href: 'mailto:$email', content: email));
          i = closeAngle + 1;
          continue;
        }
      }
    }

    // Image ![alt](src "title").
    if (ch == '!' && i + 1 < input.length && input[i + 1] == '[') {
      final linkParsed = _matchBracketAndParen(input, i + 1);
      if (linkParsed != null) {
        final (alt, rawTarget, nextIdx) = linkParsed;
        final (src, title) = _splitDestinationAndTitle(rawTarget);
        flush();
        if (allowUnsafeUrls || _isSafeMarkdownUrl(src, isImage: true)) {
          nodes.add(img(src: src, alt: alt, title: title));
        } else {
          _appendText(nodes, alt);
        }
        i = nextIdx;
        continue;
      }
    }

    // Link [label](href "title").
    if (ch == '[') {
      final linkParsed = _matchBracketAndParen(input, i);
      if (linkParsed != null) {
        final (labelText, rawTarget, nextIdx) = linkParsed;
        final (href, title) = _splitDestinationAndTitle(rawTarget);
        flush();
        final labelNodes = parseInlineMarkdown(
          labelText,
          allowUnsafeUrls: allowUnsafeUrls,
        );
        if (allowUnsafeUrls || _isSafeMarkdownUrl(href, isImage: false)) {
          final collapsed = _collapseSingleText(labelNodes);
          nodes.add(a(href: href, content: collapsed, title: title));
        } else {
          nodes.addAll(labelNodes);
        }
        i = nextIdx;
        continue;
      }
    }

    // Bold (**...** or __...__).
    if (i + 1 < input.length &&
        ((ch == '*' && input[i + 1] == '*') ||
            (ch == '_' && input[i + 1] == '_'))) {
      final delim = ch * 2;
      if (ch == '_' && i > 0 && _isWordChar(input.codeUnitAt(i - 1))) {
        buf.write(ch);
        i++;
        continue;
      }
      final closeIdx = _findClosingDelim(input, delim, i + 2);
      if (closeIdx != -1) {
        flush();
        final inner = _inlineContent(
          input.substring(i + 2, closeIdx),
          allowUnsafeUrls: allowUnsafeUrls,
        );
        nodes.add(strong(inner));
        i = closeIdx + 2;
        continue;
      }
    }

    // Strikethrough (~~...~~).
    if (ch == '~' && i + 1 < input.length && input[i + 1] == '~') {
      final closeIdx = input.indexOf('~~', i + 2);
      if (closeIdx > i + 2) {
        flush();
        final inner = _inlineContent(
          input.substring(i + 2, closeIdx),
          allowUnsafeUrls: allowUnsafeUrls,
        );
        nodes.add(del(inner));
        i = closeIdx + 2;
        continue;
      }
    }

    // Italic (*...* or _..._).
    if (ch == '*' || ch == '_') {
      final intrawordStart =
          ch == '_' &&
          i > 0 &&
          i + 1 < input.length &&
          _isWordChar(input.codeUnitAt(i - 1)) &&
          _isWordChar(input.codeUnitAt(i + 1));
      if (!intrawordStart &&
          i + 1 < input.length &&
          input[i + 1] != ' ' &&
          input[i + 1] != ch) {
        final closeIdx = _findClosingItalic(input, ch, i + 1);
        if (closeIdx != -1) {
          flush();
          final inner = _inlineContent(
            input.substring(i + 1, closeIdx),
            allowUnsafeUrls: allowUnsafeUrls,
          );
          nodes.add(em(inner));
          i = closeIdx + 1;
          continue;
        }
      }
    }

    buf.write(ch);
    i++;
  }

  flush();
  return nodes;
}

int _findClosingDelim(String input, String delim, int start) {
  var pos = start;
  while (pos < input.length) {
    final idx = input.indexOf(delim, pos);
    if (idx == -1) return -1;
    if (idx > start && input[idx - 1] != r'\' && input[idx - 1] != ' ') {
      if (delim == '__' &&
          idx + 2 < input.length &&
          _isWordChar(input.codeUnitAt(idx + 2))) {
        pos = idx + 1;
        continue;
      }
      return idx;
    }
    pos = idx + 1;
  }
  return -1;
}

int _findClosingItalic(String input, String ch, int start) {
  var pos = start;
  while (pos < input.length) {
    final idx = input.indexOf(ch, pos);
    if (idx == -1) return -1;
    if (input[idx - 1] == r'\' || input[idx - 1] == ' ') {
      pos = idx + 1;
      continue;
    }
    if (idx + 1 < input.length && input[idx + 1] == ch) {
      pos = idx + 2;
      continue;
    }
    if (ch == '_' &&
        idx + 1 < input.length &&
        _isWordChar(input.codeUnitAt(idx + 1))) {
      pos = idx + 1;
      continue;
    }
    return idx;
  }
  return -1;
}

(String, String, int)? _matchBracketAndParen(String input, int openBracketIdx) {
  var depth = 0;
  var closeBracketIdx = -1;
  for (var j = openBracketIdx; j < input.length; j++) {
    if (input[j] == r'\' && j + 1 < input.length) {
      j++;
      continue;
    }
    if (input[j] == '[') depth++;
    if (input[j] == ']') {
      depth--;
      if (depth == 0) {
        closeBracketIdx = j;
        break;
      }
    }
  }
  if (closeBracketIdx == -1 ||
      closeBracketIdx + 1 >= input.length ||
      input[closeBracketIdx + 1] != '(') {
    return null;
  }

  var parenDepth = 0;
  var closeParenIdx = -1;
  var inDoubleQuotes = false;
  var inSingleQuotes = false;
  for (var j = closeBracketIdx + 1; j < input.length; j++) {
    if (input[j] == r'\' && j + 1 < input.length) {
      j++;
      continue;
    }
    if (input[j] == '"' && !inSingleQuotes && j > closeBracketIdx + 1) {
      inDoubleQuotes = !inDoubleQuotes;
      continue;
    }
    if (input[j] == "'" && !inDoubleQuotes && j > closeBracketIdx + 1) {
      inSingleQuotes = !inSingleQuotes;
      continue;
    }
    if (!inDoubleQuotes && !inSingleQuotes) {
      if (input[j] == '(') parenDepth++;
      if (input[j] == ')') {
        parenDepth--;
        if (parenDepth == 0) {
          closeParenIdx = j;
          break;
        }
      }
    }
  }
  if (closeParenIdx == -1) return null;

  final label = input.substring(openBracketIdx + 1, closeBracketIdx);
  final rawTarget = input.substring(closeBracketIdx + 2, closeParenIdx).trim();
  return (label, rawTarget, closeParenIdx + 1);
}

(Map<String, Object?>, String) _extractFrontmatter(String normalized) {
  if (!normalized.startsWith('---\n') && normalized != '---') {
    return (const {}, normalized);
  }
  final lines = normalized.split('\n');
  var endIdx = -1;
  for (var i = 1; i < lines.length; i++) {
    final trimmed = lines[i].trim();
    if (trimmed == '---' || trimmed == '...') {
      endIdx = i;
      break;
    }
  }
  if (endIdx == -1) return (const {}, normalized);

  final yamlLines = lines.sublist(1, endIdx);
  final body = lines
      .sublist(endIdx + 1)
      .join('\n')
      .replaceFirst(RegExp(r'^\n'), '');
  return (_parseSimpleYaml(yamlLines), body);
}

Map<String, Object?> _parseSimpleYaml(List<String> lines) {
  final result = <String, Object?>{};
  var i = 0;
  while (i < lines.length) {
    final raw = lines[i];
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) {
      i++;
      continue;
    }
    final colonIdx = raw.indexOf(':');
    if (colonIdx == -1) {
      i++;
      continue;
    }
    final key = raw.substring(0, colonIdx).trim();
    final rest = raw.substring(colonIdx + 1).trim();
    if (key.isEmpty) {
      i++;
      continue;
    }

    if (rest.isEmpty) {
      // Check for indented block list items (- item)
      final items = <Object?>[];
      i++;
      while (i < lines.length) {
        final sub = lines[i];
        final subTrim = sub.trim();
        if (subTrim.isEmpty || subTrim.startsWith('#')) {
          i++;
          continue;
        }
        if (subTrim.startsWith('- ') || subTrim == '-') {
          final valStr = subTrim == '-' ? '' : subTrim.substring(2).trim();
          items.add(_parseYamlScalar(valStr));
          i++;
        } else {
          break;
        }
      }
      result[key] = items;
      continue;
    }

    result[key] = _parseYamlValue(rest);
    i++;
  }
  return result;
}

Object? _parseYamlValue(String raw) {
  if (raw.startsWith('[') && raw.endsWith(']')) {
    final inner = raw.substring(1, raw.length - 1).trim();
    if (inner.isEmpty) return <Object?>[];
    return inner.split(',').map((s) => _parseYamlScalar(s.trim())).toList();
  }
  return _parseYamlScalar(raw);
}

Object? _parseYamlScalar(String raw) {
  var s = raw.trim();
  if (s.isEmpty || s == 'null' || s == '~') return null;
  if ((s.startsWith('"') && s.endsWith('"') && s.length >= 2) ||
      (s.startsWith("'") && s.endsWith("'") && s.length >= 2)) {
    return s
        .substring(1, s.length - 1)
        .replaceAll(r'\"', '"')
        .replaceAll(r'\n', '\n');
  }
  // Strip trailing inline comment (# ...)
  final commentIdx = s.indexOf(' #');
  if (commentIdx != -1) {
    s = s.substring(0, commentIdx).trim();
  }
  if (s == 'true') return true;
  if (s == 'false') return false;
  final asInt = int.tryParse(s);
  if (asInt != null) return asInt;
  final asDouble = double.tryParse(s);
  if (asDouble != null) return asDouble;
  return s;
}

List<String> _stripMarkdownToWords(String body) {
  // Remove fenced code blocks before counting prose words.
  final withoutFences = body.replaceAll(
    RegExp(r'(```|~~~)[\s\S]*?\1', multiLine: true),
    ' ',
  );
  final clean = _stripMarkdownFormatting(withoutFences)
      .replaceAll(RegExp(r'<!--[\s\S]*?-->'), ' ')
      .replaceAll(RegExp(r'[#>*|\-\[\]()]'), ' ')
      .trim();
  if (clean.isEmpty) return const [];
  return clean.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
}

String? _extractExcerpt(String body) {
  final moreIdx = body.indexOf('<!-- more -->');
  if (moreIdx != -1) {
    final before = _stripMarkdownFormatting(body.substring(0, moreIdx))
        .replaceAll(RegExp(r'^#{1,6}\s+.*$', multiLine: true), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (before.isNotEmpty) return before;
  }
  final lines = body.split('\n');
  final para = <String>[];
  var inFence = false;
  for (final line in lines) {
    final trimmed = line.trim();
    if (_fenceOpenRe.hasMatch(trimmed)) {
      inFence = !inFence;
      continue;
    }
    if (inFence) continue;
    if (trimmed.isEmpty) {
      if (para.isNotEmpty) break;
      continue;
    }
    if (_headingRe.hasMatch(line) ||
        _hrRe.hasMatch(line) ||
        _blockquoteRe.hasMatch(line) ||
        _ulItemIndentRe.hasMatch(line) ||
        _olItemIndentRe.hasMatch(line) ||
        trimmed.startsWith('|')) {
      if (para.isNotEmpty) break;
      continue;
    }
    para.add(trimmed);
  }
  if (para.isEmpty) return null;
  final summary = _stripMarkdownFormatting(para.join(' ')).trim();
  return summary.isEmpty ? null : summary;
}

String _stripMarkdownFormatting(String text) => text
    .replaceAll(RegExp(r'!\[([^\]]*)\]\([^)]*\)'), r'$1')
    .replaceAll(RegExp(r'\[([^\]]*)\]\([^)]*\)'), r'$1')
    .replaceAll(RegExp(r'[`*_~]'), '');

String _slugify(String text) => text
    .toLowerCase()
    .trim()
    .replaceAll(RegExp(r'[^a-z0-9\s-]'), '')
    .replaceAll(RegExp(r'\s+'), '-')
    .replaceAll(RegExp(r'-+'), '-')
    .replaceAll(RegExp(r'^-|-$'), '');
