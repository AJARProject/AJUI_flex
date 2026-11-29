# Limitations

[← README](../../README.md) · [Français](../fr/limitations.md)

- AJUI_flex moves existing 4D objects; it is not a CSS renderer. Layout runs when you call
  `apply()` (typically on `On Load`, `On Resize`, or after a change), not continuously.
- `minWidth`/`minHeight` default to 0, not `auto` as in CSS. `"auto"` is available per item.
- `baseline` alignment behaves as `flex-start`.
- Not supported: `flex-basis: content`, `start`/`end` and other logical keywords, `writing-mode`,
  `aspect-ratio`, `position: absolute` children, `visibility: collapse`.
- The root container always has a definite size (the container object or the window). Only nested
  containers are sized from their content.
- A leaf's natural size is its 4D *best size*; for objects without one (rectangles, groups…) it is
  the size at construction. Call `measure()` after a label changes. The best size may not include
  a button's frame: set `width`/`height` when needed.
- Percentages are tested against Chrome at the first level and in a few hand-written nested cases;
  random nested cases do not use percentages, so nested `gap`/`padding` percentages are lightly
  covered.
- The adapter rounds edges to whole pixels; the engine returns real numbers.
- In the declarative tree, a prefix must not match names that belong to a nested container.
