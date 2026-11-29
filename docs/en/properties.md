# Properties

[← README](../../README.md) · [Français](../fr/properties.md)

Lengths are numbers (pixels) or percentage strings such as `"25%"`.

## Container (`$style`, or `style` of a nested item)

| Property | CSS | Values | Default |
|---|---|---|---|
| `direction` | `flex-direction` | `row`, `row-reverse`, `column`, `column-reverse` | `row` |
| `wrap` | `flex-wrap` | `nowrap`, `wrap`, `wrap-reverse` | `nowrap` |
| `justifyContent` | `justify-content` | `flex-start`, `flex-end`, `center`, `space-between`, `space-around`, `space-evenly` | `flex-start` |
| `alignItems` | `align-items` | `stretch`, `flex-start`, `flex-end`, `center`, `baseline`¹ | `stretch` |
| `alignContent` | `align-content` | `stretch`, `flex-start`, `flex-end`, `center`, `space-between`, `space-around`, `space-evenly` | `stretch` (CSS `normal`) |
| `gap` | `gap` | length | 0 |
| `rowGap`, `columnGap` | `row-gap`, `column-gap` | length (overrides `gap`) | `gap` |
| `padding` | `padding` | length, or `{top; right; bottom; left}` | 0 |

## Item

| Property | CSS | Values | Default |
|---|---|---|---|
| `id` (engine) / `name` (adapter) | | object name; `""` for a logical group | |
| `width`, `height` | `width`, `height` | number: natural size, still stretchable; `"NN%"`: definite size, not stretched (as in CSS) | measured (adapter) |
| `grow` | `flex-grow` | number ≥ 0 | 0 |
| `shrink` | `flex-shrink` | number ≥ 0 | 1 |
| `basis` | `flex-basis` | length, or `"auto"` | `auto` |
| `minWidth`, `minHeight` | `min-width`, `min-height` | length, or `"auto"` (content minimum) | **0**² |
| `maxWidth`, `maxHeight` | `max-width`, `max-height` | length | none |
| `margin` | `margin` | length or `"auto"`, or `{top; right; bottom; left}` | 0 |
| `order` | `order` | integer (stable sort) | 0 |
| `alignSelf` | `align-self` | `auto`, `stretch`, `flex-start`, `flex-end`, `center`, `baseline`¹ | `auto` |
| `style`, `children` | (nested `display: flex`) | container style and child items | |

¹ `baseline` behaves as `flex-start`: 4D does not expose an object's text baseline.
² CSS uses `auto`. The 0 default keeps 0.1.0 behaviour; use `"auto"` or `shrink: 0` to keep an
object from shrinking below its natural size.

## Percentages

As in CSS:
- margins and padding resolve against the containing block's **width**, on both axes;
- `gap` resolves against its own axis;
- `basis` resolves against the container's main size;
- `width`/`height` and min/max resolve against the container's inner size.

A percentage that depends on an indefinite size (for example the height of a nested container
whose height comes from its content) counts as 0.

## Auto margins

On the main axis, `auto` margins take the positive free space **before** `justifyContent` is
applied. On the cross axis they center or push the item and take precedence over `alignSelf`.
With `grow`, items grow first, so auto margins only get space that is left.

## Behaviour matched to Chrome

The fixture is measured in Chrome, so some details follow Chrome where the specification leaves
room:
- overflow: `space-between` falls back to `flex-start`; `space-around` and `space-evenly` fall back
  to the physical start of the axis; `center` and `flex-end` overflow on both sides / the start;
- a nested container's max-content size uses its children's contributions clamped by a definite
  `basis`; with `wrap`, it is max(sum, largest child); a wrapping column with a definite height is
  as wide as the sum of its columns;
- a nested container never shrinks below its padding.
