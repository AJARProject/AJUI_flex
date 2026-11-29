# Examples

[← README](../../README.md) · [Français](../fr/examples.md)

All examples are form methods with `On Load` and `On Resize` enabled; only the `On Load` part is
shown. `On Resize` just calls `Form.flex.apply()`.

## Toolbar with a button pushed to the right

Objects `tb_new`, `tb_open`, `tb_save`, `tb_help`, inside a rectangle `toolbar`.

```4d
Form.flex:=cs.flex.FlexLayout.new("toolbar"; [\
	"tb_new"; "tb_open"; "tb_save"; \
	{name: "tb_help"; margin: {left: "auto"}}]; \
	{alignItems: "center"; gap: 6; padding: 4})
Form.flex.apply()
```

## Wrapping grid

Cards `card_1` … `card_n` that flow onto new lines when the window narrows. Each card can grow
up to 220 px so lines stay filled.

```4d
var $items : Collection:=[]
var $name : Text
For each ($name; ["card_1"; "card_2"; "card_3"; "card_4"; "card_5"; "card_6"])
	$items.push({name: $name; grow: 1; maxWidth: 220})
End for each 
Form.flex:=cs.flex.FlexLayout.new("grid"; $items; {wrap: "wrap"; gap: 10; padding: 10; alignContent: "flex-start"})
Form.flex.apply()
```

## Nested layout: toolbar, sidebar, content, footer

The whole window, in one call. Groups with `name: ""` have no form object; `rectSide` and
`rectMain` are background rectangles that receive their rects.

```4d
Form.flex:=cs.flex.FlexLayout.new(""; [\
	{name: ""; style: {gap: 6; alignItems: "center"}; children: [\
		"tb_1"; "tb_2"; "tb_3"; {name: "tb_help"; margin: {left: "auto"}}]}; \
	{name: ""; grow: 1; basis: 0; style: {gap: 8}; children: [\
		{name: "rectSide"; shrink: 0; style: {direction: "column"; gap: 6; padding: 8}; children: "side_"}; \
		{name: "rectMain"; grow: 1; basis: 0; style: {wrap: "wrap"; gap: 10; padding: 12; alignContent: "flex-start"}; children: "card_"}]}; \
	{name: ""; style: {alignItems: "center"}; children: [\
		"ft_status"; {name: "ft_close"; margin: {left: "auto"}}]}]; \
	{direction: "column"; padding: 8; gap: 8})
Form.flex.apply()
```

`basis: 0` with `grow: 1` is the usual `flex: 1`: the item takes the remaining space whatever its
content size.

Prefixes must not overlap between levels (`card_` would also match `card_side_1`). Use distinct
prefixes or collections of names.

## Percentages

Two columns at 30 % / 70 % minus the gap, with a 2 % padding:

```4d
Form.flex:=cs.flex.FlexLayout.new("box"; [\
	{name: "left"; basis: "30%"; shrink: 1}; \
	{name: "right"; basis: "70%"; shrink: 1}]; \
	{gap: 10; padding: "2%"})
Form.flex.apply()
```

The two bases plus the gap exceed 100 %, so both columns shrink in proportion to their basis.

## Engine only

```4d
var $engine : cs.flex.FlexEngine:=cs.flex.FlexEngine.new()
var $rects : Collection:=$engine.layout({left: 0; top: 0; width: 400; height: 40}; {alignItems: "center"; gap: 4}; [\
	{id: "ok"; width: 80; height: 24; margin: {left: "auto"}}; \
	{id: "cancel"; width: 80; height: 24}])
// ok: left 236, cancel: left 320
```
