# Compatibility

[← README](../../README.md) · [Français](../fr/compatibility.md)

- **4D v21**, project mode. The code uses ORDA-era language features (classes, `property`,
  object and collection literals, ternary operator, `return`, `break`) and was written against the
  4D v21 documentation.
- Component class store namespace: `flex` (`<general component_classStore_name="flex"/>` in
  `settings.4DSettings`).

## Validation status

| Version | What was checked | Where |
|---|---|---|
| 0.1.0 | `FlexEngine_runFixture` 1105/1105 (max difference 0.019 px), demo, `cs.flex` namespace, `OBJECT` commands acting on the host form from the component | **Real 4D v21** |
| 0.2.0 | Fixture 2342/2342 (max difference 0.07 px), 1200 hold-out cases, adapter tree logic | mini4d vs Chrome 156 |

**0.2.0 has not been run in 4D yet.** Until it has, treat these as unverified in 4D: the new
engine code, the tree adapter, `FlexEngine_bench`, and the hand-written `FlexDemoNested` form
(button best sizes, stacking order of rectangles and buttons). Please report the result of
`FlexEngine_runFixture` and `FlexEngine_bench` on your setup.

The API of 0.1.0 is unchanged in 0.2.0: same signatures, same results on the 1105 original cases.
