# API reference

[← README](../../README.md) · [Français](../fr/api-reference.md)

From a host project, classes are reached through the component namespace: `cs.flex.FlexEngine`,
`cs.flex.FlexLayout`.

## FlexEngine

Pure computation: no form commands. Coordinates are real numbers (not rounded).

### layout()

```4d
$rects:=$engine.layout($container : Object; $style : Object; $items : Collection) : Collection
```

| Parameter | Description |
|---|---|
| `$container` | Outer rectangle of the container: `{left; top; width; height}` in pixels. Always a definite size. |
| `$style` | Container properties (see [Properties](properties.md)). |
| `$items` | Item descriptors. An item with `children` is a nested container. |

Returns one rect per item, **in the order of `$items`** (not the visual order):
`{id; left; top; width; height}`. A nested container's rect also has `children`, a collection of
rects for its own items, in absolute coordinates.

The input collection is not modified (the engine works on a deep copy).

### flatten()

```4d
$list:=$engine.flatten($rects : Collection) : Collection
```

Turns the rect tree into a flat list, depth first, each parent before its children.

### Item descriptor

```4d
{id: "a"; width: 80; height: 24; grow: 1; shrink: 1; basis: "auto"; \
	minWidth: 0; maxWidth: 300; minHeight: 0; maxHeight: 100; \
	margin: {left: "auto"}; order: 0; alignSelf: "auto"; \
	style: {…}; children: […]}
```

All properties are optional except the size of leaf items (`width`/`height`, default 0).
See [Properties](properties.md) for values.

### Example

```4d
var $engine : cs.flex.FlexEngine:=cs.flex.FlexEngine.new()
var $rects : Collection:=$engine.layout({left: 0; top: 0; width: 300; height: 100}; {gap: 8}; [\
	{id: "a"; width: 50; height: 20}; \
	{id: "g"; grow: 1; style: {direction: "column"; gap: 4}; children: [\
		{id: "g1"; width: 40; height: 20}; {id: "g2"; width: "50%"; height: 20}]}])
var $all : Collection:=$engine.flatten($rects)   // a, g, g1, g2
```

## FlexLayout (form adapter)

Reads form objects, measures them, runs `FlexEngine` and applies the result with
`OBJECT SET COORDINATES`. Works on the current form.

### Constructor

```4d
$flex:=cs.flex.FlexLayout.new($container : Text; $items : Variant; $style : Object)
```

| Parameter | Description |
|---|---|
| `$container` | Name of the container object, or `""` for the whole window / subform. |
| `$items` | A name prefix (Text), or a collection of names and/or descriptors. |
| `$style` | Container properties. |

A descriptor is an engine item descriptor with `name` (the form object name) instead of `id`.
Objects are measured once at construction (see `measure()`).

### Tree options

A descriptor with `children` is a nested container:

| Property | Description |
|---|---|
| `children` | A name prefix (Text) or a collection, same rules as `$items`. |
| `style` | Properties of the nested container. |
| `name` | Optional. `""` (or missing) means a logical group with no form object. A named container (a background rectangle, say) receives its computed rect. |

```4d
Form.flex:=cs.flex.FlexLayout.new(""; [\
	{name: ""; style: {gap: 6}; children: "tb_"}; \
	{name: "rectMain"; grow: 1; basis: 0; style: {wrap: "wrap"; gap: 10; padding: 12}; children: "card_"}]; \
	{direction: "column"; padding: 8; gap: 8})
```

### apply()

```4d
$rects:=$flex.apply() : Collection
```

Lays out the whole tree and moves the objects. Edges are rounded to the pixel (not sizes), so
neighbours never leave a 1-pixel gap. Invisible objects are skipped, as with `display: none`; an
invisible named container removes its whole subtree. Returns the flat list of rects.

### item()

```4d
$descriptor:=$flex.item($name : Text) : Object
```

Returns the descriptor of an object, searching the whole tree, or `Null`. Change it, then call
`apply()`.

### measure()

```4d
$flex.measure() : cs.flex.FlexLayout
```

Measures leaf objects again: `OBJECT GET BEST SIZE`, or the current size when the object has no
best size (rectangles, for instance). Call it after changing a label. A `width`/`height` set in a
descriptor takes precedence over the measured size.

### bounds()

Returns the container rect `{left; top; width; height}` in form coordinates.

### Properties

`container` (Text), `style` (Object), `items` (Collection of descriptors), `engine`
(`cs.flex.FlexEngine`). `style` and `items` can be edited directly before `apply()`.
