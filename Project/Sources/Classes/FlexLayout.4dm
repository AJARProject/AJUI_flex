// FlexLayout — adaptateur : applique FlexEngine aux objets du formulaire courant.
//
// Exemple v1 (toujours valable) :
//   Form.flex:=cs.flex.FlexLayout.new("box"; "item_"; {direction: "row"; wrap: "wrap"; gap: 8; padding: 10})
//   Form.flex.item("item_3").grow:=1
//   Form.flex.apply()          // à rappeler sur On Resize
//
// v2 — arbre déclaratif (flex imbriqué) : un descripteur qui a des "children" ET un "style" est un conteneur.
//   Form.flex:=cs.flex.FlexLayout.new(""; [\
//     {name: "toolbar"; style: {gap: 4; alignItems: "center"}; children: "tb_"}; \
//     {name: ""; grow: 1; style: {direction: "row"}; children: [\
//        {name: "sidebar"; style: {direction: "column"; gap: 4}; children: "side_"}; \
//        {name: "main"; grow: 1; style: {wrap: "wrap"; gap: 8}; children: "card_"}]}]; \
//     {direction: "column"; padding: 8; gap: 8})
//   Form.flex.apply()          // une seule ligne pour tout l'arbre
//
// $container : nom de l'objet conteneur (rectangle, zone…), ou "" pour toute la fenêtre / le sous-formulaire
// $items     : préfixe (Text) des noms d'objets, ou collection de noms / de descripteurs {name; grow; shrink; basis;
//              margin; alignSelf; order; width; height; minWidth…; style; children}
//              children : préfixe (Text) ou collection, comme $items. name peut être "" (groupe logique sans objet).
//              Un conteneur nommé (rectangle de fond, par ex.) reçoit les coordonnées calculées.
// $style     : propriétés du conteneur racine (voir FlexEngine)

property container : Text
property style : Object
property items : Collection
property engine : cs.FlexEngine

Class constructor($container : Text; $items : Variant; $style : Object)
	This.container:=$container
	This.style:=($style=Null) ? {} : $style
	This.engine:=cs.FlexEngine.new()
	This.items:=This._normalize($items; $container)
	This.measure()
	
	// Descripteurs à partir d'un préfixe ou d'une collection ; récursif sur children.
Function _normalize($items : Variant; $exclude : Text) : Collection
	var $out : Collection:=[]
	var $v : Variant
	var $d : Object
	Case of 
		: (Value type($items)=Is text)
			For each ($v; FlexLayout_formObjects($items; $exclude))
				$out.push({name: $v})
			End for each 
		: (Value type($items)=Is collection)
			For each ($v; $items)
				If (Value type($v)=Is text)
					$out.push({name: $v})
				Else 
					$d:=OB Copy($v)
					If ($d.name=Null)
						$d.name:=""
					End if 
					If ($d.children#Null)
						$d.children:=This._normalize($v.children; $d.name)
					End if 
					$out.push($d)
				End if 
			End for each 
	End case 
	return $out
	
	// Descripteur d'un item (recherche dans tout l'arbre), pour le modifier : flex.item("item_3").grow:=1
Function item($name : Text; $in : Collection) : Object
	var $it; $found : Object
	For each ($it; ($in=Null) ? This.items : $in)
		If ($it.name=$name)
			return $it
		End if 
		If ($it.children#Null)
			$found:=This.item($name; $it.children)
			If ($found#Null)
				return $found
			End if 
		End if 
	End for each 
	return Null
	
	// Taille naturelle de chaque objet feuille : OBJECT GET BEST SIZE, sinon taille actuelle (design).
	// Les conteneurs prennent la taille de leur contenu (max-content). À rappeler si un libellé change.
	// Une largeur/hauteur fixée dans le descripteur (width/height) prime.
Function measure($in : Collection) : cs.FlexLayout
	var $it : Object
	var $l; $t; $r; $b; $w; $h : Integer
	For each ($it; ($in=Null) ? This.items : $in)
		If ($it.children#Null)
			This.measure($it.children)
		Else 
			If ($it.name#"")
				OBJECT GET COORDINATES(*; $it.name; $l; $t; $r; $b)
				OBJECT GET BEST SIZE(*; $it.name; $w; $h)
				$it._w:=($w>0) ? $w : ($r-$l)
				$it._h:=($h>0) ? $h : ($b-$t)
			End if 
		End if 
	End for each 
	return This
	
	// Rect du conteneur, en coordonnées du formulaire
Function bounds() : Object
	var $l; $t; $r; $b; $w; $h : Integer
	If (This.container="")
		OBJECT GET SUBFORM CONTAINER SIZE($w; $h)
		return {left: 0; top: 0; width: $w; height: $h}
	End if 
	OBJECT GET COORDINATES(*; This.container; $l; $t; $r; $b)
	return {left: $l; top: $t; width: $r-$l; height: $b-$t}
	
	// Arbre pour FlexEngine. Les objets invisibles sont ignorés (comme display: none) ;
	// un conteneur nommé invisible masque tout son sous-arbre.
Function _descriptors($items : Collection) : Collection
	var $list : Collection:=[]
	var $it; $d : Object
	var $visible : Boolean
	For each ($it; $items)
		$visible:=True
		If ($it.name#"")
			$visible:=OBJECT Get visible(*; $it.name)
		End if 
		If ($visible)
			$d:=OB Copy($it)
			$d.id:=$it.name
			If ($it.children#Null)
				$d.children:=This._descriptors($it.children)
				If ($d.style=Null)
					$d.style:={}
				End if 
			Else 
				$d.width:=($it.width=Null) ? $it._w : $it.width
				$d.height:=($it.height=Null) ? $it._h : $it.height
			End if 
			$list.push($d)
		End if 
	End for each 
	return $list
	
	// Calcule et applique la mise en page de tout l'arbre. Rend les rects à plat (parents avant enfants).
Function apply() : Collection
	var $rects : Collection:=This.engine.flatten(This.engine.layout(This.bounds(); This.style; This._descriptors(This.items)))
	var $rc : Object
	For each ($rc; $rects)
		If ($rc.id#"")
			// arrondi des bords (et non des tailles) : pas de trou d'un pixel entre voisins
			OBJECT SET COORDINATES(*; $rc.id; Round($rc.left; 0); Round($rc.top; 0); Round($rc.left+$rc.width; 0); Round($rc.top+$rc.height; 0))
		End if 
	End for each 
	return $rects
