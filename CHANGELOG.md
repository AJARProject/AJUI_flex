# Changelog

## 0.3.0 — 2026-12-03

Added
- Documentation only: guide to reducing the built component's footprint (`docs/en/footprint-reduction.md`, `docs/fr/reduire-empreinte.md`): sized inventory, what the 4D v21 docs say and do not say, options A to D, how to measure. No code or file moved.
- `FlexGuide` form and shared method `FlexLayout_guide`: an interactive guide to the supported flexbox
  properties (20 topics, 89 values, five languages fr/en/it/de/es via `Resources/<lang>.lproj/FlexGuide.xlf`,
  language popup next to Topic / Value). Class `FlexGuideState`; `tools/` (form and XLIFF generators, checker);
  `tests/run_flexguide_tests.py`; docs `flexguide.md` (fr, en).
- FlexGuide remembers the language chosen in its popup (`FlexGuide.json` in the user preferences folder, via
  `Folder(fk user preferences folder; *)`); missing or invalid file falls back to the 4D language, then `fr`.
- Not run in 4D yet (validated in mini4d only). The engine (`FlexEngine`, `FlexLayout`) is unchanged.

## 0.2.0 — 2026-11-29

Added
- `auto` margins on the main axis (take free space before `justifyContent`) and the cross axis
  (center or push, before `alignSelf`).
- Percentages (`"NN%"`) for `basis`, `width`/`height`, min/max sizes, margins, padding and gaps.
- Nested flex containers: an item with `children` and `style` is laid out recursively and sized to
  its content (max-content, as in Chrome). Rects carry `children`; new `FlexEngine.flatten()`.
- Declarative tree in the `FlexLayout` adapter: `children` as a prefix or a collection, logical
  groups with `name: ""`, one `apply()` for the whole tree, recursive `item()`.
- Optional `minWidth`/`minHeight: "auto"` (content-based minimum size).
- `FlexEngine_bench` benchmark method and the `FlexDemoNested` demo (`FlexLayout_demoNested`).
- Fixture extended to 2342 Chrome-measured cases.

Changed
- Intrinsic sizes of nested containers are cached during a `layout()` call; the engine works on a
  deep copy of the items.
- `FlexEngine_runFixture` compares flattened rect trees and checks rect counts.

Compatibility
- 0.1.0 API unchanged. Not yet run in 4D (validated in mini4d against Chrome 156).

## 0.1.0 — 2026-11-29

- First version: single-level flexbox (`direction`, `wrap`, `justifyContent`, `alignItems`,
  `alignSelf`, `alignContent`, gaps, padding, margins, `order`, grow/shrink with min/max).
- `FlexEngine` (pure computation) and `FlexLayout` (form adapter), `FlexDemo` demo.
- 1105-case fixture measured in Chrome; validated in 4D v21 (1105/1105).
