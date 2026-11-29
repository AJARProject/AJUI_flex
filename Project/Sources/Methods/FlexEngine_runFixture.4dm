//%attributes = {"shared":true}
// Rejoue la fixture de référence (rects mesurés dans Google Chrome) dans FlexEngine et rapporte les écarts.
// Usage : $report:=FlexEngine_runFixture   (tolérance par défaut 0.1 px)
// Le rapport JSON est aussi copié dans le presse-papiers.
#DECLARE($tolerance : Real) : Object

var $tol : Real:=($tolerance=0) ? 0.1 : $tolerance
var $fixture : Object:=JSON Parse(File("/RESOURCES/fixtures/flex-fixture.json").getText())
var $engine : cs.FlexEngine:=cs.FlexEngine.new()
var $report : Object:={reference: $fixture.engine; tolerance: $tol; total: 0; passed: 0; maxDiff: 0; failures: []}
var $case; $got; $exp : Object
var $rects; $diffs : Collection
var $i : Integer
var $p : Text
var $d : Real

For each ($case; $fixture.cases)
	$report.total:=$report.total+1
	// v2 : les conteneurs imbriqués rendent leurs enfants dans .children ; flatten() donne l'ordre de la fixture
	$rects:=$engine.flatten($engine.layout($case.container; $case.style; $case.items))
	$diffs:=[]
	If ($rects.length#$case.expected.length)
		$diffs.push("nombre de rects : 4D="+String($rects.length)+" Chrome="+String($case.expected.length))
	End if 
	For ($i; 0; (($rects.length<$case.expected.length) ? $rects.length : $case.expected.length)-1)
		$got:=$rects[$i]
		$exp:=$case.expected[$i]
		For each ($p; ["left"; "top"; "width"; "height"])
			$d:=Abs($got[$p]-$exp[$p])
			If ($d>$report.maxDiff)
				$report.maxDiff:=$d
			End if 
			If ($d>$tol)
				$diffs.push($exp.id+"."+$p+" 4D="+String($got[$p])+" Chrome="+String($exp[$p]))
			End if 
		End for each 
	End for 
	If ($diffs.length=0)
		$report.passed:=$report.passed+1
	Else 
		$report.failures.push({name: $case.name; style: $case.style; diffs: $diffs})
	End if 
End for each 

SET TEXT TO PASTEBOARD(JSON Stringify($report; *))
ALERT("FlexEngine : "+String($report.passed)+"/"+String($report.total)+" cas conformes à "+$report.reference+" (écart max "+String($report.maxDiff)+" px). Rapport copié dans le presse-papiers.")
return $report
