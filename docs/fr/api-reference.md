# Référence de l'API

[← README](../../README.fr.md) · [English](../en/api-reference.md)

Depuis un projet hôte, les classes s'atteignent par l'espace de noms du composant :
`cs.flex.FlexEngine`, `cs.flex.FlexLayout`.

## FlexEngine

Calcul pur, sans commande de formulaire. Les coordonnées sont des réels (non arrondis).

### layout()

```4d
$rects:=$engine.layout($container : Object; $style : Object; $items : Collection) : Collection
```

| Paramètre | Description |
|---|---|
| `$container` | Rectangle extérieur du conteneur : `{left; top; width; height}` en pixels. Toujours de taille définie. |
| `$style` | Propriétés du conteneur (voir [Propriétés](properties.md)). |
| `$items` | Descripteurs des éléments. Un élément avec `children` est un conteneur imbriqué. |

Rend un rect par élément, **dans l'ordre de `$items`** (pas dans l'ordre visuel) :
`{id; left; top; width; height}`. Le rect d'un conteneur imbriqué porte aussi `children`, la
collection des rects de ses propres éléments, en coordonnées absolues.

La collection reçue n'est pas modifiée (le moteur travaille sur une copie profonde).

### flatten()

```4d
$list:=$engine.flatten($rects : Collection) : Collection
```

Met l'arbre de rects à plat, en profondeur d'abord, chaque parent avant ses enfants.

### Descripteur d'élément

```4d
{id: "a"; width: 80; height: 24; grow: 1; shrink: 1; basis: "auto"; \
	minWidth: 0; maxWidth: 300; minHeight: 0; maxHeight: 100; \
	margin: {left: "auto"}; order: 0; alignSelf: "auto"; \
	style: {…}; children: […]}
```

Toutes les propriétés sont facultatives, sauf la taille des éléments feuilles (`width`/`height`,
0 par défaut). Valeurs : voir [Propriétés](properties.md).

### Exemple

```4d
var $engine : cs.flex.FlexEngine:=cs.flex.FlexEngine.new()
var $rects : Collection:=$engine.layout({left: 0; top: 0; width: 300; height: 100}; {gap: 8}; [\
	{id: "a"; width: 50; height: 20}; \
	{id: "g"; grow: 1; style: {direction: "column"; gap: 4}; children: [\
		{id: "g1"; width: 40; height: 20}; {id: "g2"; width: "50%"; height: 20}]}])
var $all : Collection:=$engine.flatten($rects)   // a, g, g1, g2
```

## FlexLayout (adaptateur de formulaire)

Lit les objets du formulaire, les mesure, appelle `FlexEngine` et applique le résultat avec
`OBJECT SET COORDINATES`. Travaille sur le formulaire courant.

### Constructeur

```4d
$flex:=cs.flex.FlexLayout.new($container : Text; $items : Variant; $style : Object)
```

| Paramètre | Description |
|---|---|
| `$container` | Nom de l'objet conteneur, ou `""` pour toute la fenêtre / le sous-formulaire. |
| `$items` | Préfixe de noms (Text), ou collection de noms et/ou de descripteurs. |
| `$style` | Propriétés du conteneur. |

Un descripteur est un descripteur d'élément du moteur, avec `name` (nom de l'objet de formulaire)
au lieu de `id`. Les objets sont mesurés une fois, à la construction (voir `measure()`).

### Options d'arbre

Un descripteur qui a des `children` est un conteneur imbriqué :

| Propriété | Description |
|---|---|
| `children` | Préfixe de noms (Text) ou collection, mêmes règles que `$items`. |
| `style` | Propriétés du conteneur imbriqué. |
| `name` | Facultatif. `""` (ou absent) : groupe logique sans objet de formulaire. Un conteneur nommé (un rectangle de fond, par exemple) reçoit le rect calculé. |

```4d
Form.flex:=cs.flex.FlexLayout.new(""; [\
	{name: ""; style: {gap: 6}; children: "tb_"}; \
	{name: "rectMain"; grow: 1; basis: 0; style: {wrap: "wrap"; gap: 10; padding: 12}; children: "card_"}]; \
	{direction: "column"; padding: 8; gap: 8})
```

### apply()

```4d
$rects:=$flex.apply() : Collection
```

Calcule tout l'arbre et déplace les objets. Les bords (et non les tailles) sont arrondis au pixel :
deux voisins ne laissent jamais d'espace d'un pixel. Les objets invisibles sont ignorés, comme
avec `display: none` ; un conteneur nommé invisible retire tout son sous-arbre. Rend la liste à
plat des rects.

### item()

```4d
$descriptor:=$flex.item($name : Text) : Object
```

Rend le descripteur d'un objet, recherché dans tout l'arbre, ou `Null`. On le modifie puis on
rappelle `apply()`.

### measure()

```4d
$flex.measure() : cs.flex.FlexLayout
```

Remesure les objets feuilles : `OBJECT GET BEST SIZE`, ou la taille actuelle pour les objets sans
*best size* (rectangles, par exemple). À rappeler après un changement de libellé. Un
`width`/`height` fixé dans un descripteur prime sur la taille mesurée.

### bounds()

Rend le rect du conteneur `{left; top; width; height}` en coordonnées du formulaire.

### Propriétés

`container` (Text), `style` (Object), `items` (Collection de descripteurs), `engine`
(`cs.flex.FlexEngine`). `style` et `items` peuvent être modifiés directement avant `apply()`.
