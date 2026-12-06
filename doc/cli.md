# CLI Reference & Argument Parsing

## `hasty` CLI Commands

### `hasty init [dir] [--template minimal|blog|docs] [--force]`
Scaffolds a ready-to-build Hasty project with `pubspec.yaml`, `.gitignore`, `public/`, `site.dart`, and sample Markdown content (`blog` and `docs` templates).

### `hasty dev <target.dart> [--output build] [--port 8080] [--host localhost] [--watch .]`
Runs an initial build, serves the output directory over HTTP, watches project files for edits, rebuilds automatically, and triggers live browser reload via Server-Sent Events (`/__hasty_reload`). Forwarded build flags may be passed after `--`.

### `hasty [build] <target.dart> [flags...]`
Executes a Hasty Dart script via `dart run` and forwards trailing flags directly to your script's `main(List<String> args)`.

### `hasty serve [dir] [--port 8080] [--host localhost]`
Serves static files from `dir` (default: `build`), resolving directory `index.html` routes, serving custom `404.html` pages when present, and blocking directory traversal requests.

## Custom Build Flags with `Parser`

```dart
final parser = Parser(allowPositional: true)
  ..register('--output', 'Output directory', type: String, defaultsTo: 'build', aliases: ['-o'])
  ..register('--minify', 'Minify HTML and CSS', aliases: ['-m'])
  ..register('--tag', 'Filter by tag', type: String, multiple: true);

parser.parse(args); // supports -o dist, --no-minify, -m, --tag a --tag b
final outDir = parser.option<String>('--output')!;
final minify = parser.flag('--minify');
final tags = parser.options<String>('--tag');
```
