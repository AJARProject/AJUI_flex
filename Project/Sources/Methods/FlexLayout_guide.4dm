//%attributes = {"shared":true}
// Ouvre le guide interactif des propriétés flexbox du composant (formulaire FlexGuide, voir docs/fr/flexguide.md).
// Même schéma que FlexLayout_demo : une fenêtre dans le process appelant, DIALOG, CLOSE WINDOW.
// La fenêtre s'ouvre à la taille du formulaire (1100 × 640), centrée en haut de l'écran ; elle est redimensionnable
// (windowSizingX/Y variable) entre 900 × 600 et 32767 × 32767 (docs/FormEditor/properties_WindowSize.md).
// L'objet passé à DIALOG est une instance de cs.FlexGuideState : c'est lui que Form renvoie dans le formulaire.
// Langue : la dernière langue choisie dans le popup est mémorisée (FlexGuide_prefsWrite) et réappliquée à l'ouverture.
// Changement de langue : SET DATABASE LOCALIZATION ne modifie pas un formulaire déjà chargé ; FlexGuide_language
// positionne donc state.reopen puis ferme le dialogue (CANCEL), et cette boucle rouvre le formulaire dans la nouvelle langue.
var $win : Integer
var $state : cs.FlexGuideState
var $system; $code : Text

Repeat 
	$state:=cs.FlexGuideState.new()
	// langue mémorisée : appliquée AVANT l'ouverture pour que le formulaire se charge déjà traduit ; fichier absent ou
	// valeur invalide : langue de 4D (Get database localization), puis "fr" (FlexGuideState.resolveLanguage)
	$system:=Lowercase(Substring(Get database localization(Current localization); 1; 2))
	$code:=$state.resolveLanguage(FlexGuide_prefsRead(); $system)
	If ($code#$system)
		SET DATABASE LOCALIZATION($code; *)
	End if 
	$win:=Open form window("FlexGuide"; Plain form window; Horizontally centered; At the top)
	DIALOG("FlexGuide"; $state)
	CLOSE WINDOW($win)
Until (Not($state.reopen))
