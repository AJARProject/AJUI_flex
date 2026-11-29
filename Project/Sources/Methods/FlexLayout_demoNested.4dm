//%attributes = {"shared":true}
// Ouvre la démo v2 (flex imbriqué : barre d'outils, barre latérale, grille de cartes, pied de page)
var $win : Integer:=Open form window("FlexDemoNested"; Plain form window)
DIALOG("FlexDemoNested"; {})
CLOSE WINDOW($win)
