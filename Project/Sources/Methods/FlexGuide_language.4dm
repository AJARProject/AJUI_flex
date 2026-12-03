//%attributes = {"invisible":true}
// FlexGuide_language ( code ) — change la langue de l'interface puis fait rouvrir le formulaire FlexGuide dans cette langue.
//   $code = "auto" : langue choisie par 4D au démarrage (Get database localization(Default localization)) ;
//   sinon : code de langue d'un dossier Resources/<code>.lproj (fr, it, en, de, es).
// SET DATABASE LOCALIZATION ne modifie pas un formulaire déjà chargé (docs/commands-legacy/set-database-localization.md) :
// on marque Form.reopen puis on ferme le dialogue (CANCEL) ; FlexLayout_guide rouvre une nouvelle fenêtre. Le paramètre *
// limite le changement à la base qui appelle (ici le composant : sa propre langue, pas celle de l'hôte).
#DECLARE($code : Text)

If ($code="auto")
	SET DATABASE LOCALIZATION(Get database localization(Default localization); *)
Else 
	SET DATABASE LOCALIZATION($code; *)
End if 
If (OK=1)
	FlexGuide_prefsWrite($code)  // mémorise le choix ("auto" et les codes inconnus ne sont pas écrits)
	Form.reopen:=True  // lu par FlexLayout_guide après la fin du DIALOG
	CANCEL  // ferme le dialogue courant (l'ancienne fenêtre)
End if 
