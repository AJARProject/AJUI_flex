//%attributes = {"invisible":true}
// Valeur suivante (circulaire) de $value dans $values
#DECLARE($value : Text; $values : Collection) : Text

var $i : Integer:=$values.indexOf($value)
return $values[($i+1)%$values.length]
