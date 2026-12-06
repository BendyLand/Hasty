# Layouts, Units & Dark-Mode Styling

## Layout Primitives

Hasty maps SwiftUI / Flutter layout concepts directly to clean CSS Flexbox and CSS Grid markup:

- **`vStack` / `hStack`** — Vertical and horizontal flex containers with `MainAxisAlignment` and `CrossAxisAlignment`.
- **`zStack`** — `position: relative` container for layering badges or captions with `Position.absolute`.
- **`grid`** — Pass `columns: 3` for fixed columns or `minChildWidth: 240` for responsive `auto-fit` grids without media queries.
- **`wrap`** — Multi-line horizontal wrapping container for tags, badges, and button groups.
- **`container`** — Centered page shell (`width: 100%`, `max-width`, `margin: 0 auto`).
- **`expanded` / `spacer`** — Proportional flex sizing (`expanded(flex: 2, child: ...)`) and flexible or fixed spacing (`spacer(size: rem(1.5))`).
- **`aspectRatio` / `sticky`** — Intrinsic ratio wrappers (`aspectRatio(ratio: '16 / 9', child: ...)`) and sticky headers/sidebars.

## CSS Units (`CssSize`)

Every dimension field on `Style` accepts:
1. A `num` (formatted cleanly in pixels: `16` → `16px`, `1.5` → `1.5px`)
2. A typed `CssSize` helper: `px(16)`, `pct(100)`, `rem(1.25)`, `emSize(1.5)`, `vh(100)`, `vw(50)`, `dvh(100)`, `ch(65)`, `cssCalc('100% - 32px')`, `CssSize.auto`, `CssSize.full`, `CssSize.fitContent`
3. A raw CSS expression `String` (e.g. `'clamp(1rem, 2.5vw, 2rem)'`)

## Dark Mode, `@keyframes` & `@font-face`

`StyleSheet` generates `:root` custom properties alongside automatic `@media (prefers-color-scheme: dark)` and `[data-theme="dark"]` blocks when `darkVariables` is provided:

```dart
final sheet = StyleSheet(
  includeReset: true,
  fontFaces: [
    const FontFace(
      family: 'Inter',
      src: "url('/fonts/inter.woff2') format('woff2')",
      weight: FontWeight.normal,
    ),
  ],
  variables: {'bg': '#ffffff', 'fg': '#0f172a'},
  darkVariables: {'bg': '#0f172a', 'fg': '#f8fafc'},
  keyframes: [
    const Keyframes('pulse', {
      '0%, 100%': Style(opacity: 1),
      '50%': Style(opacity: 0.6),
    }),
  ],
  rules: [
    CssRule(
      'body',
      Style(
        fontFamily: "'Inter', system-ui, sans-serif",
        backgroundColor: Color.cssVar('bg'),
        color: Color.cssVar('fg'),
      ),
    ),
  ],
);
```
