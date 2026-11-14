import 'package:hasty/src/style.dart';

/// A single CSS rule binding a [selector] (e.g. `.btn:hover`, `body`, `a`)
/// to a typed [Style] and/or custom [declarations].
class CssRule {
  final String selector;
  final Style? style;
  final Map<String, String> declarations;

  const CssRule(this.selector, [this.style, this.declarations = const {}]);

  Map<String, String> get _mergedDeclarations => {
    if (style != null) ...style!.toMap(),
    ...declarations,
  };
}

/// A responsive or preference `@media` query block containing [CssRule]s.
class MediaQuery {
  final double? minWidth;
  final double? maxWidth;
  final String? prefersColorScheme;
  final String? condition;
  final List<CssRule> rules;

  const MediaQuery({
    this.minWidth,
    this.maxWidth,
    this.prefersColorScheme,
    this.condition,
    required this.rules,
  });

  String get mediaCondition {
    final parts = <String>[
      if (minWidth != null) '(min-width: ${_fmtPx(minWidth!)})',
      if (maxWidth != null) '(max-width: ${_fmtPx(maxWidth!)})',
      if (prefersColorScheme != null)
        '(prefers-color-scheme: $prefersColorScheme)',
      if (condition != null && condition!.isNotEmpty) condition!,
    ];
    return parts.isEmpty ? 'all' : parts.join(' and ');
  }

  static String _fmtPx(double px) =>
      px == px.truncateToDouble() ? '${px.toInt()}px' : '${px}px';
}

/// A composable stylesheet that renders `:root` variables, optional resets,
/// [CssRule]s, and [MediaQuery] blocks into formatted or minified CSS.
class StyleSheet {
  final Map<String, String> variables;
  final bool includeReset;
  final List<CssRule> rules;
  final List<MediaQuery> mediaQueries;
  final String? rawCss;

  const StyleSheet({
    this.variables = const {},
    this.includeReset = false,
    this.rules = const [],
    this.mediaQueries = const [],
    this.rawCss,
  });

  /// Combines [other] into a new [StyleSheet].
  StyleSheet merge(StyleSheet other) {
    return StyleSheet(
      variables: {...variables, ...other.variables},
      includeReset: includeReset || other.includeReset,
      rules: [...rules, ...other.rules],
      mediaQueries: [...mediaQueries, ...other.mediaQueries],
      rawCss: [
        if (rawCss != null && rawCss!.isNotEmpty) rawCss!,
        if (other.rawCss != null && other.rawCss!.isNotEmpty) other.rawCss!,
      ].join('\n'),
    );
  }

  /// Renders the stylesheet to a CSS string.
  String render({bool minify = false}) {
    final blocks = <String>[];

    if (includeReset) {
      blocks.add(
        minify
            ? '*,*::before,*::after{box-sizing:border-box;margin:0;padding:0}'
            : '*, *::before, *::after {\n  box-sizing: border-box;\n  margin: 0;\n  padding: 0;\n}',
      );
    }

    if (variables.isNotEmpty) {
      final entries = variables.entries.map((e) {
        final name = e.key.startsWith('--') ? e.key : '--${e.key}';
        return MapEntry(name, e.value);
      });
      if (minify) {
        final body = entries.map((e) => '${e.key}:${e.value}').join(';');
        blocks.add(':root{$body}');
      } else {
        final body = entries.map((e) => '  ${e.key}: ${e.value};').join('\n');
        blocks.add(':root {\n$body\n}');
      }
    }

    for (final rule in rules) {
      final rendered = _renderRule(rule, indent: '', minify: minify);
      if (rendered != null) blocks.add(rendered);
    }

    for (final mq in mediaQueries) {
      final renderedRules = mq.rules
          .map((r) => _renderRule(r, indent: '  ', minify: minify))
          .whereType<String>()
          .toList();
      if (renderedRules.isEmpty) continue;
      if (minify) {
        blocks.add('@media ${mq.mediaCondition}{${renderedRules.join()}}');
      } else {
        blocks.add(
          '@media ${mq.mediaCondition} {\n${renderedRules.join('\n')}\n}',
        );
      }
    }

    if (rawCss != null && rawCss!.trim().isNotEmpty) {
      blocks.add(rawCss!.trim());
    }

    return blocks.join(minify ? '' : '\n\n');
  }

  String? _renderRule(
    CssRule rule, {
    required String indent,
    required bool minify,
  }) {
    final decls = rule._mergedDeclarations;
    if (decls.isEmpty) return null;
    if (minify) {
      final body = decls.entries.map((e) => '${e.key}:${e.value}').join(';');
      return '${rule.selector}{$body}';
    }
    final body = decls.entries
        .map((e) => '$indent  ${e.key}: ${e.value};')
        .join('\n');
    return '$indent${rule.selector} {\n$body\n$indent}';
  }
}
