# Demos

[← README](../../README.md) · [Français](../fr/demos.md)

The demos and the guide are shared methods and can be run from the host project. Their labels are in French.

## FlexLayout_demo (single level)

Opens `FlexDemo`: a container and six buttons, with buttons that cycle through the values of
`direction`, `wrap`, `justifyContent`, `alignItems`, `alignContent`, `gap`, and `grow` on one
item. Resize the window to see wrapping and alignment react.

## FlexLayout_guide (interactive guide)

Opens `FlexGuide`, a 20-topic interactive guide to the supported properties, in five languages. See [FlexGuide](flexguide.md).

## FlexLayout_demoNested (nested layout)

Opens `FlexDemoNested`: a toolbar whose *Aide* button is pushed right by an auto margin, a
sidebar laid out as a column, a wrapping grid of cards, and a footer. One card has `grow: 1`. The
footer button hides or shows the sidebar: the main area takes the freed space on the next
`apply()`.

The form method of `FlexDemoNested` is a complete example of the declarative tree.
