# Exemples

[← README](../../README.fr.md) · [English](../en/examples.md)

Tous les exemples sont des méthodes formulaire avec `On Load` et `On Resize` cochés ; seule la
partie `On Load` est montrée. `On Resize` appelle simplement `Form.flex.apply()`.

## Barre d'outils avec un bouton poussé à droite

Objets `tb_new`, `tb_open`, `tb_save`, `tb_help`, dans un rectangle `toolbar`.

```4d
Form.flex:=cs.flex.FlexLayout.new("toolbar"; [\
	"tb_new"; "tb_open"; "tb_save"; \
	{name: "tb_help"; margin: {left: "auto"}}]; \
	{alignItems: "center"; gap: 6; padding: 4})
Form.flex.apply()
```

## Grille avec retour à la ligne

Des cartes `card_1` … `card_n` qui passent à la ligne quand la fenêtre se rétrécit. Chaque carte
peut grandir jusqu'à 220 px pour que les lignes restent remplies.

```4d
var $items : Collection:=[]
var $name : Text
For each ($name; ["card_1"; "card_2"; "card_3"; "card_4"; "card_5"; "card_6"])
	$items.push({name: $name; grow: 1; maxWidth: 220})
End for each 
Form.flex:=cs.flex.FlexLayout.new("grid"; $items; {wrap: "wrap"; gap: 10; padding: 10; alignContent: "flex-start"})
Form.flex.apply()
```

## Mise en page imbriquée : barre d'outils, barre latérale, contenu, pied de page

Toute la fenêtre, en un seul appel. Les groupes `name: ""` n'ont pas d'objet de formulaire ;
`rectSide` et `rectMain` sont des rectangles de fond qui reçoivent leur rect.

```4d
Form.flex:=cs.flex.FlexLayout.new(""; [\
	{name: ""; style: {gap: 6; alignItems: "center"}; children: [\
		"tb_1"; "tb_2"; "tb_3"; {name: "tb_help"; margin: {left: "auto"}}]}; \
	{name: ""; grow: 1; basis: 0; style: {gap: 8}; children: [\
		{name: "rectSide"; shrink: 0; style: {direction: "column"; gap: 6; padding: 8}; children: "side_"}; \
		{name: "rectMain"; grow: 1; basis: 0; style: {wrap: "wrap"; gap: 10; padding: 12; alignContent: "flex-start"}; children: "card_"}]}; \
	{name: ""; style: {alignItems: "center"}; children: [\
		"ft_status"; {name: "ft_close"; margin: {left: "auto"}}]}]; \
	{direction: "column"; padding: 8; gap: 8})
Form.flex.apply()
```

`basis: 0` avec `grow: 1` correspond au `flex: 1` habituel : l'élément prend l'espace restant,
quelle que soit la taille de son contenu.

Les préfixes ne doivent pas se recouvrir d'un niveau à l'autre (`card_` attraperait aussi
`card_side_1`). Utiliser des préfixes distincts ou des collections de noms.

## Pourcentages

Deux colonnes à 30 % / 70 % moins le gap, avec un padding de 2 % :

```4d
Form.flex:=cs.flex.FlexLayout.new("box"; [\
	{name: "left"; basis: "30%"; shrink: 1}; \
	{name: "right"; basis: "70%"; shrink: 1}]; \
	{gap: 10; padding: "2%"})
Form.flex.apply()
```

Les deux bases plus le gap dépassent 100 % : les deux colonnes rétrécissent en proportion de leur
base.

## Moteur seul

```4d
var $engine : cs.flex.FlexEngine:=cs.flex.FlexEngine.new()
var $rects : Collection:=$engine.layout({left: 0; top: 0; width: 400; height: 40}; {alignItems: "center"; gap: 4}; [\
	{id: "ok"; width: 80; height: 24; margin: {left: "auto"}}; \
	{id: "cancel"; width: 80; height: 24}])
// ok : left 236, cancel : left 320
```
