/// A lightweight, immutable-by-convention representation of an HTML/SVG element,
/// text node, comment, or transparent fragment.
class Node {
  /// The HTML or SVG tag name (e.g. `'div'`, `'p'`, `'svg'`), or `''` for text,
  /// comment, and fragment nodes.
  final String tag;

  /// Optional text content (or raw markup when [rawHtml] is `true`), or comment
  /// text when [isComment] is `true`.
  final String? content;

  /// Optional ordered child nodes rendered inside this element or fragment.
  final List<Node>? children;

  /// Key-value HTML/SVG attributes with null and empty values filtered out.
  final Map<String, String> attrs;

  /// Standalone boolean attributes (e.g. `'disabled'`, `'open'`, `'checked'`).
  final List<String> boolAttrs;

  /// When `true`, [content] is emitted verbatim without HTML entity escaping.
  final bool rawHtml;

  /// When `true`, this node represents an HTML comment (`<!-- ... -->`).
  final bool isComment;

  /// Creates an element [Node] with the given [tag], [content], [children],
  /// [attrs], and [boolAttrs].
  Node({
    required this.tag,
    this.content,
    this.children,
    Map<String, String?>? attrs,
    List<String>? boolAttrs,
    this.rawHtml = false,
  }) : attrs = (attrs ?? {}).entries
           .where((e) => e.value != null && e.value!.isNotEmpty)
           .fold<Map<String, String>>({}, (prev, curr) {
             prev[curr.key] = curr.value!;
             return prev;
           }),
       boolAttrs = boolAttrs ?? const [],
       isComment = false;

  /// Creates an unwrapped text node (or raw HTML fragment when [rawHtml] is `true`).
  const Node.text(String this.content, {this.rawHtml = false})
    : tag = '',
      children = null,
      attrs = const {},
      boolAttrs = const [],
      isComment = false;

  /// Creates a transparent grouping of [children] rendered without a wrapper tag.
  const Node.fragment(List<Node> this.children)
    : tag = '',
      content = null,
      attrs = const {},
      boolAttrs = const [],
      rawHtml = false,
      isComment = false;

  /// Creates an HTML comment node (`<!-- ... -->`).
  const Node.comment(String this.content)
    : tag = '',
      children = null,
      attrs = const {},
      boolAttrs = const [],
      rawHtml = false,
      isComment = true;

  /// True when this node is an unwrapped text or raw HTML node.
  bool get isText => tag.isEmpty && !isComment && content != null;

  /// True when this node is a transparent fragment grouping child nodes.
  bool get isFragment => tag.isEmpty && !isComment && content == null;
}
