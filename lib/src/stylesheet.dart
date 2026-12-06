import 'package:hasty/src/style.dart';

/// A single CSS rule binding a [selector] (e.g. `.btn:hover`, `body`, `a`)
/// to a typed [Style] and/or custom [declarations].
class CssRule {
  /// CSS selector string (e.g. `'.card:hover'`, `'h1, h2'`).
  final String selector;

  /// Optional typed [Style] declarations.
  final Style? style;

  /// Additional raw CSS property-value declarations.
  final Map<String, String> declarations;

  /// Creates a [CssRule] targeting [selector].
  const CssRule(this.selector, [this.style, this.declarations = const {}]);

  Map<String, String> get _mergedDeclarations => {
    if (style != null) ...style!.toMap(),
    ...declarations,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! CssRule || other.selector != selector) return false;
    final a = _mergedDeclarations;
    final b = other._mergedDeclarations;
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    selector,
    Object.hashAll(
      _mergedDeclarations.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

/// A responsive or preference `@media` query block containing [CssRule]s.
class MediaQuery {
  /// Optional `(min-width: <px>)` breakpoint.
  final double? minWidth;

  /// Optional `(max-width: <px>)` breakpoint.
  final double? maxWidth;

  /// Optional `(prefers-color-scheme: <scheme>)` preference (`'dark'` or `'light'`).
  final String? prefersColorScheme;

  /// Optional custom media query condition expression.
  final String? condition;

  /// Rules active inside this `@media` query.
  final List<CssRule> rules;

  /// Creates a [MediaQuery] block.
  const MediaQuery({
    this.minWidth,
    this.maxWidth,
    this.prefersColorScheme,
    this.condition,
    required this.rules,
  });

  /// Combined CSS `@media` condition string.
  String get mediaCondition {
    final parts = <String>[
      if (minWidth != null) '(min-width: ${formatCssNumber(minWidth!)}px)',
      if (maxWidth != null) '(max-width: ${formatCssNumber(maxWidth!)}px)',
      if (prefersColorScheme != null)
        '(prefers-color-scheme: $prefersColorScheme)',
      if (condition != null && condition!.isNotEmpty) condition!,
    ];
    return parts.isEmpty ? 'all' : parts.join(' and ');
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! MediaQuery) return false;
    if (other.mediaCondition != mediaCondition ||
        other.rules.length != rules.length) {
      return false;
    }
    for (var i = 0; i < rules.length; i++) {
      if (rules[i] != other.rules[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(mediaCondition, Object.hashAll(rules));
}

/// A `@keyframes` CSS animation definition mapping stop selectors (e.g.
/// `'from'`/`'to'` or `'0%'`/`'100%'`) to [Style] declarations.
class Keyframes {
  /// Animation identifier referenced by `Style(animation: ...)`.
  final String name;

  /// Keyframe stop selectors mapped to [Style] declarations.
  final Map<String, Style> stops;

  /// Creates a `@keyframes` animation block.
  const Keyframes(this.name, this.stops);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Keyframes ||
        other.name != name ||
        other.stops.length != stops.length) {
      return false;
    }
    for (final entry in stops.entries) {
      if (other.stops[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
    name,
    Object.hashAll(stops.entries.map((e) => Object.hash(e.key, e.value))),
  );
}

/// A `@font-face` CSS declaration for loading custom web fonts.
class FontFace {
  /// Font family name (e.g. `'Inter'`).
  final String family;

  /// CSS `src` descriptor (e.g. `url('/fonts/inter.woff2') format('woff2')`).
  final String src;

  /// Optional `font-weight` descriptor.
  final FontWeight? weight;

  /// Optional `font-style` descriptor.
  final FontStyle? style;

  /// `font-display` descriptor (defaults to `'swap'`).
  final String display;

  /// Optional `unicode-range` descriptor.
  final String? unicodeRange;

  /// Creates a `@font-face` rule.
  const FontFace({
    required this.family,
    required this.src,
    this.weight,
    this.style,
    this.display = 'swap',
    this.unicodeRange,
  });

  @override
  bool operator ==(Object other) =>
      other is FontFace &&
      other.family == family &&
      other.src == src &&
      other.weight == weight &&
      other.style == style &&
      other.display == display &&
      other.unicodeRange == unicodeRange;

  @override
  int get hashCode =>
      Object.hash(family, src, weight, style, display, unicodeRange);
}

/// A composable stylesheet that renders `:root` variables, dark-mode theme
/// variables, optional resets, `@font-face`, `@keyframes`, [CssRule]s, and
/// [MediaQuery] blocks into formatted or minified CSS.
class StyleSheet {
  /// Light/default `:root` CSS custom properties.
  final Map<String, String> variables;

  /// Dark-mode CSS custom properties emitted inside
  /// `@media (prefers-color-scheme: dark)` and optionally `[data-theme="dark"]`.
  final Map<String, String> darkVariables;

  /// Whether [darkVariables] also emit a `[data-theme="dark"]` selector rule
  /// alongside `@media (prefers-color-scheme: dark)` for manual theme toggles.
  final bool includeDataThemeSelector;

  /// Whether to prepend a box-sizing, margin, and padding CSS reset.
  final bool includeReset;

  /// `@font-face` declarations emitted near the top of the stylesheet.
  final List<FontFace> fontFaces;

  /// `@keyframes` animation blocks.
  final List<Keyframes> keyframes;

  /// Top-level selector rules.
  final List<CssRule> rules;

  /// `@media` query blocks.
  final List<MediaQuery> mediaQueries;

  /// Optional trailing raw CSS snippet.
  final String? rawCss;

  /// Creates a composable [StyleSheet].
  const StyleSheet({
    this.variables = const {},
    this.darkVariables = const {},
    this.includeDataThemeSelector = true,
    this.includeReset = false,
    this.fontFaces = const [],
    this.keyframes = const [],
    this.rules = const [],
    this.mediaQueries = const [],
    this.rawCss,
  });

  /// Combines [other] into a new [StyleSheet].
  StyleSheet merge(StyleSheet other) {
    final combinedRaw = [
      if (rawCss != null && rawCss!.isNotEmpty) rawCss!,
      if (other.rawCss != null && other.rawCss!.isNotEmpty) other.rawCss!,
    ].join('\n');
    return StyleSheet(
      variables: {...variables, ...other.variables},
      darkVariables: {...darkVariables, ...other.darkVariables},
      includeDataThemeSelector:
          includeDataThemeSelector && other.includeDataThemeSelector,
      includeReset: includeReset || other.includeReset,
      fontFaces: [...fontFaces, ...other.fontFaces],
      keyframes: [...keyframes, ...other.keyframes],
      rules: [...rules, ...other.rules],
      mediaQueries: [...mediaQueries, ...other.mediaQueries],
      rawCss: combinedRaw.isEmpty ? null : combinedRaw,
    );
  }

  /// Shorthand operator for [merge].
  StyleSheet operator +(StyleSheet other) => merge(other);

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

    for (final font in fontFaces) {
      blocks.add(_renderFontFace(font, minify: minify));
    }

    if (variables.isNotEmpty) {
      blocks.add(
        _renderVarBlock(':root', variables, indent: '', minify: minify),
      );
    }

    if (darkVariables.isNotEmpty) {
      final rootSelector = includeDataThemeSelector
          ? ':root:not([data-theme="light"])'
          : ':root';
      if (minify) {
        final inner = _renderVarBlock(
          rootSelector,
          darkVariables,
          indent: '',
          minify: true,
        );
        blocks.add('@media (prefers-color-scheme: dark){$inner}');
      } else {
        final inner = _renderVarBlock(
          rootSelector,
          darkVariables,
          indent: '  ',
          minify: false,
        );
        blocks.add('@media (prefers-color-scheme: dark) {\n$inner\n}');
      }
      if (includeDataThemeSelector) {
        blocks.add(
          _renderVarBlock(
            '[data-theme="dark"]',
            darkVariables,
            indent: '',
            minify: minify,
          ),
        );
      }
    }

    for (final kf in keyframes) {
      final rendered = _renderKeyframes(kf, minify: minify);
      if (rendered != null) blocks.add(rendered);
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

  String _renderVarBlock(
    String selector,
    Map<String, String> vars, {
    required String indent,
    required bool minify,
  }) {
    final entries = vars.entries.map((e) {
      final name = e.key.startsWith('--') ? e.key : '--${e.key}';
      return MapEntry(name, e.value);
    });
    if (minify) {
      final body = entries.map((e) => '${e.key}:${e.value}').join(';');
      return '$selector{$body}';
    }
    final body = entries
        .map((e) => '$indent  ${e.key}: ${e.value};')
        .join('\n');
    return '$indent$selector {\n$body\n$indent}';
  }

  String _renderFontFace(FontFace font, {required bool minify}) {
    final decls = <String, String>{
      'font-family': "'${font.family}'",
      'src': font.src,
      if (font.weight != null) 'font-weight': '${font.weight}',
      if (font.style != null) 'font-style': font.style!.name,
      'font-display': font.display,
      if (font.unicodeRange != null) 'unicode-range': font.unicodeRange!,
    };
    if (minify) {
      final body = decls.entries.map((e) => '${e.key}:${e.value}').join(';');
      return '@font-face{$body}';
    }
    final body = decls.entries.map((e) => '  ${e.key}: ${e.value};').join('\n');
    return '@font-face {\n$body\n}';
  }

  String? _renderKeyframes(Keyframes kf, {required bool minify}) {
    final stops = <String>[];
    for (final entry in kf.stops.entries) {
      final rendered = _renderRule(
        CssRule(entry.key, entry.value),
        indent: '  ',
        minify: minify,
      );
      if (rendered != null) stops.add(rendered);
    }
    if (stops.isEmpty) return null;
    if (minify) {
      return '@keyframes ${kf.name}{${stops.join()}}';
    }
    return '@keyframes ${kf.name} {\n${stops.join('\n')}\n}';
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

  @override
  bool operator ==(Object other) =>
      other is StyleSheet && other.render() == render();

  @override
  int get hashCode => render().hashCode;
}
