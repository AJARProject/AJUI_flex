//%attributes = {"invisible":true}
// Met à jour les libellés des boutons de réglage puis relance la mise en page
var $s : Object:=Form.flex.style
OBJECT SET TITLE(*; "bDirection"; "direction: "+$s.direction)
OBJECT SET TITLE(*; "bWrap"; "wrap: "+$s.wrap)
OBJECT SET TITLE(*; "bJustify"; "justify: "+$s.justifyContent)
OBJECT SET TITLE(*; "bAlignItems"; "align-items: "+$s.alignItems)
OBJECT SET TITLE(*; "bAlignContent"; "align-content: "+$s.alignContent)
OBJECT SET TITLE(*; "bGap"; "gap: "+String($s.gap))
OBJECT SET TITLE(*; "bGrow"; "item 5 grow: "+String(Num(Form.flex.item("flex_item5").grow)))
Form.flex.apply()
