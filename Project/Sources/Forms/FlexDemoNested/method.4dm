// Démo v2 : arbre déclaratif (flex imbriqué, marges auto) posé sur toute la fenêtre en un seul appel
Case of 
	: (FORM Event.code=On Load)
		Form.flex:=cs.FlexLayout.new(""; [\
			{name: ""; style: {gap: 6; alignItems: "center"}; children: [\
				"tb_1"; "tb_2"; "tb_3"; {name: "tb_9"; margin: {left: "auto"}}]}; \
			{name: ""; grow: 1; basis: 0; style: {gap: 8}; children: [\
				{name: "rectSide"; shrink: 0; style: {direction: "column"; gap: 6; padding: 8}; children: "side_"}; \
				{name: "rectMain"; grow: 1; basis: 0; style: {wrap: "wrap"; gap: 10; padding: 12; alignContent: "flex-start"}; children: "card_"}]}; \
			{name: ""; style: {alignItems: "center"}; children: [\
				"ft_toggle"; {name: "ft_close"; margin: {left: "auto"}}]}]; \
			{direction: "column"; padding: 8; gap: 8})
		Form.flex.item("card_2").grow:=1  // la carte 2 s'étire sur sa ligne
		Form.flex.apply()
	: (FORM Event.code=On Resize)
		Form.flex.apply()
End case 
