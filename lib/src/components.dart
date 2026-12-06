import 'package:hasty/src/layout.dart';
import 'package:hasty/src/markdown.dart';
import 'package:hasty/src/node.dart';
import 'package:hasty/src/style.dart';
import 'package:hasty/src/stylesheet.dart';
import 'package:hasty/src/tags.dart';

// SECTION: Navigation & Accessibility

/// Accessible keyboard skip-navigation link (`<a href="#main">`) placed at the
/// top of a page shell.
Node skipLink({
  String targetId = 'main',
  String label = 'Skip to main content',
  String? id,
  String? classes,
  Style? style,
}) {
  final normalizedHref = targetId.startsWith('#') ? targetId : '#$targetId';
  const base = Style(
    display: Display.inlineBlock,
    paddingTop: 8,
    paddingBottom: 8,
    paddingLeft: 14,
    paddingRight: 14,
    backgroundColor: Colors.indigo,
    color: Colors.white,
    borderRadius: 6,
    fontSize: 13,
    fontWeight: FontWeight.semibold,
    textDecoration: TextDecoration.none,
  );
  return a(
    href: normalizedHref,
    content: label,
    id: id,
    classes: classes ?? 'skip-link',
    style: base.merge(style),
  );
}

/// A link item for use inside [navBar].
Node navLink({
  required Object label,
  required String href,
  bool active = false,
  String? classes,
  Style? style,
}) {
  return a(
    href: href,
    content: label,
    classes: classes,
    aria: active ? const {'current': 'page'} : const {},
    style: style,
  );
}

/// A horizontal navigation bar containing [navLink] (or other) items.
/// Renders as a `<nav>` with a flex-row layout and a default gap between items.
Node navBar({
  required List<Node> links,
  String? id,
  String? classes,
  String ariaLabel = 'Primary',
  Style? style,
}) {
  const base = Style(
    display: Display.flex,
    flexDirection: FlexDirection.row,
    alignItems: CrossAxisAlignment.center,
    gap: 16,
  );
  return nav(
    id: id,
    classes: classes,
    aria: {'label': ariaLabel},
    style: base.merge(style),
    children: links,
  );
}

/// A single item inside a [breadcrumb] navigation trail.
class BreadcrumbItem {
  /// Visible label text for this crumb.
  final String label;

  /// Optional destination URL (omitted on the current/final page).
  final String? href;

  /// Creates a [BreadcrumbItem].
  const BreadcrumbItem(this.label, {this.href});
}

/// Accessible breadcrumb trail (`<nav aria-label="Breadcrumb">`).
/// The final item (or any item without a [BreadcrumbItem.href]) is rendered as current text.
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
      nodes.add(
        span(
          separator,
          aria: const {'hidden': 'true'},
          style: const Style(color: Colors.gray),
        ),
      );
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

// SECTION: Table of Contents & Pagination

/// Accessible `<nav aria-label="Table of contents">` built directly from
/// [MarkdownHeading] entries returned by [extractHeadings].
Node tableOfContents(
  List<MarkdownHeading> headings, {
  String? title = 'On this page',
  int minLevel = 2,
  int maxLevel = 3,
  String? id,
  String? classes,
  Style? style,
}) {
  final filtered = headings
      .where(
        (h) => h.level >= minLevel && h.level <= maxLevel && h.id.isNotEmpty,
      )
      .toList();

  final items = filtered.map((h) {
    final indentPx = (h.level - minLevel) * 14;
    return li(
      a(
        href: '#${h.id}',
        content: h.text,
        style: const Style(
          color: Colors.darkGray,
          textDecoration: TextDecoration.none,
          fontSize: 14,
        ),
      ),
      style: Style(paddingLeft: indentPx > 0 ? indentPx : null),
    );
  }).toList();

  return nav(
    id: id,
    classes: classes,
    aria: const {'label': 'Table of contents'},
    style: const Style(fontSize: 14).merge(style),
    children: [
      if (title != null && title.isNotEmpty)
        strong(
          title,
          style: const Style(
            display: Display.block,
            fontSize: 12,
            textTransform: TextTransform.uppercase,
            letterSpacing: 0.6,
            color: Colors.gray,
            marginBottom: 10,
          ),
        ),
      ul(
        style: const Style(
          listStyle: 'none',
          padding: 0,
          margin: 0,
          display: Display.flex,
          flexDirection: FlexDirection.column,
          gap: 6,
        ),
        children: items,
      ),
    ],
  );
}

/// Accessible `<nav aria-label="Pagination">` bar for multi-page archives and blogs.
Node pagination({
  required int currentPage,
  required int totalPages,
  required String Function(int page) hrefBuilder,
  String previousLabel = '← Previous',
  String nextLabel = 'Next →',
  String? id,
  String? classes,
  Style? style,
}) {
  final clampedTotal = totalPages < 1 ? 1 : totalPages;
  final clampedCurrent = currentPage.clamp(1, clampedTotal);

  const linkBase = Style(
    display: Display.inlineBlock,
    paddingTop: 6,
    paddingBottom: 6,
    paddingLeft: 12,
    paddingRight: 12,
    borderRadius: 6,
    fontSize: 14,
    textDecoration: TextDecoration.none,
    border: '1px solid #d1d5db',
    color: Colors.darkGray,
    backgroundColor: Colors.white,
  );

  final activeStyle = linkBase.copyWith(
    backgroundColor: Colors.indigo,
    color: Colors.white,
    border: '1px solid ${Colors.indigo}',
    fontWeight: FontWeight.semibold,
  );

  final disabledStyle = linkBase.copyWith(
    color: Colors.gray,
    opacity: 0.5,
    cursor: Cursor.notAllowed,
  );

  final children = <Node>[
    if (clampedCurrent > 1)
      a(
        href: hrefBuilder(clampedCurrent - 1),
        content: previousLabel,
        aria: const {'label': 'Previous page'},
        style: linkBase,
      )
    else
      span(
        previousLabel,
        aria: const {'disabled': 'true'},
        style: disabledStyle,
      ),
    for (var page = 1; page <= clampedTotal; page++)
      a(
        href: hrefBuilder(page),
        content: '$page',
        aria: {
          'label': 'Page $page',
          if (page == clampedCurrent) 'current': 'page',
        },
        style: page == clampedCurrent ? activeStyle : linkBase,
      ),
    if (clampedCurrent < clampedTotal)
      a(
        href: hrefBuilder(clampedCurrent + 1),
        content: nextLabel,
        aria: const {'label': 'Next page'},
        style: linkBase,
      )
    else
      span(nextLabel, aria: const {'disabled': 'true'}, style: disabledStyle),
  ];

  return nav(
    id: id,
    classes: classes,
    aria: const {'label': 'Pagination'},
    style: const Style(
      display: Display.flex,
      flexWrap: FlexWrap.wrap,
      alignItems: CrossAxisAlignment.center,
      gap: 8,
    ).merge(style),
    children: children,
  );
}

// SECTION: Zero-JS CSS Tabs

/// A single tab panel definition inside [tabs].
class TabItem {
  /// Tab button label.
  final String label;

  /// Content rendered when this tab is selected.
  final Node content;

  /// Optional custom DOM `id` base for this tab.
  final String? id;

  /// Creates a [TabItem].
  const TabItem({required this.label, required this.content, this.id});
}

/// Generates the companion [StyleSheet] rules enabling zero-JavaScript tab
/// switching for a [tabs] component with matching [groupName].
StyleSheet tabsStyleSheet({
  String groupName = 'tabs',
  int maxTabs = 8,
  Color accentColor = Colors.indigo,
}) {
  final rules = <CssRule>[
    CssRule(
      '.hasty-tabs-$groupName',
      const Style(display: Display.flex, flexWrap: FlexWrap.wrap),
    ),
    CssRule(
      '.hasty-tabs-$groupName > input[type="radio"]',
      const Style(
        position: Position.absolute,
        opacity: 0,
        pointerEvents: PointerEvents.none,
      ),
    ),
    CssRule(
      '.hasty-tabs-$groupName > label',
      Style(
        paddingTop: 8,
        paddingBottom: 8,
        paddingLeft: 16,
        paddingRight: 16,
        cursor: Cursor.pointer,
        fontWeight: FontWeight.medium,
        color: Colors.gray,
        borderBottom: '2px solid transparent',
      ),
    ),
    CssRule(
      '.hasty-tabs-$groupName > input[type="radio"]:checked + label',
      Style(
        color: accentColor,
        fontWeight: FontWeight.semibold,
        borderBottom: '2px solid $accentColor',
      ),
    ),
    CssRule(
      '.hasty-tabs-$groupName > .hasty-tab-panel',
      const Style(
        display: Display.none,
        width: CssSize.full,
        paddingTop: 16,
        custom: {'order': '99'},
      ),
    ),
    for (var idx = 0; idx < maxTabs; idx++)
      CssRule(
        '#$groupName-input-$idx:checked ~ #$groupName-panel-$idx',
        const Style(display: Display.block),
      ),
  ];
  return StyleSheet(rules: rules);
}

/// Zero-JavaScript accessible tab group built on native `<input type="radio">`
/// and `<label>` sibling selectors. Pair with [tabsStyleSheet] in your page
/// or site [StyleSheet].
Node tabs({
  required List<TabItem> items,
  String groupName = 'tabs',
  int initialIndex = 0,
  String? id,
  String? classes,
  Style? style,
}) {
  final children = <Node>[];
  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    final inputId = item.id ?? '$groupName-input-$i';
    children.add(
      input(
        type: 'radio',
        name: groupName,
        id: inputId,
        checked: i == initialIndex,
      ),
    );
    children.add(label(htmlFor: inputId, content: item.label));
  }
  for (var i = 0; i < items.length; i++) {
    children.add(
      div(
        id: '$groupName-panel-$i',
        classes: 'hasty-tab-panel',
        role: 'tabpanel',
        children: [items[i].content],
      ),
    );
  }
  final combinedClass = classes != null
      ? 'hasty-tabs-$groupName $classes'
      : 'hasty-tabs-$groupName';
  return div(id: id, classes: combinedClass, style: style, children: children);
}

// SECTION: Card

/// A layout container that wraps [children] in a styled box.
/// Use [padding] and [backgroundColor] for quick visual customisation;
/// any further overrides can be passed via [style].
Node card({
  List<Node>? children,
  Style? style,
  Object padding = 16,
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

/// Visual variants for [badge].
enum BadgeVariant {
  /// High-emphasis filled pill badge.
  solid,

  /// Soft translucent tinted pill badge.
  subtle,

  /// Outlined transparent pill badge.
  outline,
}

/// An inline status chip displaying [label] styled with [color] and [variant].
Node badge(
  Object label, {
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
  return span(label, id: id, classes: classes, style: base.merge(style));
}

// SECTION: StatCard

/// A compound card displaying an [icon], a large [value] string, and a
/// [label] caption on a coloured background. Uses [card] internally.
Node statCard({
  required Object icon,
  required Object value,
  required Object label,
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

/// Contextual semantic tone for [alert].
enum AlertVariant {
  /// Informational blue banner.
  info,

  /// Positive green confirmation banner.
  success,

  /// Caution amber warning banner.
  warning,

  /// Critical red error banner.
  error,
}

(Color, String) _alertDefaults(AlertVariant variant) => switch (variant) {
  AlertVariant.info => (Colors.blue, 'ℹ️'),
  AlertVariant.success => (Colors.green, '✅'),
  AlertVariant.warning => (Colors.amber, '⚠️'),
  AlertVariant.error => (Colors.red, '⛔'),
};

/// Contextual callout banner for informational, success, warning, or error messages.
/// [message] and [title] may be plain `String`s, single [Node]s, or `List<Node>`s.
Node alert(
  Object message, {
  Object? title,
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
          span(
            resolvedIcon,
            aria: const {'hidden': 'true'},
            style: const Style(fontSize: 18),
          ),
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
  required Object title,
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
  Object gap = 8,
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
  required Object title,
  Object? subtitle,
  Object? eyebrow,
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
  final pctValue = max <= 0 ? 0.0 : ((value / max) * 100).clamp(0.0, 100.0);
  final pctRounded = pctValue.round();

  final barTrack = div(
    role: 'progressbar',
    aria: {
      'valuenow': formatCssNumber(value),
      'valuemin': '0',
      'valuemax': formatCssNumber(max),
      'label': ?label,
    },
    style: Style(
      backgroundColor: trackColor,
      borderRadius: height / 2,
      height: height,
      overflow: 'hidden',
    ),
    children: [
      div(
        style: Style(
          width: CssSize.pct(pctValue),
          height: CssSize.full,
          backgroundColor: color,
          borderRadius: height / 2,
        ),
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

// SECTION: Site Footer

/// A single link column inside [siteFooter].
class FooterColumn {
  /// Column group heading.
  final String heading;

  /// Navigation links displayed vertically under [heading].
  final List<Node> links;

  /// Creates a [FooterColumn].
  const FooterColumn({required this.heading, required this.links});
}

/// Multi-column responsive static-site footer component.
Node siteFooter({
  Node? brand,
  Object? description,
  List<FooterColumn> columns = const [],
  Object? copyright,
  double maxWidth = 980,
  String? id,
  String? classes,
  Style? style,
}) {
  return footer(
    id: id,
    classes: classes,
    style: Style(
      borderTop: '1px solid ${Colors.lightGray}',
      backgroundColor: Colors.white,
      paddingTop: 40,
      paddingBottom: 32,
    ).merge(style),
    children: [
      container(
        maxWidth: maxWidth,
        padding: 24,
        child: vStack(
          style: const Style(gap: 28),
          children: [
            if (brand != null || description != null || columns.isNotEmpty)
              grid(
                minChildWidth: 180,
                gap: 24,
                alignItems: CrossAxisAlignment.start,
                children: [
                  if (brand != null || description != null)
                    vStack(
                      style: const Style(gap: 8),
                      children: [
                        ?brand,
                        if (description != null)
                          p(
                            description,
                            style: const Style(
                              fontSize: 14,
                              color: Colors.gray,
                              margin: 0,
                            ),
                          ),
                      ],
                    ),
                  for (final col in columns)
                    vStack(
                      style: const Style(gap: 8),
                      children: [
                        strong(
                          col.heading,
                          style: const Style(
                            fontSize: 13,
                            color: Colors.slate,
                            textTransform: TextTransform.uppercase,
                            letterSpacing: 0.5,
                          ),
                        ),
                        ...col.links,
                      ],
                    ),
                ],
              ),
            if (copyright != null) ...[
              divider(),
              p(
                copyright,
                style: const Style(fontSize: 13, color: Colors.gray, margin: 0),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}
