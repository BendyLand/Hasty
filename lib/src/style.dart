class Color {
  final String value;

  const Color._(this.value);
  const Color.hex(String hex) : value = hex;
  const Color.rgb(int r, int g, int b) : value = 'rgb($r, $g, $b)';
  const Color.rgba(int r, int g, int b, double a)
    : value = 'rgba($r, $g, $b, $a)';
  const Color.hsl(int h, int s, int l) : value = 'hsl($h, $s%, $l%)';
  const Color.hsla(int h, int s, int l, double a)
    : value = 'hsla($h, $s%, $l%, $a)';

  /// References a CSS custom property (e.g. `Color.cssVar('accent')` → `var(--accent)`).
  factory Color.cssVar(String name) {
    final normalized = name.startsWith('--') ? name : '--$name';
    return Color._('var($normalized)');
  }

  /// Returns a new [Color] with the given [opacity] (clamped to `0.0`–`1.0`).
  Color withOpacity(double opacity) {
    final a = opacity.clamp(0.0, 1.0);
    final v = value.trim();
    if (v.startsWith('#')) {
      final hex = v.substring(1);
      if (hex.length == 6) {
        final r = int.tryParse(hex.substring(0, 2), radix: 16);
        final g = int.tryParse(hex.substring(2, 4), radix: 16);
        final b = int.tryParse(hex.substring(4, 6), radix: 16);
        if (r != null && g != null && b != null) {
          return Color.rgba(r, g, b, a);
        }
      } else if (hex.length == 3) {
        final r = int.tryParse('${hex[0]}${hex[0]}', radix: 16);
        final g = int.tryParse('${hex[1]}${hex[1]}', radix: 16);
        final b = int.tryParse('${hex[2]}${hex[2]}', radix: 16);
        if (r != null && g != null && b != null) {
          return Color.rgba(r, g, b, a);
        }
      }
    }
    final rgbMatch = RegExp(
      r'^rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)',
    ).firstMatch(v);
    if (rgbMatch != null) {
      return Color.rgba(
        int.parse(rgbMatch.group(1)!),
        int.parse(rgbMatch.group(2)!),
        int.parse(rgbMatch.group(3)!),
        a,
      );
    }
    if (v == 'transparent') return const Color.rgba(0, 0, 0, 0);
    final pct = (a * 100).round();
    return Color._('color-mix(in srgb, $v $pct%, transparent)');
  }

  @override
  String toString() => value;

  @override
  bool operator ==(Object other) => other is Color && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

abstract final class Colors {
  static const black = Color.hex('#000000');
  static const white = Color.hex('#ffffff');
  static const offWhite = Color.hex('#f8fafc');
  static const red = Color.hex('#ef4444');
  static const rose = Color.hex('#f43f5e');
  static const orange = Color.hex('#f97316');
  static const amber = Color.hex('#f59e0b');
  static const yellow = Color.hex('#eab308');
  static const green = Color.hex('#22c55e');
  static const emerald = Color.hex('#10b981');
  static const teal = Color.hex('#14b8a6');
  static const cyan = Color.hex('#06b6d4');
  static const blue = Color.hex('#3b82f6');
  static const indigo = Color.hex('#6366f1');
  static const purple = Color.hex('#a855f7');
  static const pink = Color.hex('#ec4899');
  static const gray = Color.hex('#6b7280');
  static const lightGray = Color.hex('#d1d5db');
  static const darkGray = Color.hex('#374151');
  static const slate = Color.hex('#1e293b');
  static const transparent = Color.hex('transparent');
}

/// Ready-made CSS `box-shadow` presets for elevation without raw CSS strings.
abstract final class Shadows {
  static const none = 'none';
  static const sm = '0 1px 2px 0 rgba(0, 0, 0, 0.05)';
  static const md =
      '0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -2px rgba(0, 0, 0, 0.1)';
  static const lg =
      '0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -4px rgba(0, 0, 0, 0.1)';
  static const xl =
      '0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.1)';
  static const inner = 'inset 0 2px 4px 0 rgba(0, 0, 0, 0.05)';
}

final class FontWeight {
  final String _value;
  const FontWeight._(this._value);

  static const thin = FontWeight._('100');
  static const light = FontWeight._('300');
  static const normal = FontWeight._('400');
  static const medium = FontWeight._('500');
  static const semibold = FontWeight._('600');
  static const bold = FontWeight._('700');
  static const extrabold = FontWeight._('800');

  @override
  String toString() => _value;
}

enum FontStyle { normal, italic, oblique }

enum TextAlign { left, right, center, justify }

enum TextDecoration { none, underline, lineThrough, overline }

enum TextTransform { none, uppercase, lowercase, capitalize }

enum WhiteSpace { normal, nowrap, pre, preWrap, preLine }

enum Position { static_, relative, absolute, fixed, sticky }

enum Display {
  block,
  inline,
  inlineBlock,
  flex,
  inlineFlex,
  grid,
  inlineGrid,
  none,
}

enum Float { none, left, right }

enum FlexDirection { row, column, rowReverse, columnReverse }

enum FlexWrap { nowrap, wrap, wrapReverse }

/// Maps Flutter-like main-axis alignment names to CSS `justify-content` values.
enum MainAxisAlignment {
  start,
  end,
  center,
  spaceBetween,
  spaceAround,
  spaceEvenly,
}

/// Maps Flutter-like cross-axis alignment names to CSS `align-items` values.
enum CrossAxisAlignment { start, end, center, stretch, baseline }

enum AlignSelf { auto, start, end, center, stretch, baseline }

enum Cursor {
  auto,
  default_,
  pointer,
  text,
  wait,
  help,
  notAllowed,
  grab,
  grabbing,
  move,
  crosshair,
}

enum BorderStyle { none, solid, dashed, dotted, double_ }

enum BoxSizing { contentBox, borderBox }

enum ObjectFit { fill, contain, cover, none, scaleDown }

class Style {
  final Color? color;
  final Color? backgroundColor;
  final String? background;
  final double? padding;
  final double? paddingTop;
  final double? paddingRight;
  final double? paddingBottom;
  final double? paddingLeft;
  final double? margin;
  final double? marginTop;
  final double? marginRight;
  final double? marginBottom;
  final double? marginLeft;
  final double? fontSize;
  final FontWeight? fontWeight;
  final FontStyle? fontStyle;
  final String? fontFamily;
  final double? lineHeight;
  final double? letterSpacing;
  final double? width;
  final double? height;
  final double? maxWidth;
  final double? maxHeight;
  final double? minWidth;
  final double? minHeight;
  final double? borderRadius;
  final String? border;
  final Color? borderColor;
  final double? borderWidth;
  final BorderStyle? borderStyle;
  final String? borderTop;
  final String? borderRight;
  final String? borderBottom;
  final String? borderLeft;
  final String? boxShadow;
  final TextAlign? textAlign;
  final TextDecoration? textDecoration;
  final TextTransform? textTransform;
  final WhiteSpace? whiteSpace;
  final double? opacity;
  final String? overflow;
  final String? overflowX;
  final String? overflowY;
  final double? gap;
  final double? rowGap;
  final double? columnGap;
  final Position? position;
  final double? top;
  final double? right;
  final double? bottom;
  final double? left;
  final int? zIndex;
  final Display? display;
  final Float? float;
  final FlexDirection? flexDirection;
  final FlexWrap? flexWrap;
  final MainAxisAlignment? justifyContent;
  final CrossAxisAlignment? alignItems;
  final AlignSelf? alignSelf;
  final Cursor? cursor;
  final BoxSizing? boxSizing;
  final ObjectFit? objectFit;
  final String? transition;
  final String? transform;
  final String? flex;
  final num? flexGrow;
  final num? flexShrink;
  final String? gridTemplateColumns;
  final String? gridTemplateRows;
  final String? gridColumn;
  final String? gridRow;
  final String? listStyle;
  final Map<String, String> custom;

  const Style({
    this.color,
    this.backgroundColor,
    this.background,
    this.padding,
    this.paddingTop,
    this.paddingRight,
    this.paddingBottom,
    this.paddingLeft,
    this.margin,
    this.marginTop,
    this.marginRight,
    this.marginBottom,
    this.marginLeft,
    this.fontSize,
    this.fontWeight,
    this.fontStyle,
    this.fontFamily,
    this.lineHeight,
    this.letterSpacing,
    this.width,
    this.height,
    this.maxWidth,
    this.maxHeight,
    this.minWidth,
    this.minHeight,
    this.borderRadius,
    this.border,
    this.borderColor,
    this.borderWidth,
    this.borderStyle,
    this.borderTop,
    this.borderRight,
    this.borderBottom,
    this.borderLeft,
    this.boxShadow,
    this.textAlign,
    this.textDecoration,
    this.textTransform,
    this.whiteSpace,
    this.opacity,
    this.overflow,
    this.overflowX,
    this.overflowY,
    this.gap,
    this.rowGap,
    this.columnGap,
    this.position,
    this.top,
    this.right,
    this.bottom,
    this.left,
    this.zIndex,
    this.display,
    this.float,
    this.flexDirection,
    this.flexWrap,
    this.justifyContent,
    this.alignItems,
    this.alignSelf,
    this.cursor,
    this.boxSizing,
    this.objectFit,
    this.transition,
    this.transform,
    this.flex,
    this.flexGrow,
    this.flexShrink,
    this.gridTemplateColumns,
    this.gridTemplateRows,
    this.gridColumn,
    this.gridRow,
    this.listStyle,
    this.custom = const {},
  });

  /// Returns a copy of this [Style] with the specified properties overridden.
  Style copyWith({
    Color? color,
    Color? backgroundColor,
    String? background,
    double? padding,
    double? paddingTop,
    double? paddingRight,
    double? paddingBottom,
    double? paddingLeft,
    double? margin,
    double? marginTop,
    double? marginRight,
    double? marginBottom,
    double? marginLeft,
    double? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    String? fontFamily,
    double? lineHeight,
    double? letterSpacing,
    double? width,
    double? height,
    double? maxWidth,
    double? maxHeight,
    double? minWidth,
    double? minHeight,
    double? borderRadius,
    String? border,
    Color? borderColor,
    double? borderWidth,
    BorderStyle? borderStyle,
    String? borderTop,
    String? borderRight,
    String? borderBottom,
    String? borderLeft,
    String? boxShadow,
    TextAlign? textAlign,
    TextDecoration? textDecoration,
    TextTransform? textTransform,
    WhiteSpace? whiteSpace,
    double? opacity,
    String? overflow,
    String? overflowX,
    String? overflowY,
    double? gap,
    double? rowGap,
    double? columnGap,
    Position? position,
    double? top,
    double? right,
    double? bottom,
    double? left,
    int? zIndex,
    Display? display,
    Float? float,
    FlexDirection? flexDirection,
    FlexWrap? flexWrap,
    MainAxisAlignment? justifyContent,
    CrossAxisAlignment? alignItems,
    AlignSelf? alignSelf,
    Cursor? cursor,
    BoxSizing? boxSizing,
    ObjectFit? objectFit,
    String? transition,
    String? transform,
    String? flex,
    num? flexGrow,
    num? flexShrink,
    String? gridTemplateColumns,
    String? gridTemplateRows,
    String? gridColumn,
    String? gridRow,
    String? listStyle,
    Map<String, String>? custom,
  }) {
    final mergedCustom = Map<String, String>.of(this.custom);
    if (width != null) mergedCustom.remove('width');
    if (height != null) mergedCustom.remove('height');
    if (minWidth != null) mergedCustom.remove('min-width');
    if (maxWidth != null) mergedCustom.remove('max-width');
    if (margin != null) {
      mergedCustom
        ..remove('margin')
        ..remove('margin-top')
        ..remove('margin-right')
        ..remove('margin-bottom')
        ..remove('margin-left');
    }
    if (marginTop != null) mergedCustom.remove('margin-top');
    if (marginRight != null) mergedCustom.remove('margin-right');
    if (marginBottom != null) mergedCustom.remove('margin-bottom');
    if (marginLeft != null) mergedCustom.remove('margin-left');
    if (custom != null) mergedCustom.addAll(custom);

    return Style(
      color: color ?? this.color,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      background: background ?? this.background,
      padding: padding ?? this.padding,
      paddingTop: paddingTop ?? this.paddingTop,
      paddingRight: paddingRight ?? this.paddingRight,
      paddingBottom: paddingBottom ?? this.paddingBottom,
      paddingLeft: paddingLeft ?? this.paddingLeft,
      margin: margin ?? this.margin,
      marginTop: marginTop ?? this.marginTop,
      marginRight: marginRight ?? this.marginRight,
      marginBottom: marginBottom ?? this.marginBottom,
      marginLeft: marginLeft ?? this.marginLeft,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      fontStyle: fontStyle ?? this.fontStyle,
      fontFamily: fontFamily ?? this.fontFamily,
      lineHeight: lineHeight ?? this.lineHeight,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      width: width ?? this.width,
      height: height ?? this.height,
      maxWidth: maxWidth ?? this.maxWidth,
      maxHeight: maxHeight ?? this.maxHeight,
      minWidth: minWidth ?? this.minWidth,
      minHeight: minHeight ?? this.minHeight,
      borderRadius: borderRadius ?? this.borderRadius,
      border: border ?? this.border,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      borderStyle: borderStyle ?? this.borderStyle,
      borderTop: borderTop ?? this.borderTop,
      borderRight: borderRight ?? this.borderRight,
      borderBottom: borderBottom ?? this.borderBottom,
      borderLeft: borderLeft ?? this.borderLeft,
      boxShadow: boxShadow ?? this.boxShadow,
      textAlign: textAlign ?? this.textAlign,
      textDecoration: textDecoration ?? this.textDecoration,
      textTransform: textTransform ?? this.textTransform,
      whiteSpace: whiteSpace ?? this.whiteSpace,
      opacity: opacity ?? this.opacity,
      overflow: overflow ?? this.overflow,
      overflowX: overflowX ?? this.overflowX,
      overflowY: overflowY ?? this.overflowY,
      gap: gap ?? this.gap,
      rowGap: rowGap ?? this.rowGap,
      columnGap: columnGap ?? this.columnGap,
      position: position ?? this.position,
      top: top ?? this.top,
      right: right ?? this.right,
      bottom: bottom ?? this.bottom,
      left: left ?? this.left,
      zIndex: zIndex ?? this.zIndex,
      display: display ?? this.display,
      float: float ?? this.float,
      flexDirection: flexDirection ?? this.flexDirection,
      flexWrap: flexWrap ?? this.flexWrap,
      justifyContent: justifyContent ?? this.justifyContent,
      alignItems: alignItems ?? this.alignItems,
      alignSelf: alignSelf ?? this.alignSelf,
      cursor: cursor ?? this.cursor,
      boxSizing: boxSizing ?? this.boxSizing,
      objectFit: objectFit ?? this.objectFit,
      transition: transition ?? this.transition,
      transform: transform ?? this.transform,
      flex: flex ?? this.flex,
      flexGrow: flexGrow ?? this.flexGrow,
      flexShrink: flexShrink ?? this.flexShrink,
      gridTemplateColumns: gridTemplateColumns ?? this.gridTemplateColumns,
      gridTemplateRows: gridTemplateRows ?? this.gridTemplateRows,
      gridColumn: gridColumn ?? this.gridColumn,
      gridRow: gridRow ?? this.gridRow,
      listStyle: listStyle ?? this.listStyle,
      custom: mergedCustom,
    );
  }

  /// Merges [other] on top of this [Style], preferring non-null fields from [other].
  Style merge(Style? other) {
    if (other == null) return this;
    return copyWith(
      color: other.color,
      backgroundColor: other.backgroundColor,
      background: other.background,
      padding: other.padding,
      paddingTop: other.paddingTop,
      paddingRight: other.paddingRight,
      paddingBottom: other.paddingBottom,
      paddingLeft: other.paddingLeft,
      margin: other.margin,
      marginTop: other.marginTop,
      marginRight: other.marginRight,
      marginBottom: other.marginBottom,
      marginLeft: other.marginLeft,
      fontSize: other.fontSize,
      fontWeight: other.fontWeight,
      fontStyle: other.fontStyle,
      fontFamily: other.fontFamily,
      lineHeight: other.lineHeight,
      letterSpacing: other.letterSpacing,
      width: other.width,
      height: other.height,
      maxWidth: other.maxWidth,
      maxHeight: other.maxHeight,
      minWidth: other.minWidth,
      minHeight: other.minHeight,
      borderRadius: other.borderRadius,
      border: other.border,
      borderColor: other.borderColor,
      borderWidth: other.borderWidth,
      borderStyle: other.borderStyle,
      borderTop: other.borderTop,
      borderRight: other.borderRight,
      borderBottom: other.borderBottom,
      borderLeft: other.borderLeft,
      boxShadow: other.boxShadow,
      textAlign: other.textAlign,
      textDecoration: other.textDecoration,
      textTransform: other.textTransform,
      whiteSpace: other.whiteSpace,
      opacity: other.opacity,
      overflow: other.overflow,
      overflowX: other.overflowX,
      overflowY: other.overflowY,
      gap: other.gap,
      rowGap: other.rowGap,
      columnGap: other.columnGap,
      position: other.position,
      top: other.top,
      right: other.right,
      bottom: other.bottom,
      left: other.left,
      zIndex: other.zIndex,
      display: other.display,
      float: other.float,
      flexDirection: other.flexDirection,
      flexWrap: other.flexWrap,
      justifyContent: other.justifyContent,
      alignItems: other.alignItems,
      alignSelf: other.alignSelf,
      cursor: other.cursor,
      boxSizing: other.boxSizing,
      objectFit: other.objectFit,
      transition: other.transition,
      transform: other.transform,
      flex: other.flex,
      flexGrow: other.flexGrow,
      flexShrink: other.flexShrink,
      gridTemplateColumns: other.gridTemplateColumns,
      gridTemplateRows: other.gridTemplateRows,
      gridColumn: other.gridColumn,
      gridRow: other.gridRow,
      listStyle: other.listStyle,
      custom: other.custom,
    );
  }

  /// Shorthand operator for [merge].
  Style operator +(Style other) => merge(other);

  /// Ordered CSS property-to-value map representing all non-null properties.
  Map<String, String> toMap() {
    final map = <String, String>{};
    if (color != null) map['color'] = '$color';
    if (backgroundColor != null) map['background-color'] = '$backgroundColor';
    if (background != null) map['background'] = background!;
    if (padding != null) map['padding'] = '${padding}px';
    if (paddingTop != null) map['padding-top'] = '${paddingTop}px';
    if (paddingRight != null) map['padding-right'] = '${paddingRight}px';
    if (paddingBottom != null) map['padding-bottom'] = '${paddingBottom}px';
    if (paddingLeft != null) map['padding-left'] = '${paddingLeft}px';
    if (margin != null) map['margin'] = '${margin}px';
    if (marginTop != null) map['margin-top'] = '${marginTop}px';
    if (marginRight != null) map['margin-right'] = '${marginRight}px';
    if (marginBottom != null) map['margin-bottom'] = '${marginBottom}px';
    if (marginLeft != null) map['margin-left'] = '${marginLeft}px';
    if (fontSize != null) map['font-size'] = '${fontSize}px';
    if (fontWeight != null) map['font-weight'] = '$fontWeight';
    if (fontStyle != null) map['font-style'] = fontStyle!.name;
    if (fontFamily != null) map['font-family'] = fontFamily!;
    if (lineHeight != null) map['line-height'] = '$lineHeight';
    if (letterSpacing != null) map['letter-spacing'] = '${letterSpacing}px';
    if (width != null) map['width'] = '${width}px';
    if (height != null) map['height'] = '${height}px';
    if (maxWidth != null) map['max-width'] = '${maxWidth}px';
    if (maxHeight != null) map['max-height'] = '${maxHeight}px';
    if (minWidth != null) map['min-width'] = '${minWidth}px';
    if (minHeight != null) map['min-height'] = '${minHeight}px';
    if (borderRadius != null) map['border-radius'] = '${borderRadius}px';
    if (border != null) map['border'] = border!;
    if (borderColor != null) map['border-color'] = '$borderColor';
    if (borderWidth != null) map['border-width'] = '${borderWidth}px';
    if (borderStyle != null) {
      map['border-style'] = _borderStyleValue(borderStyle!);
    }
    if (borderTop != null) map['border-top'] = borderTop!;
    if (borderRight != null) map['border-right'] = borderRight!;
    if (borderBottom != null) map['border-bottom'] = borderBottom!;
    if (borderLeft != null) map['border-left'] = borderLeft!;
    if (boxShadow != null) map['box-shadow'] = boxShadow!;
    if (textAlign != null) map['text-align'] = _textAlignValue(textAlign!);
    if (textDecoration != null) {
      map['text-decoration'] = _textDecorationValue(textDecoration!);
    }
    if (textTransform != null) map['text-transform'] = textTransform!.name;
    if (whiteSpace != null) map['white-space'] = _whiteSpaceValue(whiteSpace!);
    if (opacity != null) map['opacity'] = '$opacity';
    if (overflow != null) map['overflow'] = overflow!;
    if (overflowX != null) map['overflow-x'] = overflowX!;
    if (overflowY != null) map['overflow-y'] = overflowY!;
    if (gap != null) map['gap'] = '${gap}px';
    if (rowGap != null) map['row-gap'] = '${rowGap}px';
    if (columnGap != null) map['column-gap'] = '${columnGap}px';
    if (position != null) map['position'] = _positionValue(position!);
    if (top != null) map['top'] = '${top}px';
    if (right != null) map['right'] = '${right}px';
    if (bottom != null) map['bottom'] = '${bottom}px';
    if (left != null) map['left'] = '${left}px';
    if (zIndex != null) map['z-index'] = '$zIndex';
    if (display != null) map['display'] = _displayValue(display!);
    if (float != null) map['float'] = _floatValue(float!);
    if (flexDirection != null) {
      map['flex-direction'] = _flexDirectionValue(flexDirection!);
    }
    if (flexWrap != null) map['flex-wrap'] = _flexWrapValue(flexWrap!);
    if (justifyContent != null) {
      map['justify-content'] = _mainAxisValue(justifyContent!);
    }
    if (alignItems != null) map['align-items'] = _crossAxisValue(alignItems!);
    if (alignSelf != null) map['align-self'] = _alignSelfValue(alignSelf!);
    if (cursor != null) map['cursor'] = _cursorValue(cursor!);
    if (boxSizing != null) map['box-sizing'] = _boxSizingValue(boxSizing!);
    if (objectFit != null) map['object-fit'] = _objectFitValue(objectFit!);
    if (transition != null) map['transition'] = transition!;
    if (transform != null) map['transform'] = transform!;
    if (flex != null) map['flex'] = flex!;
    if (flexGrow != null) map['flex-grow'] = '$flexGrow';
    if (flexShrink != null) map['flex-shrink'] = '$flexShrink';
    if (gridTemplateColumns != null) {
      map['grid-template-columns'] = gridTemplateColumns!;
    }
    if (gridTemplateRows != null) {
      map['grid-template-rows'] = gridTemplateRows!;
    }
    if (gridColumn != null) map['grid-column'] = gridColumn!;
    if (gridRow != null) map['grid-row'] = gridRow!;
    if (listStyle != null) map['list-style'] = listStyle!;
    if (custom.isNotEmpty) map.addAll(custom);
    return map;
  }

  String get inlineStyle {
    return toMap().entries.map((e) => '${e.key}: ${e.value}').join('; ');
  }

  String _textAlignValue(TextAlign a) => switch (a) {
    TextAlign.left => 'left',
    TextAlign.right => 'right',
    TextAlign.center => 'center',
    TextAlign.justify => 'justify',
  };

  String _textDecorationValue(TextDecoration d) => switch (d) {
    TextDecoration.none => 'none',
    TextDecoration.underline => 'underline',
    TextDecoration.lineThrough => 'line-through',
    TextDecoration.overline => 'overline',
  };

  String _whiteSpaceValue(WhiteSpace w) => switch (w) {
    WhiteSpace.normal => 'normal',
    WhiteSpace.nowrap => 'nowrap',
    WhiteSpace.pre => 'pre',
    WhiteSpace.preWrap => 'pre-wrap',
    WhiteSpace.preLine => 'pre-line',
  };

  String _positionValue(Position p) => switch (p) {
    Position.static_ => 'static',
    Position.relative => 'relative',
    Position.absolute => 'absolute',
    Position.fixed => 'fixed',
    Position.sticky => 'sticky',
  };

  String _displayValue(Display d) => switch (d) {
    Display.block => 'block',
    Display.inline => 'inline',
    Display.inlineBlock => 'inline-block',
    Display.flex => 'flex',
    Display.inlineFlex => 'inline-flex',
    Display.grid => 'grid',
    Display.inlineGrid => 'inline-grid',
    Display.none => 'none',
  };

  String _floatValue(Float f) => switch (f) {
    Float.none => 'none',
    Float.left => 'left',
    Float.right => 'right',
  };

  String _flexDirectionValue(FlexDirection d) => switch (d) {
    FlexDirection.row => 'row',
    FlexDirection.column => 'column',
    FlexDirection.rowReverse => 'row-reverse',
    FlexDirection.columnReverse => 'column-reverse',
  };

  String _flexWrapValue(FlexWrap w) => switch (w) {
    FlexWrap.nowrap => 'nowrap',
    FlexWrap.wrap => 'wrap',
    FlexWrap.wrapReverse => 'wrap-reverse',
  };

  String _mainAxisValue(MainAxisAlignment a) => switch (a) {
    MainAxisAlignment.start => 'flex-start',
    MainAxisAlignment.end => 'flex-end',
    MainAxisAlignment.center => 'center',
    MainAxisAlignment.spaceBetween => 'space-between',
    MainAxisAlignment.spaceAround => 'space-around',
    MainAxisAlignment.spaceEvenly => 'space-evenly',
  };

  String _crossAxisValue(CrossAxisAlignment a) => switch (a) {
    CrossAxisAlignment.start => 'flex-start',
    CrossAxisAlignment.end => 'flex-end',
    CrossAxisAlignment.center => 'center',
    CrossAxisAlignment.stretch => 'stretch',
    CrossAxisAlignment.baseline => 'baseline',
  };

  String _alignSelfValue(AlignSelf a) => switch (a) {
    AlignSelf.auto => 'auto',
    AlignSelf.start => 'flex-start',
    AlignSelf.end => 'flex-end',
    AlignSelf.center => 'center',
    AlignSelf.stretch => 'stretch',
    AlignSelf.baseline => 'baseline',
  };

  String _cursorValue(Cursor c) => switch (c) {
    Cursor.auto => 'auto',
    Cursor.default_ => 'default',
    Cursor.pointer => 'pointer',
    Cursor.text => 'text',
    Cursor.wait => 'wait',
    Cursor.help => 'help',
    Cursor.notAllowed => 'not-allowed',
    Cursor.grab => 'grab',
    Cursor.grabbing => 'grabbing',
    Cursor.move => 'move',
    Cursor.crosshair => 'crosshair',
  };

  String _borderStyleValue(BorderStyle b) => switch (b) {
    BorderStyle.none => 'none',
    BorderStyle.solid => 'solid',
    BorderStyle.dashed => 'dashed',
    BorderStyle.dotted => 'dotted',
    BorderStyle.double_ => 'double',
  };

  String _boxSizingValue(BoxSizing b) => switch (b) {
    BoxSizing.contentBox => 'content-box',
    BoxSizing.borderBox => 'border-box',
  };

  String _objectFitValue(ObjectFit o) => switch (o) {
    ObjectFit.fill => 'fill',
    ObjectFit.contain => 'contain',
    ObjectFit.cover => 'cover',
    ObjectFit.none => 'none',
    ObjectFit.scaleDown => 'scale-down',
  };
}
