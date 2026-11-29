//%attributes = {"shared":true}
// Mesure les temps de FlexEngine (Milliseconds) et copie un rapport JSON dans le presse-papiers.
// Usage : $report:=FlexEngine_bench   (ou FlexEngine_bench(50) pour 50 répétitions par mesure ; 20 par défaut)
// À lancer en interprété ET en compilé : le rapport indique le mode (compiled).
#DECLARE($repeat : Integer) : Object

var $rep : Integer:=($repeat<=0) ? 20 : $repeat
var $engine : cs.FlexEngine:=cs.FlexEngine.new()
var $build : Integer
var $version : Text:=Application version($build)
var $report : Object:={version: $version; build: $build; compiled: Is compiled mode; repeat: $rep; unit: "ms par layout (moyenne)"; flat: []; nested: []}
var $items; $rects : Collection
var $i; $k; $iter; $depth; $start; $count : Integer
var $n : Real  // élément de collection (numérique = Real)
var $ms : Real
var $flat : Object:={direction: "row"; wrap: "wrap"; gap: 4; padding: 8; justifyContent: "space-between"; alignItems: "center"}

// 1. Liste à plat (wrap), N items
For each ($n; [10; 100; 500; 1000])
	$items:=[]
	For ($i; 1; $n)
		$items.push({id: "i"+String($i); width: 20+(($i*7)%9)*10; height: 14+(($i*3)%5)*6; grow: (($i%3)=0) ? 1 : 0; margin: (($i%10)=0) ? {left: "auto"} : 0})
	End for 
	$iter:=($n>=500) ? (($rep+3)\4) : $rep
	$start:=Milliseconds
	For ($k; 1; $iter)
		$rects:=$engine.layout({left: 0; top: 0; width: 800; height: 600}; $flat; $items)
	End for 
	$ms:=(Milliseconds-$start)/$iter
	$report.flat.push({items: $n; iterations: $iter; ms: $ms; msPerItem: $ms/$n})
End for each 

// 2. Flex imbriqué : 4 enfants par niveau, 1 à 5 niveaux (4 à 1024 feuilles)
For ($depth; 1; 5)
	$items:=FlexBench_tree($depth; 4; 0)
	$count:=4^$depth
	$iter:=($depth>=4) ? (($rep+3)\4) : $rep
	$start:=Milliseconds
	For ($k; 1; $iter)
		$rects:=$engine.flatten($engine.layout({left: 0; top: 0; width: 1000; height: 800}; {direction: "column"; gap: 4; padding: 4}; $items))
	End for 
	$ms:=(Milliseconds-$start)/$iter
	$report.nested.push({depth: $depth; leaves: $count; rects: $rects.length; iterations: $iter; ms: $ms})
End for 

SET TEXT TO PASTEBOARD(JSON Stringify($report; *))
ALERT("FlexEngine_bench terminé ("+($report.compiled ? "compilé" : "interprété")+"). 1000 items à plat : "+String($report.flat[3].ms; "###0.0")+" ms ; 5 niveaux (1024 feuilles) : "+String($report.nested[4].ms; "###0.0")+" ms. Rapport JSON copié dans le presse-papiers.")
return $report
