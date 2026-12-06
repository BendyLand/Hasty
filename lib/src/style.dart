/// Formats a numeric value cleanly for CSS output, stripping trailing `.0`
/// on whole numbers (e.g. `16.0` → `'16'`, `1.5` → `'1.5'`).
String formatCssNumber(num value) {
  if (value is int) return value.toString();
  final truncated = value.truncateToDouble();
  if (value == truncated && !value.isInfinite && !value.isNaN) {
    return value.toInt().toString();
  }
  return value.toString();
}

/// Formats a CSS dimension value that may be a [num] (pixels), a [CssSize],
/// or a raw CSS [String].
String formatCssDimension(Object value) {
  if (value is num) return '${formatCssNumber(value)}px';
  if (value is CssSize) return value.toString();
  if (value is String) return value;
  throw ArgumentError.value(
    value,
    'value',
    'Expected a num (px), CssSize, or CSS String.',
  );
}

bool _isValidDimension(Object? v) =>
    v == null || v is num || v is CssSize || v is String;

/// Represents a typed CSS length, percentage, viewport unit, keyword, or
/// expression (such as `100%`, `1.25rem`, `100vh`, `auto`, or `calc(...)`).
class CssSize {
  /// Raw CSS string representation (e.g. `'16px'`, `'100%'`, `'1.5rem'`).
  final String value;

  /// Wraps a raw CSS size expression (e.g. `'clamp(1rem, 2vw, 2rem)'`).
  const CssSize.raw(this.value);

  /// Pixel dimension (`<n>px`).
  CssSize.px(num n) : value = '${formatCssNumber(n)}px';

  /// Percentage dimension (`<n>%`).
  CssSize.pct(num n) : value = '${formatCssNumber(n)}%';

  /// Root-em dimension (`<n>rem`).
  CssSize.rem(num n) : value = '${formatCssNumber(n)}rem';

  /// Relative-em dimension (`<n>em`).
  CssSize.em(num n) : value = '${formatCssNumber(n)}em';

  /// Viewport height dimension (`<n>vh`).
  CssSize.vh(num n) : value = '${formatCssNumber(n)}vh';

  /// Viewport width dimension (`<n>vw`).
  CssSize.vw(num n) : value = '${formatCssNumber(n)}vw';

  /// Dynamic viewport height dimension (`<n>dvh`).
  CssSize.dvh(num n) : value = '${formatCssNumber(n)}dvh';

  /// Character width dimension (`<n>ch`).
  CssSize.ch(num n) : value = '${formatCssNumber(n)}ch';

  /// CSS `calc(...)` expression.
  const CssSize.calc(String expression) : value = 'calc($expression)';

  /// CSS `auto` size keyword.
  static const auto = CssSize.raw('auto');

  /// CSS `100%` size preset.
  static const full = CssSize.raw('100%');

  /// CSS `fit-content` size keyword.
  static const fitContent = CssSize.raw('fit-content');

  /// CSS `min-content` size keyword.
  static const minContent = CssSize.raw('min-content');

  /// CSS `max-content` size keyword.
  static const maxContent = CssSize.raw('max-content');

  @override
  String toString() => value;

  @override
  bool operator ==(Object other) => other is CssSize && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// Shorthand helper for pixel CSS sizes (`16px`).
CssSize px(num n) => CssSize.px(n);

/// Shorthand helper for percentage CSS sizes (`100%`).
CssSize pct(num n) => CssSize.pct(n);

/// Shorthand helper for `rem` CSS sizes (`1.25rem`).
CssSize rem(num n) => CssSize.rem(n);

/// Shorthand helper for `em` CSS sizes (`1.5em`).
CssSize emSize(num n) => CssSize.em(n);

/// Shorthand helper for `vh` CSS sizes (`100vh`).
CssSize vh(num n) => CssSize.vh(n);

/// Shorthand helper for `vw` CSS sizes (`100vw`).
CssSize vw(num n) => CssSize.vw(n);

/// Shorthand helper for `dvh` CSS sizes (`100dvh`).
CssSize dvh(num n) => CssSize.dvh(n);

/// Shorthand helper for `ch` CSS sizes (`65ch`).
CssSize ch(num n) => CssSize.ch(n);

/// Shorthand helper for `calc(...)` CSS expressions.
CssSize cssCalc(String expression) => CssSize.calc(expression);

/// A CSS color value supporting hex, RGB(A), HSL(A), and CSS custom properties.
class Color {
  /// Underlying CSS color string.
  final String value;

  const Color._(this.value);

  /// Creates a [Color] from a hex string such as `'#6366f1'`.
  const Color.hex(String hex) : value = hex;

  /// Creates an opaque `rgb(r, g, b)` [Color].
  const Color.rgb(int r, int g, int b) : value = 'rgb($r, $g, $b)';

  /// Creates a translucent `rgba(r, g, b, a)` [Color].
  const Color.rgba(int r, int g, int b, double a)
    : value = 'rgba($r, $g, $b, $a)';

  /// Creates an opaque `hsl(h, s%, l%)` [Color].
  const Color.hsl(int h, int s, int l) : value = 'hsl($h, $s%, $l%)';

  /// Creates a translucent `hsla(h, s%, l%, a)` [Color].
  const Color.hsla(int h, int s, int l, double a)
    : value = 'hsla($h, $s%, $l%, $a)';

  /// References a CSS custom property (e.g. `Color.cssVar('accent')` → `var(--accent)`).
  /// If [fallback] is supplied, emits `var(--accent, <fallback>)`.
  factory Color.cssVar(String name, {String? fallback}) {
    final normalized = name.startsWith('--') ? name : '--$name';
    if (fallback != null && fallback.isNotEmpty) {
      return Color._('var($normalized, $fallback)');
    }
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
    final pctVal = (a * 100).round();
    return Color._('color-mix(in srgb, $v $pctVal%, transparent)');
  }

  @override
  String toString() => value;

  @override
  bool operator ==(Object other) => other is Color && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// Curated default color palette constants.
abstract final class Colors {
  /// Pure black (`#000000`).
  static const black = Color.hex('#000000');

  /// Pure white (`#ffffff`).
  static const white = Color.hex('#ffffff');

  /// Soft off-white canvas (`#f8fafc`).
  static const offWhite = Color.hex('#f8fafc');

  /// Vibrant red (`#ef4444`).
  static const red = Color.hex('#ef4444');

  /// Vibrant rose (`#f43f5e`).
  static const rose = Color.hex('#f43f5e');

  /// Vibrant orange (`#f97316`).
  static const orange = Color.hex('#f97316');

  /// Warm amber (`#f59e0b`).
  static const amber = Color.hex('#f59e0b');

  /// Bright yellow (`#eab308`).
  static const yellow = Color.hex('#eab308');

  /// Vibrant green (`#22c55e`).
  static const green = Color.hex('#22c55e');

  /// Rich emerald (`#10b981`).
  static const emerald = Color.hex('#10b981');

  /// Balanced teal (`#14b8a6`).
  static const teal = Color.hex('#14b8a6');

  /// Bright cyan (`#06b6d4`).
  static const cyan = Color.hex('#06b6d4');

  /// Primary blue (`#3b82f6`).
  static const blue = Color.hex('#3b82f6');

  /// Primary indigo (`#6366f1`).
  static const indigo = Color.hex('#6366f1');

  /// Vibrant purple (`#a855f7`).
  static const purple = Color.hex('#a855f7');

  /// Vibrant pink (`#ec4899`).
  static const pink = Color.hex('#ec4899');

  /// Neutral medium gray (`#6b7280`).
  static const gray = Color.hex('#6b7280');

  /// Light border/surface gray (`#d1d5db`).
  static const lightGray = Color.hex('#d1d5db');

  /// Dark body-text gray (`#374151`).
  static const darkGray = Color.hex('#374151');

  /// Deep slate (`#1e293b`).
  static const slate = Color.hex('#1e293b');

  /// Fully transparent (`transparent`).
  static const transparent = Color.hex('transparent');
}

/// Ready-made CSS `box-shadow` presets for elevation without raw CSS strings.
abstract final class Shadows {
  /// Removes any box shadow (`none`).
  static const none = 'none';

  /// Subtle 1px elevation shadow.
  static const sm = '0 1px 2px 0 rgba(0, 0, 0, 0.05)';

  /// Medium card elevation shadow.
  static const md =
      '0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -2px rgba(0, 0, 0, 0.1)';

  /// Large floating elevation shadow.
  static const lg =
      '0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -4px rgba(0, 0, 0, 0.1)';

  /// Extra-large modal/popover elevation shadow.
  static const xl =
      '0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 8px 10px -6px rgba(0, 0, 0, 0.1)';

  /// Inset subtle shadow.
  static const inner = 'inset 0 2px 4px 0 rgba(0, 0, 0, 0.05)';
}

/// Typed CSS `font-weight` values (`100`–`900`).
final class FontWeight {
  final String _value;
  const FontWeight._(this._value);

  /// `100` font weight.
  static const thin = FontWeight._('100');

  /// `300` font weight.
  static const light = FontWeight._('300');

  /// `400` normal font weight.
  static const normal = FontWeight._('400');

  /// `500` medium font weight.
  static const medium = FontWeight._('500');

  /// `600` semi-bold font weight.
  static const semibold = FontWeight._('600');

  /// `700` bold font weight.
  static const bold = FontWeight._('700');

  /// `800` extra-bold font weight.
  static const extrabold = FontWeight._('800');

  /// `900` black font weight.
  static const black = FontWeight._('900');

  @override
  String toString() => _value;

  @override
  bool operator ==(Object other) =>
      other is FontWeight && other._value == _value;

  @override
  int get hashCode => _value.hashCode;
}

/// CSS `font-style` values.
enum FontStyle {
  /// Normal upright glyphs.
  normal,

  /// Italicized glyphs.
  italic,

  /// Oblique slanted glyphs.
  oblique,
}

/// CSS `text-align` values.
enum TextAlign {
  /// Left-aligned text.
  left,

  /// Right-aligned text.
  right,

  /// Centered text.
  center,

  /// Justified text.
  justify,
}

/// CSS `text-decoration` values.
enum TextDecoration {
  /// No text decoration.
  none,

  /// Underlined text.
  underline,

  /// Strikethrough text (`line-through`).
  lineThrough,

  /// Overlined text.
  overline,
}

/// CSS `text-transform` values.
enum TextTransform {
  /// Unmodified casing.
  none,

  /// All uppercase characters.
  uppercase,

  /// All lowercase characters.
  lowercase,

  /// Capitalized initial letters.
  capitalize,
}

/// CSS `white-space` values.
enum WhiteSpace {
  /// Collapses whitespace and wraps lines normally.
  normal,

  /// Collapses whitespace and suppresses line wrapping (`nowrap`).
  nowrap,

  /// Preserves whitespace and newlines (`pre`).
  pre,

  /// Preserves whitespace and wraps lines (`pre-wrap`).
  preWrap,

  /// Collapses spaces while preserving newlines (`pre-line`).
  preLine,
}

/// CSS `position` values.
enum Position {
  /// Default flow positioning (`static`).
  static_,

  /// Offset relative to normal position (`relative`).
  relative,

  /// Positioned relative to nearest positioned ancestor (`absolute`).
  absolute,

  /// Positioned relative to viewport (`fixed`).
  fixed,

  /// Hybrid relative/fixed positioning (`sticky`).
  sticky,
}

/// CSS `display` values.
enum Display {
  /// Block-level element (`block`).
  block,

  /// Inline element (`inline`).
  inline,

  /// Inline-level block container (`inline-block`).
  inlineBlock,

  /// Block-level flex container (`flex`).
  flex,

  /// Inline-level flex container (`inline-flex`).
  inlineFlex,

  /// Block-level grid container (`grid`).
  grid,

  /// Inline-level grid container (`inline-grid`).
  inlineGrid,

  /// Hidden from layout (`none`).
  none,
}

/// CSS `float` values.
enum Float {
  /// No floating (`none`).
  none,

  /// Floats to the left (`left`).
  left,

  /// Floats to the right (`right`).
  right,
}

/// CSS `flex-direction` values.
enum FlexDirection {
  /// Horizontal left-to-right (`row`).
  row,

  /// Vertical top-to-bottom (`column`).
  column,

  /// Horizontal right-to-left (`row-reverse`).
  rowReverse,

  /// Vertical bottom-to-top (`column-reverse`).
  columnReverse,
}

/// CSS `flex-wrap` values.
enum FlexWrap {
  /// Single line without wrapping (`nowrap`).
  nowrap,

  /// Multi-line wrapping (`wrap`).
  wrap,

  /// Multi-line reverse wrapping (`wrap-reverse`).
  wrapReverse,
}

/// Maps Flutter-like main-axis alignment names to CSS `justify-content` values.
enum MainAxisAlignment {
  /// Packs items toward `flex-start`.
  start,

  /// Packs items toward `flex-end`.
  end,

  /// Packs items around `center`.
  center,

  /// Distributes items evenly with `space-between`.
  spaceBetween,

  /// Distributes items with `space-around`.
  spaceAround,

  /// Distributes items with equal spacing (`space-evenly`).
  spaceEvenly,
}

/// Maps Flutter-like cross-axis alignment names to CSS `align-items` values.
enum CrossAxisAlignment {
  /// Aligns items at `flex-start`.
  start,

  /// Aligns items at `flex-end`.
  end,

  /// Centers items along the cross axis (`center`).
  center,

  /// Stretches items to fill the container (`stretch`).
  stretch,

  /// Aligns items along their text `baseline`.
  baseline,
}

/// CSS `align-self` values for individual flex/grid items.
enum AlignSelf {
  /// Inherits parent alignment (`auto`).
  auto,

  /// Aligns item at `flex-start`.
  start,

  /// Aligns item at `flex-end`.
  end,

  /// Centers item (`center`).
  center,

  /// Stretches item (`stretch`).
  stretch,

  /// Aligns item along text `baseline`.
  baseline,
}

/// CSS `cursor` values.
enum Cursor {
  /// Browser automatic cursor (`auto`).
  auto,

  /// Default arrow cursor (`default`).
  default_,

  /// Link/button hand cursor (`pointer`).
  pointer,

  /// Text I-beam cursor (`text`).
  text,

  /// Busy wait cursor (`wait`).
  wait,

  /// Help question cursor (`help`).
  help,

  /// Disabled action cursor (`not-allowed`).
  notAllowed,

  /// Draggable open hand (`grab`).
  grab,

  /// Active dragging closed hand (`grabbing`).
  grabbing,

  /// Move 4-way arrow (`move`).
  move,

  /// Precision crosshair (`crosshair`).
  crosshair,
}

/// CSS `border-style` values.
enum BorderStyle {
  /// No border (`none`).
  none,

  /// Solid continuous border (`solid`).
  solid,

  /// Dashed border (`dashed`).
  dashed,

  /// Dotted border (`dotted`).
  dotted,

  /// Double-line border (`double`).
  double_,
}

/// CSS `box-sizing` values.
enum BoxSizing {
  /// Width/height apply to content box (`content-box`).
  contentBox,

  /// Width/height include padding and border (`border-box`).
  borderBox,
}

/// CSS `object-fit` values for replaced media elements.
enum ObjectFit {
  /// Stretches to fill box (`fill`).
  fill,

  /// Scales to fit inside box preserving aspect ratio (`contain`).
  contain,

  /// Scales and crops to cover box (`cover`).
  cover,

  /// Unscaled intrinsic dimensions (`none`).
  none,

  /// Smaller of `none` or `contain` (`scale-down`).
  scaleDown,
}

/// CSS `pointer-events` values.
enum PointerEvents {
  /// Element responds normally to pointer events (`auto`).
  auto,

  /// Element ignores pointer events (`none`).
  none,
}

/// CSS `user-select` values.
enum UserSelect {
  /// Browser default selection behavior (`auto`).
  auto,

  /// Prevents text selection (`none`).
  none,

  /// Allows text selection (`text`).
  text,

  /// Selects all content on click (`all`).
  all,
}

/// Composable, type-safe CSS declaration set.
///
/// Dimension fields (such as [width], [height], [maxWidth], [padding],
/// [margin], [fontSize], [borderRadius], [gap], and offsets) accept a `num`
/// (interpreted as pixels, e.g. `16` → `16px`), a [CssSize] (e.g. `pct(100)`,
/// `rem(1.25)`, `vh(100)`, `CssSize.auto`), or a raw CSS `String`.
class Style {
  /// Foreground text `color`.
  final Color? color;

  /// Element `background-color`.
  final Color? backgroundColor;

  /// Shorthand `background` value (e.g. gradients or images).
  final String? background;

  /// Uniform `padding` (`num` px, [CssSize], or `String`).
  final Object? padding;

  /// Top padding (`padding-top`).
  final Object? paddingTop;

  /// Right padding (`padding-right`).
  final Object? paddingRight;

  /// Bottom padding (`padding-bottom`).
  final Object? paddingBottom;

  /// Left padding (`padding-left`).
  final Object? paddingLeft;

  /// Uniform `margin` (`num` px, [CssSize], or `String`).
  final Object? margin;

  /// Top margin (`margin-top`).
  final Object? marginTop;

  /// Right margin (`margin-right`).
  final Object? marginRight;

  /// Bottom margin (`margin-bottom`).
  final Object? marginBottom;

  /// Left margin (`margin-left`).
  final Object? marginLeft;

  /// Text `font-size` (`num` px, [CssSize], or `String`).
  final Object? fontSize;

  /// Text `font-weight`.
  final FontWeight? fontWeight;

  /// Text `font-style`.
  final FontStyle? fontStyle;

  /// Text `font-family` stack.
  final String? fontFamily;

  /// Unitless or numeric `line-height`.
  final num? lineHeight;

  /// Character `letter-spacing` (`num` px, [CssSize], or `String`).
  final Object? letterSpacing;

  /// Element `width` (`num` px, [CssSize], or `String`).
  final Object? width;

  /// Element `height` (`num` px, [CssSize], or `String`).
  final Object? height;

  /// Maximum width (`max-width`).
  final Object? maxWidth;

  /// Maximum height (`max-height`).
  final Object? maxHeight;

  /// Minimum width (`min-width`).
  final Object? minWidth;

  /// Minimum height (`min-height`).
  final Object? minHeight;

  /// Corner `border-radius` (`num` px, [CssSize], or `String`).
  final Object? borderRadius;

  /// Shorthand `border` value (e.g. `'1px solid #d1d5db'`).
  final String? border;

  /// Border color (`border-color`).
  final Color? borderColor;

  /// Border width (`border-width`).
  final Object? borderWidth;

  /// Border line style (`border-style`).
  final BorderStyle? borderStyle;

  /// Top border shorthand (`border-top`).
  final String? borderTop;

  /// Right border shorthand (`border-right`).
  final String? borderRight;

  /// Bottom border shorthand (`border-bottom`).
  final String? borderBottom;

  /// Left border shorthand (`border-left`).
  final String? borderLeft;

  /// Elevation `box-shadow` (see [Shadows]).
  final String? boxShadow;

  /// Focus/highlight `outline` shorthand.
  final String? outline;

  /// Offset for `outline-offset` (`num` px, [CssSize], or `String`).
  final Object? outlineOffset;

  /// Horizontal `text-align`.
  final TextAlign? textAlign;

  /// Line `text-decoration`.
  final TextDecoration? textDecoration;

  /// Case `text-transform`.
  final TextTransform? textTransform;

  /// Whitespace handling (`white-space`).
  final WhiteSpace? whiteSpace;

  /// Overflowing text indicator (`text-overflow`, e.g. `'ellipsis'`).
  final String? textOverflow;

  /// Word breaking policy (`word-break`).
  final String? wordBreak;

  /// Element `opacity` (`0.0`–`1.0`).
  final double? opacity;

  /// Shorthand `overflow` behavior.
  final String? overflow;

  /// Horizontal `overflow-x` behavior.
  final String? overflowX;

  /// Vertical `overflow-y` behavior.
  final String? overflowY;

  /// Flex/Grid `gap` (`num` px, [CssSize], or `String`).
  final Object? gap;

  /// Flex/Grid `row-gap`.
  final Object? rowGap;

  /// Flex/Grid `column-gap`.
  final Object? columnGap;

  /// Layout `position` mode.
  final Position? position;

  /// Top offset (`top`).
  final Object? top;

  /// Right offset (`right`).
  final Object? right;

  /// Bottom offset (`bottom`).
  final Object? bottom;

  /// Left offset (`left`).
  final Object? left;

  /// Stacking order (`z-index`).
  final int? zIndex;

  /// Box `display` mode.
  final Display? display;

  /// Box `float` side.
  final Float? float;

  /// Flex container `flex-direction`.
  final FlexDirection? flexDirection;

  /// Flex container `flex-wrap`.
  final FlexWrap? flexWrap;

  /// Flex/Grid main-axis alignment (`justify-content`).
  final MainAxisAlignment? justifyContent;

  /// Flex/Grid cross-axis alignment (`align-items`).
  final CrossAxisAlignment? alignItems;

  /// Individual item cross-axis alignment (`align-self`).
  final AlignSelf? alignSelf;

  /// Mouse `cursor` style.
  final Cursor? cursor;

  /// Box model `box-sizing`.
  final BoxSizing? boxSizing;

  /// Replaced element `object-fit`.
  final ObjectFit? objectFit;

  /// Intrinsic `aspect-ratio` (e.g. `'16 / 9'` or `'1'`).
  final String? aspectRatio;

  /// CSS `backdrop-filter` (e.g. `'blur(8px)'`).
  final String? backdropFilter;

  /// Pointer hit-testing (`pointer-events`).
  final PointerEvents? pointerEvents;

  /// Text selection control (`user-select`).
  final UserSelect? userSelect;

  /// Anchor scroll offset (`scroll-margin-top`).
  final Object? scrollMarginTop;

  /// CSS `transition` shorthand.
  final String? transition;

  /// CSS `transform` shorthand.
  final String? transform;

  /// CSS `animation` shorthand.
  final String? animation;

  /// Shorthand `flex` item value.
  final String? flex;

  /// Flex item `flex-grow` factor.
  final num? flexGrow;

  /// Flex item `flex-shrink` factor.
  final num? flexShrink;

  /// CSS Grid `grid-template-columns`.
  final String? gridTemplateColumns;

  /// CSS Grid `grid-template-rows`.
  final String? gridTemplateRows;

  /// CSS Grid item `grid-column`.
  final String? gridColumn;

  /// CSS Grid item `grid-row`.
  final String? gridRow;

  /// List marker `list-style`.
  final String? listStyle;

  /// Escape hatch for arbitrary additional CSS property-value declarations.
  final Map<String, String> custom;

  /// Creates a composable [Style] instance.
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
    this.outline,
    this.outlineOffset,
    this.textAlign,
    this.textDecoration,
    this.textTransform,
    this.whiteSpace,
    this.textOverflow,
    this.wordBreak,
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
    this.aspectRatio,
    this.backdropFilter,
    this.pointerEvents,
    this.userSelect,
    this.scrollMarginTop,
    this.transition,
    this.transform,
    this.animation,
    this.flex,
    this.flexGrow,
    this.flexShrink,
    this.gridTemplateColumns,
    this.gridTemplateRows,
    this.gridColumn,
    this.gridRow,
    this.listStyle,
    this.custom = const {},
  }) : assert(
         padding == null ||
             padding is num ||
             padding is CssSize ||
             padding is String,
       ),
       assert(
         paddingTop == null ||
             paddingTop is num ||
             paddingTop is CssSize ||
             paddingTop is String,
       ),
       assert(
         paddingRight == null ||
             paddingRight is num ||
             paddingRight is CssSize ||
             paddingRight is String,
       ),
       assert(
         paddingBottom == null ||
             paddingBottom is num ||
             paddingBottom is CssSize ||
             paddingBottom is String,
       ),
       assert(
         paddingLeft == null ||
             paddingLeft is num ||
             paddingLeft is CssSize ||
             paddingLeft is String,
       ),
       assert(
         margin == null ||
             margin is num ||
             margin is CssSize ||
             margin is String,
       ),
       assert(
         marginTop == null ||
             marginTop is num ||
             marginTop is CssSize ||
             marginTop is String,
       ),
       assert(
         marginRight == null ||
             marginRight is num ||
             marginRight is CssSize ||
             marginRight is String,
       ),
       assert(
         marginBottom == null ||
             marginBottom is num ||
             marginBottom is CssSize ||
             marginBottom is String,
       ),
       assert(
         marginLeft == null ||
             marginLeft is num ||
             marginLeft is CssSize ||
             marginLeft is String,
       ),
       assert(
         fontSize == null ||
             fontSize is num ||
             fontSize is CssSize ||
             fontSize is String,
       ),
       assert(
         letterSpacing == null ||
             letterSpacing is num ||
             letterSpacing is CssSize ||
             letterSpacing is String,
       ),
       assert(
         width == null || width is num || width is CssSize || width is String,
       ),
       assert(
         height == null ||
             height is num ||
             height is CssSize ||
             height is String,
       ),
       assert(
         maxWidth == null ||
             maxWidth is num ||
             maxWidth is CssSize ||
             maxWidth is String,
       ),
       assert(
         maxHeight == null ||
             maxHeight is num ||
             maxHeight is CssSize ||
             maxHeight is String,
       ),
       assert(
         minWidth == null ||
             minWidth is num ||
             minWidth is CssSize ||
             minWidth is String,
       ),
       assert(
         minHeight == null ||
             minHeight is num ||
             minHeight is CssSize ||
             minHeight is String,
       ),
       assert(
         borderRadius == null ||
             borderRadius is num ||
             borderRadius is CssSize ||
             borderRadius is String,
       ),
       assert(
         borderWidth == null ||
             borderWidth is num ||
             borderWidth is CssSize ||
             borderWidth is String,
       ),
       assert(
         outlineOffset == null ||
             outlineOffset is num ||
             outlineOffset is CssSize ||
             outlineOffset is String,
       ),
       assert(gap == null || gap is num || gap is CssSize || gap is String),
       assert(
         rowGap == null ||
             rowGap is num ||
             rowGap is CssSize ||
             rowGap is String,
       ),
       assert(
         columnGap == null ||
             columnGap is num ||
             columnGap is CssSize ||
             columnGap is String,
       ),
       assert(top == null || top is num || top is CssSize || top is String),
       assert(
         right == null || right is num || right is CssSize || right is String,
       ),
       assert(
         bottom == null ||
             bottom is num ||
             bottom is CssSize ||
             bottom is String,
       ),
       assert(left == null || left is num || left is CssSize || left is String),
       assert(
         scrollMarginTop == null ||
             scrollMarginTop is num ||
             scrollMarginTop is CssSize ||
             scrollMarginTop is String,
       );

  /// Returns a copy of this [Style] with the specified properties overridden.
  ///
  /// Setting a shorthand property (such as [padding], [margin], [border],
  /// [overflow], or [gap]) clears previously inherited longhand sub-properties
  /// unless those sub-properties are also passed in the same call.
  Style copyWith({
    Color? color,
    Color? backgroundColor,
    String? background,
    Object? padding,
    Object? paddingTop,
    Object? paddingRight,
    Object? paddingBottom,
    Object? paddingLeft,
    Object? margin,
    Object? marginTop,
    Object? marginRight,
    Object? marginBottom,
    Object? marginLeft,
    Object? fontSize,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    String? fontFamily,
    num? lineHeight,
    Object? letterSpacing,
    Object? width,
    Object? height,
    Object? maxWidth,
    Object? maxHeight,
    Object? minWidth,
    Object? minHeight,
    Object? borderRadius,
    String? border,
    Color? borderColor,
    Object? borderWidth,
    BorderStyle? borderStyle,
    String? borderTop,
    String? borderRight,
    String? borderBottom,
    String? borderLeft,
    String? boxShadow,
    String? outline,
    Object? outlineOffset,
    TextAlign? textAlign,
    TextDecoration? textDecoration,
    TextTransform? textTransform,
    WhiteSpace? whiteSpace,
    String? textOverflow,
    String? wordBreak,
    double? opacity,
    String? overflow,
    String? overflowX,
    String? overflowY,
    Object? gap,
    Object? rowGap,
    Object? columnGap,
    Position? position,
    Object? top,
    Object? right,
    Object? bottom,
    Object? left,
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
    String? aspectRatio,
    String? backdropFilter,
    PointerEvents? pointerEvents,
    UserSelect? userSelect,
    Object? scrollMarginTop,
    String? transition,
    String? transform,
    String? animation,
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
    assert(_isValidDimension(padding), 'Invalid padding dimension');
    assert(_isValidDimension(margin), 'Invalid margin dimension');
    assert(_isValidDimension(width), 'Invalid width dimension');
    assert(_isValidDimension(height), 'Invalid height dimension');

    final mergedCustom = Map<String, String>.of(this.custom);
    if (width != null) mergedCustom.remove('width');
    if (height != null) mergedCustom.remove('height');
    if (minWidth != null) mergedCustom.remove('min-width');
    if (maxWidth != null) mergedCustom.remove('max-width');
    if (minHeight != null) mergedCustom.remove('min-height');
    if (maxHeight != null) mergedCustom.remove('max-height');
    if (padding != null) {
      mergedCustom
        ..remove('padding')
        ..remove('padding-top')
        ..remove('padding-right')
        ..remove('padding-bottom')
        ..remove('padding-left');
    }
    if (paddingTop != null) mergedCustom.remove('padding-top');
    if (paddingRight != null) mergedCustom.remove('padding-right');
    if (paddingBottom != null) mergedCustom.remove('padding-bottom');
    if (paddingLeft != null) mergedCustom.remove('padding-left');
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
      paddingTop: paddingTop ?? (padding != null ? null : this.paddingTop),
      paddingRight:
          paddingRight ?? (padding != null ? null : this.paddingRight),
      paddingBottom:
          paddingBottom ?? (padding != null ? null : this.paddingBottom),
      paddingLeft: paddingLeft ?? (padding != null ? null : this.paddingLeft),
      margin: margin ?? this.margin,
      marginTop: marginTop ?? (margin != null ? null : this.marginTop),
      marginRight: marginRight ?? (margin != null ? null : this.marginRight),
      marginBottom: marginBottom ?? (margin != null ? null : this.marginBottom),
      marginLeft: marginLeft ?? (margin != null ? null : this.marginLeft),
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
      borderColor: borderColor ?? (border != null ? null : this.borderColor),
      borderWidth: borderWidth ?? (border != null ? null : this.borderWidth),
      borderStyle: borderStyle ?? (border != null ? null : this.borderStyle),
      borderTop: borderTop ?? (border != null ? null : this.borderTop),
      borderRight: borderRight ?? (border != null ? null : this.borderRight),
      borderBottom: borderBottom ?? (border != null ? null : this.borderBottom),
      borderLeft: borderLeft ?? (border != null ? null : this.borderLeft),
      boxShadow: boxShadow ?? this.boxShadow,
      outline: outline ?? this.outline,
      outlineOffset: outlineOffset ?? this.outlineOffset,
      textAlign: textAlign ?? this.textAlign,
      textDecoration: textDecoration ?? this.textDecoration,
      textTransform: textTransform ?? this.textTransform,
      whiteSpace: whiteSpace ?? this.whiteSpace,
      textOverflow: textOverflow ?? this.textOverflow,
      wordBreak: wordBreak ?? this.wordBreak,
      opacity: opacity ?? this.opacity,
      overflow: overflow ?? this.overflow,
      overflowX: overflowX ?? (overflow != null ? null : this.overflowX),
      overflowY: overflowY ?? (overflow != null ? null : this.overflowY),
      gap: gap ?? this.gap,
      rowGap: rowGap ?? (gap != null ? null : this.rowGap),
      columnGap: columnGap ?? (gap != null ? null : this.columnGap),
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
      aspectRatio: aspectRatio ?? this.aspectRatio,
      backdropFilter: backdropFilter ?? this.backdropFilter,
      pointerEvents: pointerEvents ?? this.pointerEvents,
      userSelect: userSelect ?? this.userSelect,
      scrollMarginTop: scrollMarginTop ?? this.scrollMarginTop,
      transition: transition ?? this.transition,
      transform: transform ?? this.transform,
      animation: animation ?? this.animation,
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
      outline: other.outline,
      outlineOffset: other.outlineOffset,
      textAlign: other.textAlign,
      textDecoration: other.textDecoration,
      textTransform: other.textTransform,
      whiteSpace: other.whiteSpace,
      textOverflow: other.textOverflow,
      wordBreak: other.wordBreak,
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
      aspectRatio: other.aspectRatio,
      backdropFilter: other.backdropFilter,
      pointerEvents: other.pointerEvents,
      userSelect: other.userSelect,
      scrollMarginTop: other.scrollMarginTop,
      transition: other.transition,
      transform: other.transform,
      animation: other.animation,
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
    if (padding != null) map['padding'] = formatCssDimension(padding!);
    if (paddingTop != null) {
      map['padding-top'] = formatCssDimension(paddingTop!);
    }
    if (paddingRight != null) {
      map['padding-right'] = formatCssDimension(paddingRight!);
    }
    if (paddingBottom != null) {
      map['padding-bottom'] = formatCssDimension(paddingBottom!);
    }
    if (paddingLeft != null) {
      map['padding-left'] = formatCssDimension(paddingLeft!);
    }
    if (margin != null) map['margin'] = formatCssDimension(margin!);
    if (marginTop != null) map['margin-top'] = formatCssDimension(marginTop!);
    if (marginRight != null) {
      map['margin-right'] = formatCssDimension(marginRight!);
    }
    if (marginBottom != null) {
      map['margin-bottom'] = formatCssDimension(marginBottom!);
    }
    if (marginLeft != null) {
      map['margin-left'] = formatCssDimension(marginLeft!);
    }
    if (fontSize != null) map['font-size'] = formatCssDimension(fontSize!);
    if (fontWeight != null) map['font-weight'] = '$fontWeight';
    if (fontStyle != null) map['font-style'] = fontStyle!.name;
    if (fontFamily != null) map['font-family'] = fontFamily!;
    if (lineHeight != null) map['line-height'] = formatCssNumber(lineHeight!);
    if (letterSpacing != null) {
      map['letter-spacing'] = formatCssDimension(letterSpacing!);
    }
    if (width != null) map['width'] = formatCssDimension(width!);
    if (height != null) map['height'] = formatCssDimension(height!);
    if (maxWidth != null) map['max-width'] = formatCssDimension(maxWidth!);
    if (maxHeight != null) map['max-height'] = formatCssDimension(maxHeight!);
    if (minWidth != null) map['min-width'] = formatCssDimension(minWidth!);
    if (minHeight != null) map['min-height'] = formatCssDimension(minHeight!);
    if (borderRadius != null) {
      map['border-radius'] = formatCssDimension(borderRadius!);
    }
    if (border != null) map['border'] = border!;
    if (borderColor != null) map['border-color'] = '$borderColor';
    if (borderWidth != null) {
      map['border-width'] = formatCssDimension(borderWidth!);
    }
    if (borderStyle != null) {
      map['border-style'] = _borderStyleValue(borderStyle!);
    }
    if (borderTop != null) map['border-top'] = borderTop!;
    if (borderRight != null) map['border-right'] = borderRight!;
    if (borderBottom != null) map['border-bottom'] = borderBottom!;
    if (borderLeft != null) map['border-left'] = borderLeft!;
    if (boxShadow != null) map['box-shadow'] = boxShadow!;
    if (outline != null) map['outline'] = outline!;
    if (outlineOffset != null) {
      map['outline-offset'] = formatCssDimension(outlineOffset!);
    }
    if (textAlign != null) map['text-align'] = _textAlignValue(textAlign!);
    if (textDecoration != null) {
      map['text-decoration'] = _textDecorationValue(textDecoration!);
    }
    if (textTransform != null) map['text-transform'] = textTransform!.name;
    if (whiteSpace != null) map['white-space'] = _whiteSpaceValue(whiteSpace!);
    if (textOverflow != null) map['text-overflow'] = textOverflow!;
    if (wordBreak != null) map['word-break'] = wordBreak!;
    if (opacity != null) map['opacity'] = formatCssNumber(opacity!);
    if (overflow != null) map['overflow'] = overflow!;
    if (overflowX != null) map['overflow-x'] = overflowX!;
    if (overflowY != null) map['overflow-y'] = overflowY!;
    if (gap != null) map['gap'] = formatCssDimension(gap!);
    if (rowGap != null) map['row-gap'] = formatCssDimension(rowGap!);
    if (columnGap != null) map['column-gap'] = formatCssDimension(columnGap!);
    if (position != null) map['position'] = _positionValue(position!);
    if (top != null) map['top'] = formatCssDimension(top!);
    if (right != null) map['right'] = formatCssDimension(right!);
    if (bottom != null) map['bottom'] = formatCssDimension(bottom!);
    if (left != null) map['left'] = formatCssDimension(left!);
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
    if (aspectRatio != null) map['aspect-ratio'] = aspectRatio!;
    if (backdropFilter != null) map['backdrop-filter'] = backdropFilter!;
    if (pointerEvents != null) map['pointer-events'] = pointerEvents!.name;
    if (userSelect != null) map['user-select'] = userSelect!.name;
    if (scrollMarginTop != null) {
      map['scroll-margin-top'] = formatCssDimension(scrollMarginTop!);
    }
    if (transition != null) map['transition'] = transition!;
    if (transform != null) map['transform'] = transform!;
    if (animation != null) map['animation'] = animation!;
    if (flex != null) map['flex'] = flex!;
    if (flexGrow != null) map['flex-grow'] = formatCssNumber(flexGrow!);
    if (flexShrink != null) map['flex-shrink'] = formatCssNumber(flexShrink!);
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

  /// Renders all non-null properties into a semicolon-separated inline CSS string.
  String get inlineStyle {
    return toMap().entries.map((e) => '${e.key}: ${e.value}').join('; ');
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! Style) return false;
    final a = toMap();
    final b = other.toMap();
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode =>
      Object.hashAll(toMap().entries.map((e) => Object.hash(e.key, e.value)));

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
