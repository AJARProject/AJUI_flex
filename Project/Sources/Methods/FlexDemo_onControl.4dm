//%attributes = {"invisible":true}
// Boutons de réglage du formulaire FlexDemo : chaque clic passe à la valeur suivante
var $s : Object:=Form.flex.style
var $item : Object

Case of 
	: (FORM Event.code#On Clicked)
		return 
	: (FORM Event.objectName="bDirection")
		$s.direction:=FlexDemo_next($s.direction; ["row"; "row-reverse"; "column"; "column-reverse"])
	: (FORM Event.objectName="bWrap")
		$s.wrap:=FlexDemo_next($s.wrap; ["nowrap"; "wrap"; "wrap-reverse"])
	: (FORM Event.objectName="bJustify")
		$s.justifyContent:=FlexDemo_next($s.justifyContent; ["flex-start"; "flex-end"; "center"; "space-between"; "space-around"; "space-evenly"])
	: (FORM Event.objectName="bAlignItems")
		$s.alignItems:=FlexDemo_next($s.alignItems; ["stretch"; "flex-start"; "flex-end"; "center"])
	: (FORM Event.objectName="bAlignContent")
		$s.alignContent:=FlexDemo_next($s.alignContent; ["stretch"; "flex-start"; "flex-end"; "center"; "space-between"; "space-around"; "space-evenly"])
	: (FORM Event.objectName="bGap")
		$s.gap:=FlexDemo_next(String($s.gap); ["0"; "8"; "16"])
		$s.gap:=Num($s.gap)
	: (FORM Event.objectName="bGrow")
		$item:=Form.flex.item("flex_item5")
		$item.grow:=($item.grow=1) ? 0 : 1
End case 
FlexDemo_refresh
