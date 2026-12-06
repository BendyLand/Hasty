import 'package:hasty/src/node.dart';
import 'package:hasty/src/style.dart';

export 'package:hasty/src/style.dart'
    show MainAxisAlignment, CrossAxisAlignment, FlexDirection;

/// Primary layout axis (`horizontal` or `vertical`).
enum Axis {
  /// Left-to-right horizontal axis.
  horizontal,

  /// Top-to-bottom vertical axis.
  vertical,
}

String? _styleAttr(Style style) {
  final s = style.inlineStyle;
  return s.isEmpty ? null : s;
}

/// Vertical stack of children — maps to a column flexbox `<div>`.
Node vStack({
  List<Node>? children,
  Style? style,
  MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
  CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.stretch,
  String? id,
  String? classes,
}) {
  final base = Style(
    display: Display.flex,
    flexDirection: FlexDirection.column,
    justifyContent: mainAxisAlignment,
    alignItems: crossAxisAlignment,
  );
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(base.merge(style))},
    children: children,
  );
}

/// Horizontal stack of children — maps to a row flexbox `<div>`.
Node hStack({
  List<Node>? children,
  Style? style,
  MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
  CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
  String? id,
  String? classes,
}) {
  final base = Style(
    display: Display.flex,
    flexDirection: FlexDirection.row,
    justifyContent: mainAxisAlignment,
    alignItems: crossAxisAlignment,
  );
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(base.merge(style))},
    children: children,
  );
}

/// Layered stack — children are positioned on top of each other.
/// The container uses `position: relative`; layer children with `Position.absolute`.
Node zStack({List<Node>? children, Style? style, String? id, String? classes}) {
  const base = Style(position: Position.relative);
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(base.merge(style))},
    children: children,
  );
}

/// CSS Grid container.
///
/// Provide [columns] for a fixed column count (e.g. `columns: 3`), or
/// [minChildWidth] for an auto-responsive grid (`repeat(auto-fit, minmax(..., 1fr))`)
/// that wraps columns automatically without media queries.
Node grid({
  int? columns,
  num? minChildWidth,
  Object? gap,
  Object? rowGap,
  Object? columnGap,
  CrossAxisAlignment? alignItems,
  List<Node>? children,
  Style? style,
  String? id,
  String? classes,
}) {
  final templateCols = minChildWidth != null
      ? 'repeat(auto-fit, minmax(${formatCssNumber(minChildWidth)}px, 1fr))'
      : (columns != null ? 'repeat($columns, minmax(0, 1fr))' : null);
  final base = Style(
    display: Display.grid,
    gridTemplateColumns: templateCols,
    gap: gap,
    rowGap: rowGap,
    columnGap: columnGap,
    alignItems: alignItems,
  );
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(base.merge(style))},
    children: children,
  );
}

/// Wrapping horizontal flex layout (like Flutter's `Wrap`).
/// Automatically wraps children onto additional lines when space runs out.
Node wrap({
  List<Node>? children,
  Object? gap,
  Object? rowGap,
  Object? columnGap,
  MainAxisAlignment alignment = MainAxisAlignment.start,
  CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
  Style? style,
  String? id,
  String? classes,
}) {
  final base = Style(
    display: Display.flex,
    flexDirection: FlexDirection.row,
    flexWrap: FlexWrap.wrap,
    justifyContent: alignment,
    alignItems: crossAxisAlignment,
    gap: gap,
    rowGap: rowGap,
    columnGap: columnGap,
  );
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(base.merge(style))},
    children: children,
  );
}

/// Horizontally centered page/section container with a configurable [maxWidth].
Node container({
  List<Node>? children,
  Node? child,
  Object maxWidth = 960,
  Object? padding,
  Style? style,
  String? id,
  String? classes,
}) {
  final base = Style(
    width: CssSize.full,
    maxWidth: maxWidth,
    boxSizing: BoxSizing.borderBox,
    paddingLeft: padding,
    paddingRight: padding,
    marginLeft: CssSize.auto,
    marginRight: CssSize.auto,
  );
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(base.merge(style))},
    children: children ?? (child != null ? [child] : null),
  );
}

/// Wraps a [child] so it expands proportionally inside an [hStack] or [vStack].
Node expanded({
  required Node child,
  int flex = 1,
  Style? style,
  String? id,
  String? classes,
}) {
  final base = Style(flex: '$flex', minWidth: 0);
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(base.merge(style))},
    children: [child],
  );
}

/// Flexible spacer that expands to fill available space in a flex container,
/// or occupies a fixed [size] when [size] is provided.
Node spacer({Object? size, int flex = 1}) {
  if (size != null) {
    final s = Style(width: size, height: size, flexShrink: 0);
    return Node(tag: 'div', attrs: {'style': s.inlineStyle});
  }
  final s = Style(flex: '$flex');
  return Node(tag: 'div', attrs: {'style': s.inlineStyle});
}

/// Wraps a single [child] with configurable padding.
Node padding({
  required Node child,
  Object? all,
  Object? horizontal,
  Object? vertical,
  Object? top,
  Object? right,
  Object? bottom,
  Object? left,
  String? id,
  String? classes,
}) {
  final s = all != null
      ? Style(padding: all)
      : Style(
          paddingTop: top ?? vertical,
          paddingRight: right ?? horizontal,
          paddingBottom: bottom ?? vertical,
          paddingLeft: left ?? horizontal,
        );
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(s)},
    children: [child],
  );
}

/// Centers a [child] both horizontally and vertically using flexbox.
Node center({required Node child, Style? style, String? id, String? classes}) {
  const base = Style(
    display: Display.flex,
    justifyContent: MainAxisAlignment.center,
    alignItems: CrossAxisAlignment.center,
  );
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(base.merge(style))},
    children: [child],
  );
}

/// Constrains [child] to an intrinsic CSS [ratio] (e.g. `16 / 9` or `'16 / 9'`).
Node aspectRatio({
  required Object ratio,
  required Node child,
  Style? style,
  String? id,
  String? classes,
}) {
  final ratioStr = ratio is num ? formatCssNumber(ratio) : ratio.toString();
  final base = Style(aspectRatio: ratioStr, overflow: 'hidden');
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(base.merge(style))},
    children: [child],
  );
}

/// Wraps [child] in a `position: sticky` container pinned at [top].
Node sticky({
  required Node child,
  Object top = 0,
  int zIndex = 10,
  Style? style,
  String? id,
  String? classes,
}) {
  final base = Style(position: Position.sticky, top: top, zIndex: zIndex);
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(base.merge(style))},
    children: [child],
  );
}

/// Visual horizontal or vertical separator (inspired by SwiftUI's `Divider`).
Node divider({
  Axis axis = Axis.horizontal,
  Color color = Colors.lightGray,
  num thickness = 1,
  Object? spacing,
  Style? style,
  String? classes,
}) {
  final base = axis == Axis.horizontal
      ? Style(
          width: CssSize.full,
          borderTop: '${formatCssNumber(thickness)}px solid $color',
          marginTop: spacing,
          marginBottom: spacing,
        )
      : Style(
          width: thickness,
          backgroundColor: color,
          alignSelf: AlignSelf.stretch,
          marginLeft: spacing,
          marginRight: spacing,
        );
  return Node(
    tag: 'div',
    attrs: {
      'role': 'separator',
      'class': classes,
      'style': _styleAttr(base.merge(style)),
    },
  );
}

/// Groups multiple [children] without emitting a wrapper HTML tag
/// (like SwiftUI's `Group` or React's `Fragment`).
Node fragment(List<Node> children) => Node.fragment(children);
