//%attributes = {"invisible":true}
// Arbre de test pour FlexEngine_bench : $branch enfants par niveau, $depth niveaux, directions alternées
#DECLARE($depth : Integer; $branch : Integer; $level : Integer) : Collection
var $out : Collection:=[]
var $i : Integer
For ($i; 1; $branch)
	If ($depth<=1)
		$out.push({id: "l"+String($level)+"_"+String($i); width: 20+(($i*7)%5)*10; height: 14+(($i*3)%4)*6; grow: (($i%3)=0) ? 1 : 0})
	Else 
		$out.push({id: "n"+String($level)+"_"+String($i); grow: 1; \
			style: {direction: ((($level%2)=0) ? "column" : "row"); wrap: "wrap"; gap: 4; padding: 2; alignItems: "center"}; \
			children: FlexBench_tree($depth-1; $branch; $level+1)})
	End if 
End for 
return $out
