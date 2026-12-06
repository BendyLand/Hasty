/// A SwiftUI-inspired static site generator and type-safe HTML/CSS/SVG/Markdown
/// builder for Dart.
///
/// Compose layouts with [vStack], [hStack], [zStack], [grid], [wrap], and
/// [container]; style elements with [Style] and [StyleSheet]; convert GFM
/// Markdown and YAML frontmatter with [markdown] and [parseMarkdownDocument];
/// and render single pages or complete multi-page static sites with
/// [renderHtml], [renderDocument], [emit], and [emitSite].
library;

export 'src/argparse.dart';
export 'src/cli_stub.dart' if (dart.library.io) 'src/cli.dart';
export 'src/components.dart';
export 'src/generator.dart';
export 'src/layout.dart';
export 'src/markdown.dart';
export 'src/node.dart';
export 'src/style.dart';
export 'src/stylesheet.dart';
export 'src/svg.dart';
export 'src/tags.dart';
