//%attributes = {"invisible":true}
// Bouton "Masquer / Afficher la barre latérale" de FlexDemoNested : un conteneur invisible sort de la mise en page
var $visible : Boolean:=Not(OBJECT Get visible(*; "rectSide"))
OBJECT SET VISIBLE(*; "rectSide"; $visible)
OBJECT SET VISIBLE(*; "side_@"; $visible)
OBJECT SET TITLE(*; "ft_toggle"; ($visible ? "Masquer la barre latérale" : "Afficher la barre latérale"))
Form.flex.apply()
