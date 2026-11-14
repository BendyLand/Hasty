import 'package:hasty/src/node.dart';
import 'package:hasty/src/style.dart';
import 'package:hasty/src/tags.dart';

final _headingRe = RegExp(r'^(#{1,6})\s+(.+?)\s*#*\s*$');
final _fenceOpenRe = RegExp(r'^(`{3,}|~{3,})\s*([^\s`~]*)\s*$');
final _hrRe = RegExp(r'^\s*(?:(-\s*){3,}|(\*\s*){3,}|(_\s*){3,})\s*$');
final _ulItemRe = RegExp(r'^\s*[-*+]\s+(.*)$');
final _olItemRe = RegExp(r'^\s*(\d+)\.\s+(.*)$');
final _blockquoteRe = RegExp(r'^\s*>\s?(.*)$');

/// Converts a Markdown [source] document into a container [Node] (`<div>` or `<article>`).
///
/// All text and attribute values are rendered through Hasty's typed [Node] tree,
/// meaning raw HTML in untrusted Markdown is escaped automatically.
Node markdown(
  String source, {
  String tag = 'div',
  String? id,
  String? classes,
  Style? style,
  bool headingIds = true,
}) {
  final children = parseMarkdownNodes(source, headingIds: headingIds);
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
List<Node> parseMarkdownNodes(String source, {bool headingIds = true}) {
  final slugCounts = <String, int>{};
  return _parseBlocks(
    source.replaceAll('\r\n', '\n').split('\n'),
    headingIds: headingIds,
    slugCounts: slugCounts,
  );
}

List<Node> _parseBlocks(
  List<String> lines, {
  required bool headingIds,
  required Map<String, int> slugCounts,
}) {
  final nodes = <Node>[];
  var i = 0;

  while (i < lines.length) {
    final line = lines[i];

    // Skip blank lines.
    if (line.trim().isEmpty) {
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
      final inlineContent = _inlineContent(rawHeading);
      String? slug;
      if (headingIds) {
        final baseSlug = _slugify(_stripMarkdownFormatting(rawHeading));
        if (baseSlug.isNotEmpty) {
          final count = (slugCounts[baseSlug] ?? 0) + 1;
          slugCounts[baseSlug] = count;
          slug = count == 1 ? baseSlug : '$baseSlug-$count';
        }
      }
      nodes.add(switch (level) {
        1 => h1(inlineContent, id: slug),
        2 => h2(inlineContent, id: slug),
        3 => h3(inlineContent, id: slug),
        4 => h4(inlineContent, id: slug),
        5 => h5(inlineContent, id: slug),
        _ => h6(inlineContent, id: slug),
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

    // Blockquote (> ...).
    if (_blockquoteRe.hasMatch(line)) {
      final quoteLines = <String>[];
      while (i < lines.length && _blockquoteRe.hasMatch(lines[i])) {
        quoteLines.add(_blockquoteRe.firstMatch(lines[i])!.group(1)!);
        i++;
      }
      final inner = _parseBlocks(
        quoteLines,
        headingIds: headingIds,
        slugCounts: slugCounts,
      );
      nodes.add(blockquote(inner));
      continue;
    }

    // Unordered list (- / * / +).
    if (_ulItemRe.hasMatch(line)) {
      final items = <Node>[];
      while (i < lines.length) {
        final m = _ulItemRe.firstMatch(lines[i]);
        if (m == null || _hrRe.hasMatch(lines[i])) break;
        final itemText = StringBuffer(m.group(1)!);
        i++;
        while (i < lines.length &&
            lines[i].trim().isNotEmpty &&
            (lines[i].startsWith('  ') || lines[i].startsWith('\t')) &&
            !_ulItemRe.hasMatch(lines[i]) &&
            !_olItemRe.hasMatch(lines[i])) {
          itemText.write(' ${lines[i].trim()}');
          i++;
        }
        items.add(li(_inlineContent(itemText.toString())));
      }
      nodes.add(ul(children: items));
      continue;
    }

    // Ordered list (1. ...).
    final firstOl = _olItemRe.firstMatch(line);
    if (firstOl != null) {
      final startNum = int.tryParse(firstOl.group(1)!);
      final items = <Node>[];
      while (i < lines.length) {
        final m = _olItemRe.firstMatch(lines[i]);
        if (m == null) break;
        final itemText = StringBuffer(m.group(2)!);
        i++;
        while (i < lines.length &&
            lines[i].trim().isNotEmpty &&
            (lines[i].startsWith('  ') || lines[i].startsWith('\t')) &&
            !_ulItemRe.hasMatch(lines[i]) &&
            !_olItemRe.hasMatch(lines[i])) {
          itemText.write(' ${lines[i].trim()}');
          i++;
        }
        items.add(li(_inlineContent(itemText.toString())));
      }
      nodes.add(
        ol(
          start: (startNum != null && startNum != 1) ? startNum : null,
          children: items,
        ),
      );
      continue;
    }

    // Paragraph (consume consecutive non-special, non-blank lines).
    final paraLines = <String>[];
    while (i < lines.length) {
      final cur = lines[i];
      if (cur.trim().isEmpty ||
          _fenceOpenRe.hasMatch(cur.trimLeft()) ||
          _headingRe.hasMatch(cur) ||
          _hrRe.hasMatch(cur) ||
          _blockquoteRe.hasMatch(cur) ||
          _ulItemRe.hasMatch(cur) ||
          _olItemRe.hasMatch(cur)) {
        break;
      }
      paraLines.add(cur);
      i++;
    }
    nodes.add(p(_parseParagraphLines(paraLines)));
  }

  return nodes;
}

Object _parseParagraphLines(List<String> lines) {
  if (lines.length == 1) {
    return _inlineContent(lines.first.trim());
  }
  final out = <Node>[];
  for (var idx = 0; idx < lines.length; idx++) {
    final rawLine = lines[idx];
    final hardBreak = rawLine.endsWith('  ') || rawLine.endsWith(r'\');
    final cleaned = rawLine.endsWith(r'\')
        ? rawLine.substring(0, rawLine.length - 1).trim()
        : rawLine.trim();
    out.addAll(parseInlineMarkdown(cleaned));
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

Object _inlineContent(String input) =>
    _collapseSingleText(parseInlineMarkdown(input));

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

/// Parses inline Markdown formatting (`**bold**`, `*italic*`, `_italic_`,
/// `` `code` ``, `~~del~~`, `[links](url)`, and `![images](src)`) into [Node]s.
List<Node> parseInlineMarkdown(String input) {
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
      const escapable = r'\`*_{}[]()#+-.!~';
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

    // Image ![alt](src).
    if (ch == '!' && i + 1 < input.length && input[i + 1] == '[') {
      final linkParsed = _matchBracketAndParen(input, i + 1);
      if (linkParsed != null) {
        final (alt, src, nextIdx) = linkParsed;
        flush();
        nodes.add(img(src: src, alt: alt));
        i = nextIdx;
        continue;
      }
    }

    // Link [label](href).
    if (ch == '[') {
      final linkParsed = _matchBracketAndParen(input, i);
      if (linkParsed != null) {
        final (labelText, href, nextIdx) = linkParsed;
        flush();
        final labelContent = _inlineContent(labelText);
        if (labelContent is String) {
          nodes.add(a(href: href, content: labelContent));
        } else if (labelContent is List<Node>) {
          nodes.add(a(href: href, children: labelContent));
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
        final inner = _inlineContent(input.substring(i + 2, closeIdx));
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
        final inner = _inlineContent(input.substring(i + 2, closeIdx));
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
          final inner = _inlineContent(input.substring(i + 1, closeIdx));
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
    // Skip double delimiters (** or __) inside single emphasis search.
    if (idx + 1 < input.length && input[idx + 1] == ch) {
      pos = idx + 2;
      continue;
    }
    // Avoid closing `_` inside snake_case identifiers.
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
  for (var j = closeBracketIdx + 1; j < input.length; j++) {
    if (input[j] == r'\' && j + 1 < input.length) {
      j++;
      continue;
    }
    if (input[j] == '(') parenDepth++;
    if (input[j] == ')') {
      parenDepth--;
      if (parenDepth == 0) {
        closeParenIdx = j;
        break;
      }
    }
  }
  if (closeParenIdx == -1) return null;

  final label = input.substring(openBracketIdx + 1, closeBracketIdx);
  final rawTarget = input.substring(closeBracketIdx + 2, closeParenIdx).trim();
  return (label, rawTarget, closeParenIdx + 1);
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
