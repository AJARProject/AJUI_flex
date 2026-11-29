# Benchmark

[← README](../../README.md) · [Français](../fr/benchmark.md)

Run the shared method `FlexEngine_bench` (optional parameter: repetitions per measure, default
20; a quarter of that for the largest cases). It times `layout()` with `Milliseconds` and copies a
JSON report to the pasteboard (4D version, compiled or interpreted, average ms per layout).

Scenarios:

| Scenario | Sizes |
|---|---|
| Flat, `wrap`, mixed `grow` and auto margins | 10, 100, 500, 1000 items |
| Nested, 4 children per level, alternating row/column, `wrap` | depth 1 to 5 (4 to 1024 leaves, up to 1364 rects) |

Run it both interpreted and compiled.

## Indicative figures (not 4D)

`tests/bench_mini4d.py` runs the same scenarios in mini4d. These numbers come from a Python
interpreter and say nothing about 4D speed; they only show how cost scales:

- flat layouts are linear, about the same cost per item from 10 to 1000 items;
- nested layouts cost more per rect as depth grows, because each level measures its subtrees.
  Intrinsic sizes are cached for the duration of a `layout()` call, which brought the 5-level case
  down by a factor of about 8 in mini4d.

Real 4D timings are still to be measured.
