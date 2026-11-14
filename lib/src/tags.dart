import 'package:hasty/src/node.dart';
import 'package:hasty/src/style.dart';

String? _styleAttr(Style? style) {
  if (style == null) return null;
  final s = style.inlineStyle;
  return s.isEmpty ? null : s;
}

(String?, List<Node>?) _resolveContent(
  Object? content, [
  List<Node>? children,
]) {
  if (children != null) return (null, children);
  if (content == null) return (null, null);
  if (content is String) return (content, null);
  if (content is Node) return (null, [content]);
  if (content is List<Node>) return (null, content);
  throw ArgumentError.value(
    content,
    'content',
    'Expected a String, Node, or List<Node>.',
  );
}

Map<String, String?> _extraAttrs({
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
  String? role,
}) => {
  'role': ?role,
  for (final e in data.entries) 'data-${e.key}': e.value,
  for (final e in aria.entries) 'aria-${e.key}': e.value,
};

// SECTION: Text & Inline Formatting

/// Plain unwrapped text node — ideal for mixing text and inline tags inside lists of [Node]s.
Node txt(String content) => Node.text(content);

/// An HTML comment (`<!-- ... -->`).
Node comment(String text) => Node.comment(text);

enum TextKind { h1, h2, h3, h4, h5, h6, body, caption, label }

String _textTag(TextKind kind) => switch (kind) {
  TextKind.h1 => 'h1',
  TextKind.h2 => 'h2',
  TextKind.h3 => 'h3',
  TextKind.h4 => 'h4',
  TextKind.h5 => 'h5',
  TextKind.h6 => 'h6',
  TextKind.body => 'p',
  TextKind.caption => 'small',
  TextKind.label => 'label',
};

Node _contentNode(
  String tag,
  Object content, {
  String? id,
  Style? style,
  String? classes,
  Map<String, String?> extra = const {},
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) {
  final (str, kids) = _resolveContent(content);
  return Node(
    tag: tag,
    content: str,
    children: kids,
    attrs: {
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
      ...extra,
      ..._extraAttrs(data: data, aria: aria),
    },
  );
}

/// A text element. Use [kind] to pick the semantic tag (default: body → `<p>`).
/// [content] may be a `String`, a single [Node], or a `List<Node>`.
Node text(
  Object content, {
  TextKind kind = TextKind.body,
  String? id,
  Style? style,
  String? classes,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) {
  return _contentNode(
    _textTag(kind),
    content,
    id: id,
    style: style,
    classes: classes,
    data: data,
    aria: aria,
  );
}

// SECTION: Headings

Node h1(
  Object content, {
  String? id,
  Style? style,
  String? classes,
  Map<String, String> data = const {},
}) => text(
  content,
  kind: TextKind.h1,
  id: id,
  style: style,
  classes: classes,
  data: data,
);

Node h2(
  Object content, {
  String? id,
  Style? style,
  String? classes,
  Map<String, String> data = const {},
}) => text(
  content,
  kind: TextKind.h2,
  id: id,
  style: style,
  classes: classes,
  data: data,
);

Node h3(
  Object content, {
  String? id,
  Style? style,
  String? classes,
  Map<String, String> data = const {},
}) => text(
  content,
  kind: TextKind.h3,
  id: id,
  style: style,
  classes: classes,
  data: data,
);

Node h4(
  Object content, {
  String? id,
  Style? style,
  String? classes,
  Map<String, String> data = const {},
}) => text(
  content,
  kind: TextKind.h4,
  id: id,
  style: style,
  classes: classes,
  data: data,
);

Node h5(
  Object content, {
  String? id,
  Style? style,
  String? classes,
  Map<String, String> data = const {},
}) => text(
  content,
  kind: TextKind.h5,
  id: id,
  style: style,
  classes: classes,
  data: data,
);

Node h6(
  Object content, {
  String? id,
  Style? style,
  String? classes,
  Map<String, String> data = const {},
}) => text(
  content,
  kind: TextKind.h6,
  id: id,
  style: style,
  classes: classes,
  data: data,
);

// SECTION: Inline & Prose Text

/// A paragraph (`<p>`). Accepts a `String`, [Node], or `List<Node>` for rich inline text.
Node p(
  Object content, {
  String? id,
  Style? style,
  String? classes,
  Map<String, String> data = const {},
}) => _contentNode(
  'p',
  content,
  id: id,
  style: style,
  classes: classes,
  data: data,
);

/// An inline `<span>`. Accepts a `String`, [Node], or `List<Node>`.
Node span(
  Object content, {
  String? id,
  Style? style,
  String? classes,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) => _contentNode(
  'span',
  content,
  id: id,
  style: style,
  classes: classes,
  data: data,
  aria: aria,
);

/// Bold text (`<strong>`).
Node strong(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('strong', content, id: id, style: style, classes: classes);

/// Italic / emphasized text (`<em>`).
Node em(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('em', content, id: id, style: style, classes: classes);

/// Fine print / side-comment text (`<small>`).
Node small(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('small', content, id: id, style: style, classes: classes);

/// Highlighted / marked text (`<mark>`).
Node mark(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('mark', content, id: id, style: style, classes: classes);

/// Deleted / strikethrough text (`<del>`).
Node del(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('del', content, id: id, style: style, classes: classes);

/// Inserted text (`<ins>`).
Node ins(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('ins', content, id: id, style: style, classes: classes);

/// Subscript text (`<sub>`).
Node sub(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('sub', content, id: id, style: style, classes: classes);

/// Superscript text (`<sup>`).
Node sup(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('sup', content, id: id, style: style, classes: classes);

/// Inline code snippet (`<code>`).
Node code(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('code', content, id: id, style: style, classes: classes);

/// Preformatted text block (`<pre>`).
Node pre(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('pre', content, id: id, style: style, classes: classes);

/// Keyboard input element (`<kbd>`).
Node kbd(Object content, {String? id, Style? style, String? classes}) =>
    _contentNode('kbd', content, id: id, style: style, classes: classes);

/// Abbreviation (`<abbr>`) with an expansion [title].
Node abbr(
  Object content, {
  required String title,
  String? id,
  Style? style,
  String? classes,
}) => _contentNode(
  'abbr',
  content,
  id: id,
  style: style,
  classes: classes,
  extra: {'title': title},
);

/// Machine-readable date/time (`<time>`).
Node time(
  Object content, {
  String? datetime,
  String? id,
  Style? style,
  String? classes,
}) => _contentNode(
  'time',
  content,
  id: id,
  style: style,
  classes: classes,
  extra: {'datetime': datetime},
);

/// Block quotation (`<blockquote>`).
Node blockquote(
  Object content, {
  String? cite,
  String? id,
  Style? style,
  String? classes,
}) => _contentNode(
  'blockquote',
  content,
  id: id,
  style: style,
  classes: classes,
  extra: {'cite': cite},
);

// SECTION: Containers & Semantic Structure

Node _containerNode(
  String tag, {
  String? id,
  String? classes,
  List<Node>? children,
  Style? style,
  String? role,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) {
  return Node(
    tag: tag,
    attrs: {
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data, aria: aria, role: role),
    },
    children: children,
  );
}

/// A generic container (`<div>`).
Node div({
  String? id,
  String? classes,
  List<Node>? children,
  Style? style,
  String? role,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) => _containerNode(
  'div',
  id: id,
  classes: classes,
  children: children,
  style: style,
  role: role,
  data: data,
  aria: aria,
);

/// A semantic section (`<section>`).
Node section({
  String? id,
  String? classes,
  List<Node>? children,
  Style? style,
  String? role,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) => _containerNode(
  'section',
  id: id,
  classes: classes,
  children: children,
  style: style,
  role: role,
  data: data,
  aria: aria,
);

/// The main content area (`<main>`).
Node main_({
  String? id,
  String? classes,
  List<Node>? children,
  Style? style,
  String? role,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) => _containerNode(
  'main',
  id: id,
  classes: classes,
  children: children,
  style: style,
  role: role,
  data: data,
  aria: aria,
);

/// A page or section header (`<header>`).
Node header({
  String? id,
  String? classes,
  List<Node>? children,
  Style? style,
  String? role,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) => _containerNode(
  'header',
  id: id,
  classes: classes,
  children: children,
  style: style,
  role: role,
  data: data,
  aria: aria,
);

/// A page or section footer (`<footer>`).
Node footer({
  String? id,
  String? classes,
  List<Node>? children,
  Style? style,
  String? role,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) => _containerNode(
  'footer',
  id: id,
  classes: classes,
  children: children,
  style: style,
  role: role,
  data: data,
  aria: aria,
);

/// A navigation container (`<nav>`).
Node nav({
  String? id,
  String? classes,
  List<Node>? children,
  Style? style,
  String? role,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) => _containerNode(
  'nav',
  id: id,
  classes: classes,
  children: children,
  style: style,
  role: role,
  data: data,
  aria: aria,
);

/// A self-contained article container (`<article>`).
Node article({
  String? id,
  String? classes,
  List<Node>? children,
  Style? style,
  String? role,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) => _containerNode(
  'article',
  id: id,
  classes: classes,
  children: children,
  style: style,
  role: role,
  data: data,
  aria: aria,
);

/// Complementary sidebar / callout content (`<aside>`).
Node aside({
  String? id,
  String? classes,
  List<Node>? children,
  Style? style,
  String? role,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) => _containerNode(
  'aside',
  id: id,
  classes: classes,
  children: children,
  style: style,
  role: role,
  data: data,
  aria: aria,
);

/// Self-contained media or diagram wrapper (`<figure>`).
Node figure({
  String? id,
  String? classes,
  List<Node>? children,
  Style? style,
}) => _containerNode(
  'figure',
  id: id,
  classes: classes,
  children: children,
  style: style,
);

/// Caption for a [figure] (`<figcaption>`).
Node figcaption(Object content, {String? id, String? classes, Style? style}) =>
    _contentNode('figcaption', content, id: id, classes: classes, style: style);

// SECTION: Disclosure & Dialog

/// Summary heading inside a [details] element (`<summary>`).
Node summary(Object content, {String? id, String? classes, Style? style}) =>
    _contentNode('summary', content, id: id, classes: classes, style: style);

/// Native collapsible disclosure widget (`<details>`).
Node details({
  String? summaryText,
  List<Node>? children,
  bool open = false,
  String? id,
  String? classes,
  Style? style,
  Map<String, String> data = const {},
}) {
  final allChildren = <Node>[
    if (summaryText != null) summary(summaryText),
    ...?children,
  ];
  return Node(
    tag: 'details',
    attrs: {
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data),
    },
    children: allChildren,
    boolAttrs: [if (open) 'open'],
  );
}

/// Native modal or non-modal dialog box (`<dialog>`).
Node dialog({
  List<Node>? children,
  bool open = false,
  String? id,
  String? classes,
  Style? style,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) {
  return Node(
    tag: 'dialog',
    attrs: {
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data, aria: aria),
    },
    children: children,
    boolAttrs: [if (open) 'open'],
  );
}

// SECTION: Lists & Description Lists

/// An unordered list (`<ul>`).
Node ul({
  List<Node>? children,
  String? id,
  String? classes,
  Style? style,
  Map<String, String> data = const {},
}) {
  return Node(
    tag: 'ul',
    attrs: {
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data),
    },
    children: children,
  );
}

/// An ordered list (`<ol>`).
Node ol({
  List<Node>? children,
  int? start,
  bool reversed = false,
  String? id,
  String? classes,
  Style? style,
  Map<String, String> data = const {},
}) {
  return Node(
    tag: 'ol',
    attrs: {
      'start': start?.toString(),
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data),
    },
    children: children,
    boolAttrs: [if (reversed) 'reversed'],
  );
}

/// A list item (`<li>`). Accepts a `String`, [Node], or `List<Node>`.
Node li(
  Object content, {
  int? value,
  String? id,
  Style? style,
  String? classes,
  Map<String, String> data = const {},
}) {
  return _contentNode(
    'li',
    content,
    id: id,
    style: style,
    classes: classes,
    extra: {'value': value?.toString()},
    data: data,
  );
}

/// A description list (`<dl>`) for key-value / term-definition pairs.
Node dl({String? id, String? classes, Style? style, List<Node>? children}) =>
    _containerNode(
      'dl',
      id: id,
      classes: classes,
      style: style,
      children: children,
    );

/// A description term (`<dt>`) inside a [dl].
Node dt(Object content, {String? id, String? classes, Style? style}) =>
    _contentNode('dt', content, id: id, classes: classes, style: style);

/// A description definition (`<dd>`) inside a [dl].
Node dd(Object content, {String? id, String? classes, Style? style}) =>
    _contentNode('dd', content, id: id, classes: classes, style: style);

// SECTION: Interactive

enum ButtonVariant { primary, secondary, floating, outline, danger, ghost }

Style _buttonVariantStyle(ButtonVariant v) => switch (v) {
  ButtonVariant.primary => const Style(
    backgroundColor: Colors.blue,
    color: Colors.white,
    padding: 10,
    borderRadius: 6,
    fontWeight: FontWeight.semibold,
  ),
  ButtonVariant.secondary => const Style(
    backgroundColor: Colors.lightGray,
    color: Colors.darkGray,
    padding: 10,
    borderRadius: 6,
  ),
  ButtonVariant.floating => Style(
    backgroundColor: Colors.white,
    color: Colors.blue,
    padding: 10,
    borderRadius: 24,
    border: '2px solid ${Colors.blue}',
  ),
  ButtonVariant.outline => Style(
    backgroundColor: Colors.transparent,
    color: Colors.blue,
    padding: 10,
    borderRadius: 6,
    border: '1px solid ${Colors.blue}',
    fontWeight: FontWeight.medium,
  ),
  ButtonVariant.danger => const Style(
    backgroundColor: Colors.red,
    color: Colors.white,
    padding: 10,
    borderRadius: 6,
    fontWeight: FontWeight.semibold,
  ),
  ButtonVariant.ghost => const Style(
    backgroundColor: Colors.transparent,
    color: Colors.darkGray,
    padding: 10,
    borderRadius: 6,
  ),
};

/// An anchor link (`<a>`). Supply [content] for plain text or [children] for rich nodes.
Node a({
  required String href,
  String? content,
  List<Node>? children,
  String? id,
  String? classes,
  String? target,
  String? rel,
  String? download,
  Style? style,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) {
  return Node(
    tag: 'a',
    content: content,
    children: children,
    attrs: {
      'href': href,
      'id': id,
      'class': classes,
      'target': target,
      'rel': rel,
      'download': download,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data, aria: aria),
    },
  );
}

/// A button (`<button>`). Use [variant] for opinionated visual styles.
/// Pass arbitrary `data-*` attributes via [data] and `aria-*` via [aria].
Node button(
  Object label, {
  String? id,
  String? type,
  String? classes,
  Style? style,
  ButtonVariant? variant,
  bool disabled = false,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) {
  final variantStyle = variant != null ? _buttonVariantStyle(variant) : null;
  final mergedStyle = variantStyle != null ? variantStyle.merge(style) : style;
  final (str, kids) = _resolveContent(label);
  return Node(
    tag: 'button',
    content: str,
    children: kids,
    attrs: {
      'type': type ?? 'button',
      'id': id,
      'class': classes,
      'style': _styleAttr(mergedStyle),
      ..._extraAttrs(data: data, aria: aria),
    },
    boolAttrs: [if (disabled) 'disabled'],
  );
}

// SECTION: Media & Embedded Content

/// An image (`<img>`).
Node img({
  required String src,
  String? alt,
  int? width,
  int? height,
  String? loading,
  String? id,
  String? classes,
  Style? style,
  Map<String, String> data = const {},
}) {
  return Node(
    tag: 'img',
    attrs: {
      'src': src,
      'alt': alt,
      'width': width?.toString(),
      'height': height?.toString(),
      'loading': loading,
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data),
    },
  );
}

/// A video player (`<video>`).
Node video({
  String? src,
  String? poster,
  int? width,
  int? height,
  bool controls = true,
  bool autoplay = false,
  bool loop = false,
  bool muted = false,
  bool playsinline = false,
  List<Node>? children,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'video',
    attrs: {
      'src': src,
      'poster': poster,
      'width': width?.toString(),
      'height': height?.toString(),
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
    },
    children: children,
    boolAttrs: [
      if (controls) 'controls',
      if (autoplay) 'autoplay',
      if (loop) 'loop',
      if (muted) 'muted',
      if (playsinline) 'playsinline',
    ],
  );
}

/// An audio player (`<audio>`).
Node audio({
  String? src,
  bool controls = true,
  bool autoplay = false,
  bool loop = false,
  bool muted = false,
  List<Node>? children,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'audio',
    attrs: {'src': src, 'id': id, 'class': classes, 'style': _styleAttr(style)},
    children: children,
    boolAttrs: [
      if (controls) 'controls',
      if (autoplay) 'autoplay',
      if (loop) 'loop',
      if (muted) 'muted',
    ],
  );
}

/// Media `<source>` element inside [video], [audio], or [picture] (void element).
Node source({
  required String src,
  String? type,
  String? media,
  String? srcset,
}) {
  return Node(
    tag: 'source',
    attrs: {'src': src, 'type': type, 'media': media, 'srcset': srcset},
  );
}

/// Responsive `<picture>` container wrapping [source] elements and a fallback [img].
Node picture({
  List<Node>? children,
  String? id,
  String? classes,
  Style? style,
}) => _containerNode(
  'picture',
  id: id,
  classes: classes,
  style: style,
  children: children,
);

/// An embedded frame (`<iframe>`).
Node iframe({
  required String src,
  String? title,
  int? width,
  int? height,
  String? loading,
  String? allow,
  bool allowfullscreen = false,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'iframe',
    attrs: {
      'src': src,
      'title': title,
      'width': width?.toString(),
      'height': height?.toString(),
      'loading': loading,
      'allow': allow,
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
    },
    boolAttrs: [if (allowfullscreen) 'allowfullscreen'],
  );
}

/// Native `<progress>` indicator.
Node progress({
  double? value,
  double? max,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'progress',
    attrs: {
      'value': value?.toString(),
      'max': max?.toString(),
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
    },
  );
}

/// Scalar gauge (`<meter>`).
Node meter({
  required double value,
  double? min,
  double? max,
  double? low,
  double? high,
  double? optimum,
  String? id,
  String? classes,
  Style? style,
}) {
  return Node(
    tag: 'meter',
    attrs: {
      'value': value.toString(),
      'min': min?.toString(),
      'max': max?.toString(),
      'low': low?.toString(),
      'high': high?.toString(),
      'optimum': optimum?.toString(),
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
    },
  );
}

/// A horizontal rule (`<hr>`).
Node hr({Style? style, String? classes}) {
  return Node(tag: 'hr', attrs: {'class': classes, 'style': _styleAttr(style)});
}

/// A line break (`<br>`).
Node br() => Node(tag: 'br');

/// Injects [html] as-is without any escaping.
/// UNSAFE — only use this with content you fully control.
/// Never pass user-supplied data to this function.
// ignore: non_constant_identifier_names
Node raw(String html) => Node.text(html, rawHtml: true);

// SECTION: Document Head & Scripting

/// Document `<meta>` tag (void element).
Node meta({
  String? name,
  String? property,
  String? content,
  String? charset,
  String? httpEquiv,
}) {
  return Node(
    tag: 'meta',
    attrs: {
      'charset': charset,
      'name': name,
      'property': property,
      'http-equiv': httpEquiv,
      'content': content,
    },
  );
}

/// Document `<link>` tag (void element), e.g. stylesheets, icons, preconnect.
Node linkTag({
  required String rel,
  required String href,
  String? type,
  String? media,
  String? sizes,
  bool crossorigin = false,
}) {
  return Node(
    tag: 'link',
    attrs: {
      'rel': rel,
      'href': href,
      'type': type,
      'media': media,
      'sizes': sizes,
    },
    boolAttrs: [if (crossorigin) 'crossorigin'],
  );
}

/// External or inline `<script>` tag.
/// Inline [content] is emitted without HTML entity escaping (while preventing `</script>` breakout).
Node script({
  String? src,
  String? content,
  String? type,
  bool defer = false,
  bool async = false,
}) {
  final safeInline = content?.replaceAllMapped(
    RegExp(r'</script', caseSensitive: false),
    (m) => '<\\/${m[0]!.substring(2)}',
  );
  return Node(
    tag: 'script',
    content: safeInline,
    rawHtml: safeInline != null,
    attrs: {'src': src, 'type': type},
    boolAttrs: [if (defer) 'defer', if (async) 'async'],
  );
}

// SECTION: Forms

/// A form container (`<form>`).
Node form({
  String? action,
  String? method,
  String? enctype,
  String? id,
  String? classes,
  Style? style,
  List<Node>? children,
  Map<String, String> data = const {},
}) {
  return Node(
    tag: 'form',
    attrs: {
      'action': action,
      'method': method,
      'enctype': enctype,
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data),
    },
    children: children,
  );
}

/// A form input (void element — no children).
/// Pass arbitrary data-* attributes via [data].
Node input({
  String type = 'text',
  String? name,
  String? id,
  String? value,
  String? placeholder,
  String? min,
  String? max,
  String? step,
  String? pattern,
  String? accept,
  String? autocomplete,
  String? classes,
  Style? style,
  bool required = false,
  bool disabled = false,
  bool readonly = false,
  bool checked = false,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) {
  return Node(
    tag: 'input',
    attrs: {
      'type': type,
      'name': name,
      'id': id,
      'value': value,
      'placeholder': placeholder,
      'min': min,
      'max': max,
      'step': step,
      'pattern': pattern,
      'accept': accept,
      'autocomplete': autocomplete,
      'class': classes,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data, aria: aria),
    },
    boolAttrs: [
      if (required) 'required',
      if (disabled) 'disabled',
      if (readonly) 'readonly',
      if (checked) 'checked',
    ],
  );
}

/// A multi-line text input.
/// Pass arbitrary data-* attributes via [data].
Node textarea({
  String? name,
  String? id,
  String? placeholder,
  int? rows,
  int? cols,
  String? content,
  String? classes,
  Style? style,
  bool required = false,
  bool disabled = false,
  bool readonly = false,
  Map<String, String> data = const {},
  Map<String, String> aria = const {},
}) {
  return Node(
    tag: 'textarea',
    content: content,
    attrs: {
      'name': name,
      'id': id,
      'placeholder': placeholder,
      'rows': rows?.toString(),
      'cols': cols?.toString(),
      'class': classes,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data, aria: aria),
    },
    boolAttrs: [
      if (required) 'required',
      if (disabled) 'disabled',
      if (readonly) 'readonly',
    ],
  );
}

/// A dropdown selector.
Node select({
  String? name,
  String? id,
  String? classes,
  Style? style,
  List<Node>? children,
  bool required = false,
  bool disabled = false,
  bool multiple = false,
  Map<String, String> data = const {},
}) {
  return Node(
    tag: 'select',
    attrs: {
      'name': name,
      'id': id,
      'class': classes,
      'style': _styleAttr(style),
      ..._extraAttrs(data: data),
    },
    children: children,
    boolAttrs: [
      if (required) 'required',
      if (disabled) 'disabled',
      if (multiple) 'multiple',
    ],
  );
}

/// An option inside a [select].
Node option({
  required String value,
  required String content,
  bool selected = false,
  bool disabled = false,
}) {
  return Node(
    tag: 'option',
    content: content,
    attrs: {'value': value},
    boolAttrs: [if (selected) 'selected', if (disabled) 'disabled'],
  );
}

/// A grouped set of [option]s inside a [select].
Node optgroup({
  required String label,
  List<Node>? children,
  bool disabled = false,
}) {
  return Node(
    tag: 'optgroup',
    attrs: {'label': label},
    children: children,
    boolAttrs: [if (disabled) 'disabled'],
  );
}

/// A labelled group of form controls.
Node fieldset({
  String? id,
  String? classes,
  Style? style,
  List<Node>? children,
  bool disabled = false,
}) {
  return Node(
    tag: 'fieldset',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(style)},
    children: children,
    boolAttrs: [if (disabled) 'disabled'],
  );
}

/// A caption for a [fieldset].
Node legend(String content, {String? classes, Style? style}) {
  return Node(
    tag: 'legend',
    content: content,
    attrs: {'class': classes, 'style': _styleAttr(style)},
  );
}

/// A form label. Use [htmlFor] to associate it with an input's id.
/// Supply either [content] for plain text or [children] for richer markup.
Node label({
  String? htmlFor,
  String? content,
  String? classes,
  Style? style,
  List<Node>? children,
}) {
  return Node(
    tag: 'label',
    content: content,
    attrs: {'for': htmlFor, 'class': classes, 'style': _styleAttr(style)},
    children: children,
  );
}

// SECTION: Tables

/// A table.
Node table({String? id, String? classes, Style? style, List<Node>? children}) {
  return Node(
    tag: 'table',
    attrs: {'id': id, 'class': classes, 'style': _styleAttr(style)},
    children: children,
  );
}

/// A table caption (rendered above the table).
Node caption(String content, {String? classes, Style? style}) {
  return Node(
    tag: 'caption',
    content: content,
    attrs: {'class': classes, 'style': _styleAttr(style)},
  );
}

/// A table header group.
Node thead({String? classes, Style? style, List<Node>? children}) {
  return Node(
    tag: 'thead',
    attrs: {'class': classes, 'style': _styleAttr(style)},
    children: children,
  );
}

/// A table body group.
Node tbody({String? classes, Style? style, List<Node>? children}) {
  return Node(
    tag: 'tbody',
    attrs: {'class': classes, 'style': _styleAttr(style)},
    children: children,
  );
}

/// A table footer group.
Node tfoot({String? classes, Style? style, List<Node>? children}) {
  return Node(
    tag: 'tfoot',
    attrs: {'class': classes, 'style': _styleAttr(style)},
    children: children,
  );
}

/// A table row.
Node tr({String? classes, Style? style, List<Node>? children}) {
  return Node(
    tag: 'tr',
    attrs: {'class': classes, 'style': _styleAttr(style)},
    children: children,
  );
}

enum Scope { col, row, colgroup, rowgroup }

/// A table header cell. Use [scope] to declare what it headers.
Node th({
  String? content,
  int? colspan,
  int? rowspan,
  Scope? scope,
  String? classes,
  Style? style,
  List<Node>? children,
}) {
  return Node(
    tag: 'th',
    content: content,
    attrs: {
      'colspan': colspan?.toString(),
      'rowspan': rowspan?.toString(),
      'scope': scope?.name,
      'class': classes,
      'style': _styleAttr(style),
    },
    children: children,
  );
}

/// A table data cell.
Node td({
  String? content,
  int? colspan,
  int? rowspan,
  String? classes,
  Style? style,
  List<Node>? children,
}) {
  return Node(
    tag: 'td',
    content: content,
    attrs: {
      'colspan': colspan?.toString(),
      'rowspan': rowspan?.toString(),
      'class': classes,
      'style': _styleAttr(style),
    },
    children: children,
  );
}

/// A group of columns — lets you apply styles to whole columns at once.
Node colgroup({String? classes, Style? style, List<Node>? children}) {
  return Node(
    tag: 'colgroup',
    attrs: {'class': classes, 'style': _styleAttr(style)},
    children: children,
  );
}

/// A single column definition inside a [colgroup] (void element).
Node col({int? span, String? classes, Style? style}) {
  return Node(
    tag: 'col',
    attrs: {
      'span': span?.toString(),
      'class': classes,
      'style': _styleAttr(style),
    },
  );
}
