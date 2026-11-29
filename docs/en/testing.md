# Testing

[← README](../../README.md) · [Français](../fr/testing.md)

## In 4D

Run the shared method `FlexEngine_runFixture` (optional parameter: tolerance in pixels, default
0.1). It lays out every case of `Resources/fixtures/flex-fixture.json`, compares each rect with
the expected one, shows a summary and copies a JSON report to the pasteboard.

Expected result: **2342/2342**, maximum difference about 0.07 px.

## How the fixture is built

The expected rects come from a real flexbox engine, Google Chrome (version 156, headless):

1. `tests/tools/gen_cases.js` generates the cases: 1105 cases from 0.1.0 (written by hand one
   property at a time, plus random cases with a fixed seed), 37 hand-written 0.2.0 cases (auto
   margins, percentages, min-size auto, nesting up to three levels, combinations) and 1200 random
   0.2.0 trees with a fixed seed.
2. `tests/tools/chrome_measure.js` renders each case as HTML in Chrome through puppeteer-core and
   records the rect of every element. Leaf items get an inner box of their natural size, so Chrome
   sees the same intrinsic sizes as the engine. Explicit `min-width/min-height: 0` is used unless
   the case asks for `auto`.

```sh
cd tests/tools
npm install                       # puppeteer-core
node gen_cases.js cases.json
CHROME_PATH=/path/to/chrome node chrome_measure.js cases.json ../../Resources/fixtures/flex-fixture.json
```

Chrome works in 1/64 px layout units, which explains differences of a few hundredths of a pixel.

## mini4d

`tests/mini4d.py` is a small interpreter for the subset of the 4D language used by the engine. It
runs the actual `FlexEngine.4dm` and `FlexLayout.4dm` files, not a translation, and enforces the 4D
rules that most often cause bugs: strict left-to-right operator precedence, `:=` versus `=`,
0-based collections, Undefined/Null, strict typing. It is a safety net, not a substitute for 4D.

```sh
python3 tests/test_mini4d.py            # interpreter self-tests
python3 tests/run_fixture_mini4d.py     # 2342/2342 expected
python3 tests/test_adapter_mini4d.py    # FlexLayout adapter with a simulated form
```

`tests/fixtures/holdout-seed777.json` holds 1200 extra random cases (seed 777) that were never used
while developing the engine; all pass in mini4d.

Debugging helpers (need Node and Chrome): `tests/probe.py cases.json` prints Chrome and engine rects
side by side; `tests/reduce.py "case name"` shrinks a failing fixture case to a minimal one.

Requirements: Python 3.9+; Node.js 18+ and Google Chrome only to regenerate the fixture.
