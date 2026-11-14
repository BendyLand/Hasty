import 'package:hasty/src/layout.dart';
import 'package:hasty/src/node.dart';
import 'package:hasty/src/style.dart';
import 'package:hasty/src/tags.dart';

// SECTION: Navigation

/// A link item for use inside [navBar].
Node navLink({
  required String label,
  required String href,
  String? classes,
  Style? style,
}) {
  return a(href: href, content: label, classes: classes, style: style);
}

/// A horizontal navigation bar containing [navLink] (or other) items.
/// Renders as a `<nav>` with a flex-row layout and a default gap between items.
Node navBar({
  required List<Node> links,
  String? id,
  String? classes,
  Style? style,
}) {
  const base = Style(
    display: Display.flex,
    flexDirection: FlexDirection.row,
    alignItems: CrossAxisAlignment.center,
    gap: 16,
  );
  return Node(
    tag: 'nav',
    attrs: {'id': id, 'class': classes, 'style': base.merge(style).inlineStyle},
    children: links,
  );
}

/// A single item inside a [breadcrumb] navigation trail.
class BreadcrumbItem {
  final String label;
  final String? href;
  const BreadcrumbItem(this.label, {this.href});
}

/// Accessible breadcrumb trail (`<nav aria-label="Breadcrumb">`).
/// The final item (or any item without an [href]) is rendered as current text.
Node breadcrumb({
  required List<BreadcrumbItem> items,
  String separator = '/',
  String? id,
  String? classes,
  Style? style,
}) {
  final nodes = <Node>[];
  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    final isLast = i == items.length - 1;
    if (!isLast && item.href != null) {
      nodes.add(
        a(
          href: item.href!,
          content: item.label,
          style: const Style(
            color: Colors.indigo,
            textDecoration: TextDecoration.none,
          ),
        ),
      );
    } else {
      nodes.add(
        span(
          item.label,
          aria: isLast ? const {'current': 'page'} : const {},
          style: Style(
            color: Colors.darkGray,
            fontWeight: isLast ? FontWeight.semibold : FontWeight.normal,
          ),
        ),
      );
    }
    if (!isLast) {
      nodes.add(span(separator, style: const Style(color: Colors.gray)));
    }
  }
  return nav(
    id: id,
    classes: classes,
    aria: const {'label': 'Breadcrumb'},
    style: const Style(
      display: Display.flex,
      gap: 8,
      fontSize: 14,
    ).merge(style),
    children: nodes,
  );
}

// SECTION: Card

/// A layout container that wraps [children] in a styled box.
/// Use [padding] and [backgroundColor] for quick visual customisation;
/// any further overrides can be passed via [style].
Node card({
  List<Node>? children,
  Style? style,
  double padding = 16,
  Color? backgroundColor,
  String? id,
  String? classes,
}) {
  final base = Style(
    padding: padding,
    borderRadius: 8,
    backgroundColor: backgroundColor,
  );
  return Node(
    tag: 'div',
    attrs: {'id': id, 'class': classes, 'style': base.merge(style).inlineStyle},
    children: children,
  );
}

// SECTION: Badge

enum BadgeVariant { solid, subtle, outline }

/// An inline status chip displaying [label] styled with [color] and [variant].
Node badge(
  String label, {
  required Color color,
  BadgeVariant variant = BadgeVariant.solid,
  String? id,
  String? classes,
  Style? style,
}) {
  final base = switch (variant) {
    BadgeVariant.solid => Style(
      backgroundColor: color,
      color: Colors.white,
      paddingTop: 3,
      paddingBottom: 3,
      paddingLeft: 8,
      paddingRight: 8,
      borderRadius: 12,
      fontSize: 12,
      fontWeight: FontWeight.semibold,
      display: Display.inlineBlock,
    ),
    BadgeVariant.subtle => Style(
      backgroundColor: color.withOpacity(0.15),
      color: color,
      paddingTop: 3,
      paddingBottom: 3,
      paddingLeft: 8,
      paddingRight: 8,
      borderRadius: 12,
      fontSize: 12,
      fontWeight: FontWeight.semibold,
      display: Display.inlineBlock,
    ),
    BadgeVariant.outline => Style(
      backgroundColor: Colors.transparent,
      color: color,
      border: '1px solid $color',
      paddingTop: 2,
      paddingBottom: 2,
      paddingLeft: 8,
      paddingRight: 8,
      borderRadius: 12,
      fontSize: 12,
      fontWeight: FontWeight.semibold,
      display: Display.inlineBlock,
    ),
  };
  return Node(
    tag: 'span',
    content: label,
    attrs: {'id': id, 'class': classes, 'style': base.merge(style).inlineStyle},
  );
}

// SECTION: StatCard

/// A compound card displaying an [icon], a large [value] string, and a
/// [label] caption on a coloured background. Uses [card] internally.
Node statCard({
  required String icon,
  required String value,
  required String label,
  required Color color,
  String? id,
  String? classes,
  Style? style,
}) {
  return card(
    id: id,
    classes: classes,
    backgroundColor: color,
    style: style,
    children: [
      vStack(
        style: const Style(gap: 4),
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          text(
            icon,
            style: const Style(fontSize: 28, textAlign: TextAlign.center),
          ),
          text(
            value,
            kind: TextKind.h3,
            style: const Style(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
          ),
          text(
            label,
            kind: TextKind.caption,
            style: const Style(
              color: Colors.white,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    ],
  );
}

// SECTION: Alert / Callout

enum AlertVariant { info, success, warning, error }

(Color, String) _alertDefaults(AlertVariant variant) => switch (variant) {
  AlertVariant.info => (Colors.blue, 'ℹ️'),
  AlertVariant.success => (Colors.green, '✅'),
  AlertVariant.warning => (Colors.amber, '⚠️'),
  AlertVariant.error => (Colors.red, '⛔'),
};

/// Contextual callout banner for informational, success, warning, or error messages.
Node alert(
  String message, {
  String? title,
  AlertVariant variant = AlertVariant.info,
  String? icon,
  String? id,
  String? classes,
  Style? style,
}) {
  final (accent, defaultIcon) = _alertDefaults(variant);
  final resolvedIcon = icon ?? defaultIcon;
  final base = Style(
    backgroundColor: accent.withOpacity(0.1),
    borderLeft: '4px solid $accent',
    borderRadius: 6,
    padding: 14,
    color: Colors.darkGray,
  );
  return div(
    id: id,
    classes: classes,
    role: 'alert',
    style: base.merge(style),
    children: [
      hStack(
        crossAxisAlignment: CrossAxisAlignment.start,
        style: const Style(gap: 12),
        children: [
          span(resolvedIcon, style: const Style(fontSize: 18)),
          vStack(
            style: const Style(gap: 4, flex: '1'),
            children: [
              if (title != null)
                strong(
                  title,
                  style: const Style(
                    fontWeight: FontWeight.semibold,
                    color: Colors.black,
                  ),
                ),
              p(message, style: const Style(margin: 0)),
            ],
          ),
        ],
      ),
    ],
  );
}

// SECTION: Accordion

/// A collapsible item built on native HTML `<details>` and `<summary>` (zero JS required).
Node accordionItem({
  required String title,
  required List<Node> children,
  bool open = false,
  String? id,
  String? classes,
  Style? style,
}) {
  final base = Style(
    border: '1px solid ${Colors.lightGray}',
    borderRadius: 8,
    padding: 12,
    backgroundColor: Colors.white,
  );
  return details(
    id: id,
    classes: classes,
    open: open,
    style: base.merge(style),
    children: [
      summary(
        title,
        style: const Style(
          fontWeight: FontWeight.semibold,
          cursor: Cursor.pointer,
        ),
      ),
      div(
        style: const Style(paddingTop: 10, color: Colors.darkGray),
        children: children,
      ),
    ],
  );
}

/// Vertical stack of [accordionItem]s with consistent spacing.
Node accordion({
  required List<Node> items,
  double gap = 8,
  String? id,
  String? classes,
  Style? style,
}) {
  return vStack(
    id: id,
    classes: classes,
    style: Style(gap: gap).merge(style),
    children: items,
  );
}

// SECTION: Hero Section

/// Prominent page hero banner with optional [eyebrow] badge, [title],
/// [subtitle], and call-to-action [actions].
Node heroSection({
  required String title,
  String? subtitle,
  String? eyebrow,
  Color accentColor = Colors.indigo,
  List<Node>? actions,
  CrossAxisAlignment alignment = CrossAxisAlignment.center,
  String? id,
  String? classes,
  Style? style,
}) {
  final textAlignment = alignment == CrossAxisAlignment.center
      ? TextAlign.center
      : alignment == CrossAxisAlignment.end
      ? TextAlign.right
      : TextAlign.left;
  final actionMainAlign = alignment == CrossAxisAlignment.center
      ? MainAxisAlignment.center
      : alignment == CrossAxisAlignment.end
      ? MainAxisAlignment.end
      : MainAxisAlignment.start;

  return section(
    id: id,
    classes: classes,
    style: const Style(paddingTop: 48, paddingBottom: 48).merge(style),
    children: [
      vStack(
        crossAxisAlignment: alignment,
        style: const Style(gap: 16),
        children: [
          if (eyebrow != null)
            badge(eyebrow, color: accentColor, variant: BadgeVariant.subtle),
          h1(
            title,
            style: Style(
              fontSize: 40,
              fontWeight: FontWeight.extrabold,
              color: Colors.black,
              margin: 0,
              textAlign: textAlignment,
            ),
          ),
          if (subtitle != null)
            p(
              subtitle,
              style: Style(
                fontSize: 18,
                color: Colors.gray,
                maxWidth: 640,
                margin: 0,
                textAlign: textAlignment,
              ),
            ),
          if (actions != null && actions.isNotEmpty)
            wrap(gap: 12, alignment: actionMainAlign, children: actions),
        ],
      ),
    ],
  );
}

// SECTION: Avatar

/// Circular user/brand avatar showing either an [imageUrl] or fallback [initials].
Node avatar({
  String? imageUrl,
  String? initials,
  String? alt,
  double size = 40,
  Color backgroundColor = Colors.indigo,
  Color textColor = Colors.white,
  String? id,
  String? classes,
  Style? style,
}) {
  final radius = size / 2;
  if (imageUrl != null) {
    final base = Style(
      width: size,
      height: size,
      borderRadius: radius,
      objectFit: ObjectFit.cover,
      display: Display.inlineBlock,
    );
    return img(
      src: imageUrl,
      alt: alt ?? initials ?? 'Avatar',
      id: id,
      classes: classes,
      style: base.merge(style),
    );
  }
  final base = Style(
    width: size,
    height: size,
    borderRadius: radius,
    backgroundColor: backgroundColor,
    color: textColor,
    fontSize: (size * 0.4).roundToDouble(),
    fontWeight: FontWeight.semibold,
  );
  return center(
    id: id,
    classes: classes,
    style: base.merge(style),
    child: span(initials ?? '?'),
  );
}

// SECTION: Progress Bar

/// Visual horizontal progress bar with optional [label] and percentage readout.
Node progressBar({
  required double value,
  double max = 100,
  Color color = Colors.indigo,
  Color trackColor = Colors.lightGray,
  double height = 8,
  String? label,
  bool showPercentage = false,
  String? id,
  String? classes,
  Style? style,
}) {
  final pct = max <= 0 ? 0.0 : ((value / max) * 100).clamp(0.0, 100.0);
  final pctRounded = pct.round();

  final barTrack = div(
    role: 'progressbar',
    aria: {
      'valuenow': value.toString(),
      'valuemin': '0',
      'valuemax': max.toString(),
      'label': ?label,
    },
    style: Style(
      backgroundColor: trackColor,
      borderRadius: height / 2,
      height: height,
      overflow: 'hidden',
    ),
    children: [
      Node(
        tag: 'div',
        attrs: {
          'style':
              'width: $pct%; height: 100%; background-color: $color; border-radius: ${height / 2}px',
        },
      ),
    ],
  );

  if (label == null && !showPercentage) {
    return div(id: id, classes: classes, style: style, children: [barTrack]);
  }

  return vStack(
    id: id,
    classes: classes,
    style: const Style(gap: 6).merge(style),
    children: [
      hStack(
        children: [
          if (label != null)
            span(
              label,
              style: const Style(
                fontSize: 13,
                fontWeight: FontWeight.medium,
                color: Colors.darkGray,
              ),
            ),
          spacer(),
          if (showPercentage)
            span(
              '$pctRounded%',
              style: const Style(fontSize: 12, color: Colors.gray),
            ),
        ],
      ),
      barTrack,
    ],
  );
}

// SECTION: Code Block

/// Pre-styled syntax/terminal code card with optional [filename] or [language] header.
Node codeBlock(
  String source, {
  String? language,
  String? filename,
  String? id,
  String? classes,
  Style? style,
}) {
  final codeNode = code(
    source,
    classes: language != null ? 'language-$language' : null,
    style: const Style(
      fontFamily: 'monospace',
      fontSize: 13,
      color: Colors.offWhite,
    ),
  );

  final preNode = pre(
    codeNode,
    style: const Style(
      margin: 0,
      padding: 16,
      overflowX: 'auto',
      lineHeight: 1.6,
    ),
  );

  final headerLabel = filename ?? language;
  return div(
    id: id,
    classes: classes,
    style: const Style(
      backgroundColor: Colors.slate,
      borderRadius: 8,
      overflow: 'hidden',
    ).merge(style),
    children: [
      if (headerLabel != null)
        div(
          style: Style(
            paddingTop: 8,
            paddingBottom: 8,
            paddingLeft: 16,
            paddingRight: 16,
            borderBottom: '1px solid ${Colors.darkGray}',
            fontSize: 12,
            fontFamily: 'monospace',
            color: Colors.lightGray,
          ),
          children: [span(headerLabel)],
        ),
      preNode,
    ],
  );
}
