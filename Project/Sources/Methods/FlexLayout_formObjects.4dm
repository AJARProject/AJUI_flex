//%attributes = {"invisible":true}
// Noms des objets de la page courante du formulaire dont le nom commence par $prefix (tri alphabétique)
#DECLARE($prefix : Text; $exclude : Text) : Collection

ARRAY TEXT($names; 0)
FORM GET OBJECTS($names; Form current page)
var $all : Collection:=[]
ARRAY TO COLLECTION($all; $names)
var $out : Collection:=[]
var $name : Text
For each ($name; $all)
	If ((Position($prefix; $name)=1) & ($name#$exclude))
		$out.push($name)
	End if 
End for each 
return $out.sort()
