//%attributes = {"invisible":true}
// Fichier de préférences du guide : <dossier des préférences utilisateur>/AJUI_flex/FlexGuide.json.
// Folder(fk user preferences folder; *) : « 4D folder that stores user preference files within the user home folder » ;
// depuis un composant, le paramètre * est obligatoire, sinon la commande renvoie toujours un objet Null
// (docs/commands/folder.md). Résultat : un 4D.File (qui peut ne pas exister encore), ou Null si le dossier est indisponible.
var $folder : 4D.Folder:=Folder(fk user preferences folder; *)

If ($folder=Null)
	return Null
End if 
return $folder.file("AJUI_flex/FlexGuide.json")
