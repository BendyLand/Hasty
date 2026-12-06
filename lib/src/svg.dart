import 'package:hasty/src/node.dart';
import 'package:hasty/src/style.dart';

String? _svgStyleAttr(Style? style) {
  if (style == null) return null;
  final s = style.inlineStyle;
  return s.isEmpty ? null : s;
}

/// Typed inline `<svg>` vector graphic root element.
///
/// Eliminates the need for unsafe `raw('<svg>...</svg>')` calls when embedding
/// icons, illustrations, and diagrams directly in Dart.
Node svg({
  num? width,
  num? height,
  String? viewBox,
  Color? fill,
  Color? stroke,
  num? strokeWidth,
  String? strokeLinecap,
  String? strokeLinejoin,
  String? id,
  String? classes,
  Style? style,
  String? role,
  bool ariaHidden = false,
  Map<String, String> aria = const {},
  Map<String, String> data = const {},
  List<Node>? children,
}) {
  return Node(
    tag: 'svg',
    attrs: {
      'xmlns': 'http://www.w3.org/2000/svg',
      'width': width != null ? formatCssNumber(width) : null,
      'height': height != null ? formatCssNumber(height) : null,
      'viewBox': viewBox,
      'fill': fill?.toString(),
      'stroke': stroke?.toString(),
      'stroke-width': strokeWidth != null ? formatCssNumber(strokeWidth) : null,
      'stroke-linecap': strokeLinecap,
      'stroke-linejoin': strokeLinejoin,
      'id': id,
      'class': classes,
      'style': _svgStyleAttr(style),
      'role': role,
      if (ariaHidden) 'aria-hidden': 'true',
      for (final e in aria.entries) 'aria-${e.key}': e.value,
      for (final e in data.entries) 'data-${e.key}': e.value,
    },
    children: children,
  );
}

/// Accessible `<title>` element inside an [svg].
Node svgTitle(String titleText, {String? id}) =>
    Node(tag: 'title', content: titleText, attrs: {'id': id});

/// SVG `<path>` element defined by path commands [d].
Node svgPath({
  required String d,
  Color? fill,
  Color? stroke,
  num? strokeWidth,
  String? strokeLinecap,
  String? strokeLinejoin,
  String? fillRule,
  String? clipRule,
  double? opacity,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'path',
    attrs: {
      'd': d,
      'fill': fill?.toString(),
      'stroke': stroke?.toString(),
      'stroke-width': strokeWidth != null ? formatCssNumber(strokeWidth) : null,
      'stroke-linecap': strokeLinecap,
      'stroke-linejoin': strokeLinejoin,
      'fill-rule': fillRule,
      'clip-rule': clipRule,
      'opacity': opacity != null ? formatCssNumber(opacity) : null,
      'id': id,
      'class': classes,
      'style': _svgStyleAttr(style),
    },
  );
}

/// SVG `<circle>` element centered at ([cx], [cy]) with radius [r].
Node circle({
  required num cx,
  required num cy,
  required num r,
  Color? fill,
  Color? stroke,
  num? strokeWidth,
  double? opacity,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'circle',
    attrs: {
      'cx': formatCssNumber(cx),
      'cy': formatCssNumber(cy),
      'r': formatCssNumber(r),
      'fill': fill?.toString(),
      'stroke': stroke?.toString(),
      'stroke-width': strokeWidth != null ? formatCssNumber(strokeWidth) : null,
      'opacity': opacity != null ? formatCssNumber(opacity) : null,
      'id': id,
      'class': classes,
      'style': _svgStyleAttr(style),
    },
  );
}

/// SVG `<rect>` rectangle element.
Node rect({
  num? x,
  num? y,
  required num width,
  required num height,
  num? rx,
  num? ry,
  Color? fill,
  Color? stroke,
  num? strokeWidth,
  double? opacity,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'rect',
    attrs: {
      'x': x != null ? formatCssNumber(x) : null,
      'y': y != null ? formatCssNumber(y) : null,
      'width': formatCssNumber(width),
      'height': formatCssNumber(height),
      'rx': rx != null ? formatCssNumber(rx) : null,
      'ry': ry != null ? formatCssNumber(ry) : null,
      'fill': fill?.toString(),
      'stroke': stroke?.toString(),
      'stroke-width': strokeWidth != null ? formatCssNumber(strokeWidth) : null,
      'opacity': opacity != null ? formatCssNumber(opacity) : null,
      'id': id,
      'class': classes,
      'style': _svgStyleAttr(style),
    },
  );
}

/// SVG `<line>` segment from ([x1], [y1]) to ([x2], [y2]).
Node line({
  required num x1,
  required num y1,
  required num x2,
  required num y2,
  Color? stroke,
  num? strokeWidth,
  String? strokeLinecap,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'line',
    attrs: {
      'x1': formatCssNumber(x1),
      'y1': formatCssNumber(y1),
      'x2': formatCssNumber(x2),
      'y2': formatCssNumber(y2),
      'stroke': stroke?.toString(),
      'stroke-width': strokeWidth != null ? formatCssNumber(strokeWidth) : null,
      'stroke-linecap': strokeLinecap,
      'id': id,
      'class': classes,
      'style': _svgStyleAttr(style),
    },
  );
}

/// SVG `<polyline>` open shape defined by [points].
Node polyline({
  required String points,
  Color? fill,
  Color? stroke,
  num? strokeWidth,
  String? strokeLinecap,
  String? strokeLinejoin,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'polyline',
    attrs: {
      'points': points,
      'fill': fill?.toString(),
      'stroke': stroke?.toString(),
      'stroke-width': strokeWidth != null ? formatCssNumber(strokeWidth) : null,
      'stroke-linecap': strokeLinecap,
      'stroke-linejoin': strokeLinejoin,
      'id': id,
      'class': classes,
      'style': _svgStyleAttr(style),
    },
  );
}

/// SVG `<polygon>` closed shape defined by [points].
Node polygon({
  required String points,
  Color? fill,
  Color? stroke,
  num? strokeWidth,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'polygon',
    attrs: {
      'points': points,
      'fill': fill?.toString(),
      'stroke': stroke?.toString(),
      'stroke-width': strokeWidth != null ? formatCssNumber(strokeWidth) : null,
      'id': id,
      'class': classes,
      'style': _svgStyleAttr(style),
    },
  );
}

/// SVG `<g>` group container for applying shared transforms or styles.
Node g({
  String? transform,
  Color? fill,
  Color? stroke,
  num? strokeWidth,
  double? opacity,
  String? id,
  String? classes,
  Style? style,
  List<Node>? children,
}) {
  return Node(
    tag: 'g',
    attrs: {
      'transform': transform,
      'fill': fill?.toString(),
      'stroke': stroke?.toString(),
      'stroke-width': strokeWidth != null ? formatCssNumber(strokeWidth) : null,
      'opacity': opacity != null ? formatCssNumber(opacity) : null,
      'id': id,
      'class': classes,
      'style': _svgStyleAttr(style),
    },
    children: children,
  );
}

/// SVG `<defs>` container for reusable gradients, symbols, and clip paths.
Node defs({String? id, List<Node>? children}) =>
    Node(tag: 'defs', attrs: {'id': id}, children: children);

/// SVG `<use>` element referencing an [href] (e.g. `'#icon-check'`).
Node svgUse({
  required String href,
  num? x,
  num? y,
  num? width,
  num? height,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'use',
    attrs: {
      'href': href,
      'x': x != null ? formatCssNumber(x) : null,
      'y': y != null ? formatCssNumber(y) : null,
      'width': width != null ? formatCssNumber(width) : null,
      'height': height != null ? formatCssNumber(height) : null,
      'id': id,
      'class': classes,
      'style': _svgStyleAttr(style),
    },
  );
}

/// SVG `<linearGradient>` definition for use inside [defs].
Node linearGradient({
  required String id,
  String? x1,
  String? y1,
  String? x2,
  String? y2,
  List<Node>? children,
}) {
  return Node(
    tag: 'linearGradient',
    attrs: {'id': id, 'x1': x1, 'y1': y1, 'x2': x2, 'y2': y2},
    children: children,
  );
}

/// SVG gradient `<stop>` inside a [linearGradient].
Node stop({required String offset, required Color stopColor, double? opacity}) {
  return Node(
    tag: 'stop',
    attrs: {
      'offset': offset,
      'stop-color': '$stopColor',
      'stop-opacity': opacity != null ? formatCssNumber(opacity) : null,
    },
  );
}
