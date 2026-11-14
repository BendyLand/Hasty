class Node {
  final String tag;
  final String? content;
  final List<Node>? children;
  final Map<String, String> attrs;
  final List<String> boolAttrs;
  final bool rawHtml;
  final bool isComment;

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

  /// Creates an unwrapped text node (or raw HTML fragment when [rawHtml] is true).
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
