// FlexEngine v2 — moteur flexbox en calcul pur (aucune commande de formulaire)
// Algorithme : CSS Flexible Box Layout Level 1, §9 (https://www.w3.org/TR/css-flexbox-1/#layout-algorithm)
//
// layout($container; $style; $items) -> collection de rects {id; left; top; width; height {; children}}
//   $container : {left; top; width; height}   (rect extérieur du conteneur, en pixels)
//   $style     : {direction; wrap; justifyContent; alignItems; alignContent; gap; rowGap; columnGap; padding}
//   $items     : [{id; width; height; basis; grow; shrink; minWidth; maxWidth; minHeight; maxHeight;
//                  margin; order; alignSelf {; style; children}}]
// Longueurs : nombre (px), "NN%" ; marges : aussi "auto" ; minWidth/minHeight : aussi "auto" (taille minimale du contenu).
// Un item qui a des children est un conteneur imbriqué : son style s'applique à ses children,
// et le rect rendu porte une collection children (mêmes règles, coordonnées absolues).
// Rects rendus dans l'ordre de $items, coordonnées réelles (non arrondies). flatten() met l'arbre à plat.

property INF : Real

Class constructor()
	This.INF:=999999999
	
Function layout($container : Object; $style : Object; $items : Collection) : Collection
	// copie profonde : les calculs intermédiaires sont mémorisés sur les nœuds (_memo) sans toucher aux descripteurs de l'appelant
	return This._place($style; $items.copy(); $container.left; $container.top; $container.width; $container.height; $container.width; Null)
	
	// Arbre de rects -> liste à plat (parent avant ses enfants)
Function flatten($rects : Collection) : Collection
	var $out : Collection:=[]
	var $rc : Object
	For each ($rc; $rects)
		$out.push($rc)
		If ($rc.children#Null)
			$out:=$out.concat(This.flatten($rc.children))
		End if 
	End for each 
	return $out
	
	// ----------------------------------------------------------------------------
	// Conteneur de taille définie : calcul, coordonnées physiques, récursion dans les enfants conteneurs
Function _place($style : Object; $items : Collection; $left : Real; $top : Real; $W : Real; $H : Real; $cbW : Real; $run : Object) : Collection
	var $r : Object:=$run
	If ($r=Null)
		$r:=This._run($style; $items; $W; $H; $cbW)
	End if 
	var $result : Collection:=[]
	var $i : Integer
	For ($i; 0; $items.length-1)
		$result.push(Null)
	End for 
	var $it; $rc : Object
	var $x; $y : Real
	For each ($it; $r.list)
		$x:=$r.mainRev ? ($r.mainSize-$it.mainPos-$it.target) : $it.mainPos
		$y:=$r.crossRev ? ($r.crossSize-$it.crossPos-$it.cross) : $it.crossPos
		If ($r.isRow)
			$rc:={id: $it.id; left: $left+$r.pad.left+$x; top: $top+$r.pad.top+$y; width: $it.target; height: $it.cross}
		Else 
			$rc:={id: $it.id; left: $left+$r.pad.left+$y; top: $top+$r.pad.top+$x; width: $it.cross; height: $it.target}
		End if 
		If ($it.node#Null)
			$rc.children:=This._place($it.node.style; $it.node.children; $rc.left; $rc.top; $rc.width; $rc.height; $r.innerW; This._reuse($it.measure; $rc.width; $rc.height))
		End if 
		$result[$it.index]:=$rc
	End for each 
	return $result
	
	// Un calcul de mesure (hauteur auto) est réutilisable s'il a exactement la taille finale
Function _reuse($m : Object; $w : Real; $h : Real) : Object
	If ($m=Null)
		return Null
	End if 
	If ((Abs($m.width-$w)<0.0001) & (Abs($m.height-$h)<0.0001))
		return $m
	End if 
	return Null
	
	// ----------------------------------------------------------------------------
	// Cœur de l'algorithme. $W : largeur extérieure (définie). $H : hauteur extérieure, ou -1 = auto (contenu).
	// $cbW : largeur de référence des % de padding (-1 = inconnue). Rend {list; isRow; …; width; height}.
	// $intrinsic : calcul de taille intrinsèque (les enfants gardent leur largeur max-content, comme Chrome).
Function _run($style : Object; $items : Collection; $W : Real; $H : Real; $cbW : Real; $intrinsic : Boolean) : Object
	var $s : Object:=This._style($style)
	var $r : Object:={isRow: (($s.direction="row") | ($s.direction="row-reverse"))}
	$r.mainRev:=(($s.direction="row-reverse") | ($s.direction="column-reverse"))
	$r.crossRev:=($s.wrap="wrap-reverse")
	var $multi : Boolean:=($s.wrap#"nowrap")
	$r.pad:=This._box($s.padding; $cbW)
	$r.innerW:=This._max(0; $W-$r.pad.left-$r.pad.right)
	$r.innerH:=($H<0) ? -1 : This._max(0; $H-$r.pad.top-$r.pad.bottom)
	var $colGap : Real:=This._len($s.columnGap; $r.innerW; 0)
	var $rowGap : Real:=This._len($s.rowGap; $r.innerH; 0)
	var $mainSize : Real:=$r.isRow ? $r.innerW : $r.innerH
	var $crossSize : Real:=$r.isRow ? $r.innerH : $r.innerW
	var $mainGap : Real:=$r.isRow ? $colGap : $rowGap
	var $crossGap : Real:=$r.isRow ? $rowGap : $colGap
	
	// 1. Items en coordonnées logiques, taille de base et taille hypothétique (§9.2)
	var $list : Collection:=[]
	var $i : Integer
	var $it : Object
	For ($i; 0; $items.length-1)
		$list.push(This._item($items[$i]; $i; $s; $r; $multi))
	End for 
	$list:=This._sortByOrder($list)
	
	// 2. Lignes (§9.3). Axe principal indéfini (colonne en hauteur auto) : une seule ligne.
	var $lines : Collection:=[]
	var $line : Collection:=[]
	var $sum : Real:=0
	var $outer : Real
	For each ($it; $list)
		$outer:=$it.hyp+$it.mStart+$it.mEnd
		If ($multi & ($line.length>0) & ($mainSize>=0))
			If (($sum+$mainGap+$outer)>$mainSize)
				$lines.push($line)
				$line:=[]
				$sum:=0
			End if 
		End if 
		If ($line.length>0)
			$sum:=$sum+$mainGap
		End if 
		$sum:=$sum+$outer
		$line.push($it)
	End for each 
	If ($line.length>0)
		$lines.push($line)
	End if 
	If ($mainSize<0)
		$mainSize:=$sum
	End if 
	
	// 3. Longueurs flexibles (§9.7), marges auto et justify-content (§9.5), ligne par ligne
	For each ($line; $lines)
		This._resolveFlexible($line; $mainSize; $mainGap)
		This._justify($line; $mainSize; $mainGap; $s.justifyContent; $r.mainRev)
	End for each 
	
	// 4. Taille transversale hypothétique des conteneurs imbriqués, à la taille principale obtenue (§9.4 étape 7)
	For each ($it; $list)
		Case of 
			: ($it.deferCross)  // parent en ligne : hauteur du contenu à la largeur obtenue
				$it.measure:=This._measure($it.node; $it.target; $r.innerW)
				$it.hypCross:=This._clamp($it.measure.height; $it.minCross; $it.maxCross)
			: ($it.node=Null)
			: ($r.isRow | ($it.defCross>=0) | $intrinsic)
			Else   // parent en colonne : largeur à la hauteur obtenue (colonnes wrap imbriquées)
				$it.minC:=This._intrinsicW($it.node; $r.innerW; False; $it.target)
				$it.maxC:=This._isColWrap($it.node) ? This._colWrapW($it.node; $r.innerW; $it.target) : This._intrinsicW($it.node; $r.innerW; True; $it.target)
				$it.hypCross:=This._clamp(This._max($it.minC; This._min($it.maxC; $crossSize-$it.cStart-$it.cEnd)); $it.minCross; $it.maxCross)
		End case 
	End for each 
	
	// 5. Taille transversale des lignes (§9.4) et align-content
	var $lineCross : Collection:=[]
	var $max : Real
	For each ($line; $lines)
		If ((Not($multi)) & ($crossSize>=0))
			$lineCross.push($crossSize)
		Else 
			$max:=0
			For each ($it; $line)
				$max:=This._max($max; $it.hypCross+$it.cStart+$it.cEnd)
			End for each 
			$lineCross.push($max)
		End if 
	End for each 
	$r.contentCross:=$crossGap*($lines.length-1)
	For each ($max; $lineCross)
		$r.contentCross:=$r.contentCross+$max
	End for each 
	If ($crossSize<0)
		$crossSize:=$r.contentCross
	End if 
	var $linePos : Collection:=This._alignContent($lineCross; $crossSize; $crossGap; $multi; $s.alignContent; $r.crossRev)
	
	// 6. align-self / marges auto transversales (§9.6 étape 13)
	var $l : Integer
	For ($l; 0; $lines.length-1)
		For each ($it; $lines[$l])
			This._alignCross($it; $linePos[$l]; $lineCross[$l]; $r.crossRev)
		End for each 
	End for 
	
	$r.list:=$list
	$r.mainSize:=$mainSize
	$r.crossSize:=$crossSize
	$r.width:=$W
	If ($H<0)
		$r.height:=($r.isRow ? $crossSize : $mainSize)+$r.pad.top+$r.pad.bottom
	Else 
		$r.height:=$H
	End if 
	return $r
	
	// ----------------------------------------------------------------------------
Function _item($d : Object; $index : Integer; $s : Object; $r : Object; $multi : Boolean) : Object
	var $iw : Real:=$r.innerW
	var $ih : Real:=$r.innerH
	var $isRow : Boolean:=$r.isRow
	var $it : Object:={id: $d.id; index: $index; order: Num($d.order); grow: Num($d.grow)}
	$it.shrink:=($d.shrink=Null) ? 1 : Num($d.shrink)
	$it.align:=($d.alignSelf=Null) ? "" : $d.alignSelf
	If (($it.align="") | ($it.align="auto"))
		$it.align:=$s.alignItems
	End if 
	If ($it.align="normal")
		$it.align:="stretch"
	End if 
	If (Value type($d.children)=Is collection)
		$it.node:=$d
	End if 
	var $isNode : Boolean:=($it.node#Null)
	
	// Valeurs physiques (les % des marges se rapportent à la largeur du contenu du conteneur)
	var $m : Object:=This._margins($d.margin; $iw)
	var $minW : Real:=This._len($d.minWidth; $iw; 0)
	var $maxW : Real:=This._len($d.maxWidth; $iw; This.INF)
	var $minH : Real:=This._len($d.minHeight; $ih; 0)
	var $maxH : Real:=This._len($d.maxHeight; $ih; This.INF)
	// Taille imposée en % (définie : pas d'étirement), sinon taille naturelle (nombre, v1)
	var $defW : Real:=This._isPct($d.width) ? This._len($d.width; $iw; -1) : -1
	var $defH : Real:=This._isPct($d.height) ? This._len($d.height; $ih; -1) : -1
	var $contW : Real:=This._isPct($d.width) ? 0 : Num($d.width)
	var $contH : Real:=This._isPct($d.height) ? 0 : Num($d.height)
	var $mainSize : Real:=$isRow ? $iw : $ih
	var $crossSize : Real:=$isRow ? $ih : $iw
	var $defMain : Real
	var $minAuto : Boolean
	
	If ($isRow)
		$it.minMain:=$minW
		$it.maxMain:=$maxW
		$it.minCross:=$minH
		$it.maxCross:=$maxH
		$defMain:=$defW
		$it.defCross:=$defH
		$minAuto:=This._isAuto($d.minWidth)
		$it.mStart:=$r.mainRev ? $m.right : $m.left
		$it.mEnd:=$r.mainRev ? $m.left : $m.right
		$it.mStartAuto:=$r.mainRev ? $m.rightAuto : $m.leftAuto
		$it.mEndAuto:=$r.mainRev ? $m.leftAuto : $m.rightAuto
		$it.cStart:=$r.crossRev ? $m.bottom : $m.top
		$it.cEnd:=$r.crossRev ? $m.top : $m.bottom
		$it.cStartAuto:=$r.crossRev ? $m.bottomAuto : $m.topAuto
		$it.cEndAuto:=$r.crossRev ? $m.topAuto : $m.bottomAuto
	Else 
		$it.minMain:=$minH
		$it.maxMain:=$maxH
		$it.minCross:=$minW
		$it.maxCross:=$maxW
		$defMain:=$defH
		$it.defCross:=$defW
		$minAuto:=This._isAuto($d.minHeight)
		$it.mStart:=$r.mainRev ? $m.bottom : $m.top
		$it.mEnd:=$r.mainRev ? $m.top : $m.bottom
		$it.mStartAuto:=$r.mainRev ? $m.bottomAuto : $m.topAuto
		$it.mEndAuto:=$r.mainRev ? $m.topAuto : $m.bottomAuto
		$it.cStart:=$r.crossRev ? $m.right : $m.left
		$it.cEnd:=$r.crossRev ? $m.left : $m.right
		$it.cStartAuto:=$r.crossRev ? $m.rightAuto : $m.leftAuto
		$it.cEndAuto:=$r.crossRev ? $m.leftAuto : $m.rightAuto
	End if 
	
	// Taille du contenu sur l'axe principal (et largeur de mesure d'un conteneur en colonne)
	var $contMain; $measW : Real
	$it.deferCross:=False
	Case of 
		: (Not($isNode))
			$contMain:=$isRow ? $contW : $contH
			$it.natCross:=($it.defCross>=0) ? $it.defCross : ($isRow ? $contH : $contW)
		: ($isRow)
			// colonne avec wrap : sa largeur max-content dépend de sa hauteur, si elle est définie
			$measW:=-1
			If (This._isColWrap($d))
				Case of 
					: ($it.defCross>=0)
						$measW:=$it.defCross
					: ((Not($multi)) & ($crossSize>=0) & ($it.align="stretch") & (Not($it.cStartAuto | $it.cEndAuto)))
						$measW:=This._clamp($crossSize-$it.cStart-$it.cEnd; $it.minCross; $it.maxCross)
				End case 
			End if 
			Case of 
				: ($contW>0)
					$contMain:=$contW
				: ($measW>=0)
					$contMain:=This._colWrapW($d; $iw; $measW)
				Else 
					$contMain:=This._intrinsicW($d; $iw; True; -1)
			End case 
			$it.deferCross:=($it.defCross<0)
			$it.natCross:=$it.defCross
		Else 
			Case of 
				: ($it.defCross>=0)
					$measW:=$it.defCross
				: ((Not($multi)) & ($it.align="stretch") & (Not($it.cStartAuto | $it.cEndAuto)))
					$measW:=This._clamp($crossSize-$it.cStart-$it.cEnd; $it.minCross; $it.maxCross)
				Else   // fit-content
					$it.minC:=This._intrinsicW($d; $iw; False; -1)
					$it.maxC:=This._intrinsicW($d; $iw; True; -1)
					$measW:=This._clamp(This._max($it.minC; This._min($it.maxC; $crossSize-$it.cStart-$it.cEnd)); $it.minCross; $it.maxCross)
			End case 
			$it.natCross:=$measW
			$it.measure:=This._measure($d; $measW; $iw)
			$contMain:=($contH>0) ? $contH : $it.measure.height
	End case 
	
	// flex-basis : nombre, % de l'axe principal (si défini), sinon taille imposée ou contenu
	Case of 
		: (Value type($d.basis)=Is real)
			$it.base:=$d.basis
		: (This._isPct($d.basis) & ($mainSize>=0))
			$it.base:=This._len($d.basis; $mainSize; 0)
		: ($defMain>=0)
			$it.base:=$defMain
		Else 
			$it.base:=$contMain
	End case 
	
	// min-width/min-height: auto = taille minimale du contenu (§4.5), plafonnée par max
	If ($minAuto)
		If ($isNode & $isRow)
			$contMain:=This._intrinsicW($d; $iw; False; -1)
		End if 
		If ($defMain>=0)
			$contMain:=This._min($contMain; $defMain)
		End if 
		$it.minMain:=This._min($contMain; $it.maxMain)
	End if 
	
	// Un conteneur imbriqué ne descend pas sous son padding ; shrink pondéré par la base intérieure
	$it.innerBase:=$it.base
	If ($isNode)
		var $np : Object:=This._box(This._style($d.style).padding; $iw)
		$it.minMain:=This._max($it.minMain; $isRow ? ($np.left+$np.right) : ($np.top+$np.bottom))
		$it.minCross:=This._max($it.minCross; $isRow ? ($np.top+$np.bottom) : ($np.left+$np.right))
		$it.innerBase:=This._max(0; $it.base-($isRow ? ($np.left+$np.right) : ($np.top+$np.bottom)))
	End if 
	$it.hyp:=This._clamp($it.base; $it.minMain; $it.maxMain)
	If (Not($it.deferCross))
		$it.hypCross:=This._clamp($it.natCross; $it.minCross; $it.maxCross)
	End if 
	return $it
	
	// Largeur intrinsèque (max-content si $max, sinon min-content) d'un conteneur imbriqué.
	// Les % (tailles, marges, gaps) sont cycliques ici : comptés 0, comme dans Chrome.
	// $H : hauteur extérieure si elle est définie (sinon -1) : elle fixe la hauteur des enfants étirés,
	// dont dépend la largeur des colonnes wrap imbriquées.
	// Mémoïsation (par appel de layout) des mesures intrinsèques d'un nœud : sans elle, le coût croît
	// avec la profondeur, chaque niveau re-mesurant ses sous-arbres.
Function _memo($d : Object) : Object
	If ($d._memo=Null)
		$d._memo:={}
	End if 
	return $d._memo
	
Function _intrinsicW($d : Object; $cbW : Real; $max : Boolean; $H : Real) : Real
	var $m : Object:=This._memo($d)
	var $key : Text:="iw|"+String($cbW)+"|"+($max ? "max" : "min")+"|"+String($H)
	If ($m[$key]=Null)
		$m[$key]:=This._intrinsicW0($d; $cbW; $max; $H)
	End if 
	return $m[$key]
	
Function _colWrapW($d : Object; $cbW : Real; $H : Real) : Real
	var $m : Object:=This._memo($d)
	var $key : Text:="cw|"+String($cbW)+"|"+String($H)
	If ($m[$key]=Null)
		$m[$key]:=This._colWrapW0($d; $cbW; $H)
	End if 
	return $m[$key]
	
	// Calcul de mesure (hauteur auto) d'un nœud à la largeur $W ; résultat partagé, en lecture seule
Function _measure($d : Object; $W : Real; $cbW : Real) : Object
	var $m : Object:=This._memo($d)
	var $key : Text:="run|"+String($W)+"|"+String($cbW)
	If ($m[$key]=Null)
		$m[$key]:=This._run($d.style; $d.children; $W; -1; $cbW)
	End if 
	return $m[$key]
	
Function _intrinsicW0($d : Object; $cbW : Real; $max : Boolean; $H : Real) : Real
	var $s : Object:=This._style($d.style)
	var $pad : Object:=This._box($s.padding; $cbW)
	var $isRow : Boolean:=(($s.direction="row") | ($s.direction="row-reverse"))
	var $childH : Real
	var $align : Text
	var $sum : Real:=0  // contributions limitées par flex-basis (comme Chrome)
	var $best : Real:=0  // plus grande contribution non limitée
	var $w; $w1; $minW; $maxW : Real
	var $c; $m : Object
	var $n : Integer:=0
	For each ($c; $d.children)
		If (Value type($c.children)=Is collection)
			$childH:=-1
			$m:=This._margins($c.margin; -1)
			$align:=(($c.alignSelf=Null) | ($c.alignSelf="auto")) ? $s.alignItems : $c.alignSelf
			If (($H>=0) & $isRow & ($s.wrap="nowrap") & (($align="stretch") | ($align="normal")) & (Not($m.topAuto | $m.bottomAuto)) & (Not(This._isPct($c.height))))
				$childH:=This._max(0; $H-$pad.top-$pad.bottom-$m.top-$m.bottom)
			End if 
			Case of 
				: (Value type($c.width)=Is real)
					$w:=$c.width
				: ($max & ($childH>=0) & This._isColWrap($c))  // min-content d'une colonne wrap : sa plus large colonne
					$w:=This._colWrapW($c; -1; $childH)
				Else 
					$w:=This._intrinsicW($c; -1; $max; $childH)
			End case 
		Else 
			$w:=This._isPct($c.width) ? 0 : Num($c.width)
		End if 
		$w1:=$w
		// flex-basis définie : sans grow, pas plus que la base ; sans shrink, pas moins
		If ($isRow & (Value type($c.basis)=Is real))
			If (Num($c.grow)=0)
				$w1:=This._min($w1; $c.basis)
			End if 
			If (($c.shrink#Null) & (Num($c.shrink)=0))
				$w1:=This._max($w1; $c.basis)
			End if 
		End if 
		$maxW:=This._len($c.maxWidth; -1; This.INF)
		$minW:=This._len($c.minWidth; -1; 0)
		If ($isRow & This._isAuto($c.minWidth))  // min-width: auto = taille minimale du contenu
			$minW:=This._min(((Value type($c.children)=Is collection) ? This._intrinsicW($c; -1; False; -1) : $w); $maxW)
		End if 
		$m:=This._margins($c.margin; -1)
		$sum:=$sum+This._clamp($w1; $minW; $maxW)+$m.left+$m.right
		$best:=This._max($best; This._clamp($w; $minW; $maxW)+$m.left+$m.right)
		$n:=$n+1
	End for each 
	If ($isRow & ($n>1))
		$sum:=$sum+(This._len($s.columnGap; -1; 0)*($n-1))
	End if 
	Case of 
		: (Not($isRow))
			$w:=$best
		: ($s.wrap="nowrap")
			$w:=$sum
		: ($max)
			$w:=This._max($sum; $best)
		Else 
			$w:=$best
	End case 
	return $w+$pad.left+$pad.right
	
Function _isColWrap($d : Object) : Boolean
	var $s : Object:=This._style($d.style)
	return ((($s.direction="column") | ($s.direction="column-reverse")) & ($s.wrap#"nowrap"))
	
	// Largeur max-content d'une colonne wrap de hauteur extérieure $H : somme de ses colonnes
Function _colWrapW0($d : Object; $cbW : Real; $H : Real) : Real
	var $r : Object:=This._run($d.style; $d.children; This._intrinsicW($d; $cbW; True; -1); $H; $cbW; True)
	return $r.contentCross+$r.pad.left+$r.pad.right
	
	// ----------------------------------------------------------------------------
Function _resolveFlexible($line : Collection; $mainSize : Real; $gap : Real)
	var $it : Object
	var $gaps : Real:=$gap*($line.length-1)
	var $sumHyp : Real:=0
	For each ($it; $line)
		$sumHyp:=$sumHyp+$it.hyp+$it.mStart+$it.mEnd
	End for each 
	var $grow : Boolean:=(($sumHyp+$gaps)<$mainSize)
	var $f : Real
	var $unfrozen : Integer:=0
	
	// Items inflexibles : gelés à leur taille hypothétique
	For each ($it; $line)
		$it.target:=$it.base
		$f:=$grow ? $it.grow : $it.shrink
		Case of 
			: ($f=0)
				$it.frozen:=True
			: ($grow)
				$it.frozen:=($it.base>$it.hyp)
			Else 
				$it.frozen:=($it.base<$it.hyp)
		End case 
		If ($it.frozen)
			$it.target:=$it.hyp
		Else 
			$unfrozen:=$unfrozen+1
		End if 
	End for each 
	If ($unfrozen=0)
		return   // cas le plus courant (aucun grow/shrink actif) : pas de boucle
	End if 
	
	var $initFree : Real:=This._freeSpace($line; $mainSize; $gaps)
	var $free; $sumF; $sumScaled; $total; $clamped; $cand : Real
	While ($unfrozen>0)
		$sumF:=0
		$sumScaled:=0
		For each ($it; $line)
			If (Not($it.frozen))
				$sumF:=$sumF+($grow ? $it.grow : $it.shrink)
				$sumScaled:=$sumScaled+($it.shrink*$it.innerBase)
			End if 
		End for each 
		$free:=This._freeSpace($line; $mainSize; $gaps)
		If ($sumF<1)
			$cand:=$initFree*$sumF
			If (Abs($cand)<Abs($free))
				$free:=$cand
			End if 
		End if 
		
		// Distribution proportionnelle de l'espace libre, puis correction des violations min/max
		$total:=0
		For each ($it; $line)
			If (Not($it.frozen))
				Case of 
					: ($free=0)
						$it.target:=$it.base
					: ($grow)
						$it.target:=$it.base+($free*($it.grow/$sumF))
					: ($sumScaled>0)
						$it.target:=$it.base-(Abs($free)*(($it.shrink*$it.innerBase)/$sumScaled))
					Else 
						$it.target:=$it.base
				End case 
				$clamped:=This._clamp($it.target; $it.minMain; $it.maxMain)
				$it.viol:=$clamped-$it.target
				$total:=$total+$it.viol
				$it.target:=$clamped
			End if 
		End for each 
		For each ($it; $line)
			If (Not($it.frozen))
				Case of 
					: (Abs($total)<0.0001)
						$it.frozen:=True
					: ($total>0)
						$it.frozen:=($it.viol>0)
					Else 
						$it.frozen:=($it.viol<0)
				End case 
				If ($it.frozen)
					$unfrozen:=$unfrozen-1
				End if 
			End if 
		End for each 
	End while 
	
Function _freeSpace($line : Collection; $mainSize : Real; $gaps : Real) : Real
	var $it : Object
	var $used : Real:=$gaps
	For each ($it; $line)
		$used:=$used+$it.mStart+$it.mEnd+($it.frozen ? $it.target : $it.base)
	End for each 
	return $mainSize-$used
	
	// Marges auto principales (absorbent l'espace libre positif), puis justify-content
Function _justify($line : Collection; $mainSize : Real; $gap : Real; $mode : Text; $rev : Boolean)
	var $it : Object
	var $n : Integer:=$line.length
	var $used : Real:=$gap*($n-1)
	var $autos : Integer:=0
	For each ($it; $line)
		$used:=$used+$it.target+$it.mStart+$it.mEnd
		$autos:=$autos+Num($it.mStartAuto)+Num($it.mEndAuto)
	End for each 
	var $free : Real:=$mainSize-$used
	If (($free>0) & ($autos>0))
		For each ($it; $line)
			If ($it.mStartAuto)
				$it.mStart:=$free/$autos
			End if 
			If ($it.mEndAuto)
				$it.mEnd:=$free/$autos
			End if 
		End for each 
		$free:=0
	End if 
	var $dist : Object:=This._distribute($free; $n; $mode; $rev)
	var $p : Real:=$dist.start
	For each ($it; $line)
		$p:=$p+$it.mStart
		$it.mainPos:=$p
		$p:=$p+$it.target+$it.mEnd+$gap+$dist.between
	End for each 
	
	// Taille et position transversales d'un item dans sa ligne
Function _alignCross($it : Object; $linePos : Real; $lineCross : Real; $crossRev : Boolean)
	var $hasAuto : Boolean:=($it.cStartAuto | $it.cEndAuto)
	If (($it.align="stretch") & (Not($hasAuto)) & ($it.defCross<0))
		$it.cross:=This._clamp($lineCross-$it.cStart-$it.cEnd; $it.minCross; $it.maxCross)
	Else 
		If ($it.maxC#Null)  // fit-content d'un conteneur imbriqué : l'espace disponible est la ligne (comme Chrome)
			$it.hypCross:=This._clamp(This._max($it.minC; This._min($it.maxC; $lineCross-$it.cStart-$it.cEnd)); $it.minCross; $it.maxCross)
		End if 
		$it.cross:=$it.hypCross
	End if 
	var $free : Real:=$lineCross-$it.cross-$it.cStart-$it.cEnd
	Case of 
		: ($hasAuto & ($free>0))
			Case of 
				: ($it.cStartAuto & $it.cEndAuto)
					$it.crossPos:=$linePos+$it.cStart+($free/2)
				: ($it.cStartAuto)
					$it.crossPos:=$linePos+$it.cStart+$free
				Else 
					$it.crossPos:=$linePos+$it.cStart
			End case 
		: ($hasAuto & $crossRev)
			// débordement : calé au début physique (haut/gauche) = fin logique en wrap-reverse
			$it.crossPos:=$linePos+$lineCross-$it.cEnd-$it.cross
		: ($hasAuto)
			$it.crossPos:=$linePos+$it.cStart
		: ($it.align="flex-end")
			$it.crossPos:=$linePos+$it.cStart+$free
		: ($it.align="center")
			$it.crossPos:=$linePos+$it.cStart+($free/2)
		Else   // flex-start, stretch, baseline (approximé en flex-start)
			$it.crossPos:=$linePos+$it.cStart
	End case 
	
Function _alignContent($lineCross : Collection; $crossSize : Real; $gap : Real; $multi : Boolean; $mode : Text; $rev : Boolean) : Collection
	var $pos : Collection:=[]
	var $n : Integer:=$lineCross.length
	var $i : Integer
	If (Not($multi))
		$pos.push(0)
		return $pos
	End if 
	var $used : Real:=$gap*($n-1)
	For ($i; 0; $n-1)
		$used:=$used+$lineCross[$i]
	End for 
	var $free : Real:=$crossSize-$used
	var $dist : Object
	If ($mode="stretch")
		If ($free>0)
			For ($i; 0; $n-1)
				$lineCross[$i]:=$lineCross[$i]+($free/$n)
			End for 
		End if 
		$dist:={start: 0; between: 0}
	Else 
		$dist:=This._distribute($free; $n; $mode; $rev)
	End if 
	var $p : Real:=$dist.start
	For ($i; 0; $n-1)
		$pos.push($p)
		$p:=$p+$lineCross[$i]+$gap+$dist.between
	End for 
	return $pos
	
	// Position de départ et espacement supplémentaire pour justify-content / align-content.
	// Espace libre négatif (débordement), comportement mesuré dans Chrome :
	//   space-between -> flex-start ; space-around / space-evenly -> début physique (haut/gauche)
	//   de l'axe (« safe »), donc fin logique si l'axe est inversé ; center et flex-end débordent.
Function _distribute($free : Real; $n : Integer; $mode : Text; $rev : Boolean) : Object
	var $start : Real:=0
	var $between : Real:=0
	Case of 
		: ($mode="flex-end")
			$start:=$free
		: ($mode="center")
			$start:=$free/2
		: ($mode="space-between")
			If (($free>0) & ($n>1))
				$between:=$free/($n-1)
			End if 
		: ($mode="space-around")
			If ($free>0)
				$between:=$free/$n
				$start:=$between/2
			End if 
			If (($free<0) & $rev)
				$start:=$free
			End if 
		: ($mode="space-evenly")
			If ($free>0)
				$between:=$free/($n+1)
				$start:=$between
			End if 
			If (($free<0) & $rev)
				$start:=$free
			End if 
	End case 
	return {start: $start; between: $between}
	
	// ----------------------------------------------------------------------------
Function _style($style : Object) : Object
	var $s : Object:={}
	If ($style=Null)
		$style:={}
	End if 
	$s.direction:=($style.direction=Null) ? "row" : $style.direction
	$s.wrap:=($style.wrap=Null) ? "nowrap" : $style.wrap
	$s.justifyContent:=($style.justifyContent=Null) ? "flex-start" : $style.justifyContent
	$s.alignItems:=($style.alignItems=Null) ? "stretch" : $style.alignItems
	$s.alignContent:=($style.alignContent=Null) ? "stretch" : $style.alignContent
	If ($s.alignContent="normal")
		$s.alignContent:="stretch"
	End if 
	// gaps et padding restent bruts (nombre ou "NN%") : résolus par _run
	$s.rowGap:=($style.rowGap=Null) ? $style.gap : $style.rowGap
	$s.columnGap:=($style.columnGap=Null) ? $style.gap : $style.columnGap
	$s.padding:=$style.padding
	return $s
	
	// Longueur : nombre (px) ou "NN%" de $ref (si $ref>=0) ; sinon $default ("auto", absent, % indéfini)
Function _len($v : Variant; $ref : Real; $default : Real) : Real
	Case of 
		: (Value type($v)=Is real)
			return $v
		: (This._isPct($v))
			If ($ref>=0)
				return (Num(Substring($v; 1; Length($v)-1); ".")*$ref)/100
			End if 
	End case 
	return $default
	
Function _isPct($v : Variant) : Boolean
	If (Value type($v)=Is text)
		If (Length($v)>1)
			return (Substring($v; Length($v); 1)="%")
		End if 
	End if 
	return False
	
Function _isAuto($v : Variant) : Boolean
	If (Value type($v)=Is text)
		return ($v="auto")
	End if 
	return False
	
	// Padding : nombre ou "NN%" (4 côtés), ou objet {top; right; bottom; left} ; % de $ref
Function _box($v : Variant; $ref : Real) : Object
	If (Value type($v)=Is object)
		return {top: This._len($v.top; $ref; 0); right: This._len($v.right; $ref; 0); bottom: This._len($v.bottom; $ref; 0); left: This._len($v.left; $ref; 0)}
	End if 
	var $x : Real:=This._len($v; $ref; 0)
	return {top: $x; right: $x; bottom: $x; left: $x}
	
	// Marges : comme _box, chaque côté pouvant valoir "auto" (compté 0, drapeau xxxAuto)
Function _margins($v : Variant; $ref : Real) : Object
	var $m : Object:=This._box($v; $ref)
	If (Value type($v)=Is object)
		$m.topAuto:=This._isAuto($v.top)
		$m.rightAuto:=This._isAuto($v.right)
		$m.bottomAuto:=This._isAuto($v.bottom)
		$m.leftAuto:=This._isAuto($v.left)
	Else 
		$m.topAuto:=This._isAuto($v)
		$m.rightAuto:=$m.topAuto
		$m.bottomAuto:=$m.topAuto
		$m.leftAuto:=$m.topAuto
	End if 
	return $m
	
	// Tri stable par order puis par position d'origine (tri par insertion, linéaire si déjà trié)
Function _sortByOrder($list : Collection) : Collection
	var $out : Collection:=[]
	var $it : Object
	var $j : Integer
	For each ($it; $list)
		$j:=$out.length
		While ($j>0)
			If ($out[$j-1].order<=$it.order)
				break
			End if 
			$j:=$j-1
		End while 
		$out.insert($j; $it)
	End for each 
	return $out
	
Function _clamp($v : Real; $min : Real; $max : Real) : Real
	var $r : Real:=$v
	If ($r>$max)
		$r:=$max
	End if 
	If ($r<$min)
		$r:=$min
	End if 
	If ($r<0)
		$r:=0
	End if 
	return $r
	
Function _max($a : Real; $b : Real) : Real
	return ($a>$b) ? $a : $b
	
Function _min($a : Real; $b : Real) : Real
	return ($a<$b) ? $a : $b
