// Formulaire de démonstration AJUI_flex
Case of 
	: (FORM Event.code=On Load)
		Form.flex:=cs.FlexLayout.new("flex_box"; "flex_item"; {direction: "row"; wrap: "wrap"; justifyContent: "flex-start"; alignItems: "center"; alignContent: "flex-start"; gap: 8; padding: 12})
		FlexDemo_refresh
	: (FORM Event.code=On Resize)
		Form.flex.apply()
End case 
