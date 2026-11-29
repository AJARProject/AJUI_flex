# Propriétés

[← README](../../README.fr.md) · [English](../en/properties.md)

Les longueurs sont des nombres (pixels) ou des pourcentages en texte, comme `"25%"`.

## Conteneur (`$style`, ou `style` d'un élément imbriqué)

| Propriété | CSS | Valeurs | Défaut |
|---|---|---|---|
| `direction` | `flex-direction` | `row`, `row-reverse`, `column`, `column-reverse` | `row` |
| `wrap` | `flex-wrap` | `nowrap`, `wrap`, `wrap-reverse` | `nowrap` |
| `justifyContent` | `justify-content` | `flex-start`, `flex-end`, `center`, `space-between`, `space-around`, `space-evenly` | `flex-start` |
| `alignItems` | `align-items` | `stretch`, `flex-start`, `flex-end`, `center`, `baseline`¹ | `stretch` |
| `alignContent` | `align-content` | `stretch`, `flex-start`, `flex-end`, `center`, `space-between`, `space-around`, `space-evenly` | `stretch` (CSS `normal`) |
| `gap` | `gap` | longueur | 0 |
| `rowGap`, `columnGap` | `row-gap`, `column-gap` | longueur (prime sur `gap`) | `gap` |
| `padding` | `padding` | longueur, ou `{top; right; bottom; left}` | 0 |

## Élément

| Propriété | CSS | Valeurs | Défaut |
|---|---|---|---|
| `id` (moteur) / `name` (adaptateur) | | nom de l'objet ; `""` pour un groupe logique | |
| `width`, `height` | `width`, `height` | nombre : taille naturelle, encore étirable ; `"NN%"` : taille définie, non étirée (comme en CSS) | mesurée (adaptateur) |
| `grow` | `flex-grow` | nombre ≥ 0 | 0 |
| `shrink` | `flex-shrink` | nombre ≥ 0 | 1 |
| `basis` | `flex-basis` | longueur, ou `"auto"` | `auto` |
| `minWidth`, `minHeight` | `min-width`, `min-height` | longueur, ou `"auto"` (minimum du contenu) | **0**² |
| `maxWidth`, `maxHeight` | `max-width`, `max-height` | longueur | aucun |
| `margin` | `margin` | longueur ou `"auto"`, ou `{top; right; bottom; left}` | 0 |
| `order` | `order` | entier (tri stable) | 0 |
| `alignSelf` | `align-self` | `auto`, `stretch`, `flex-start`, `flex-end`, `center`, `baseline`¹ | `auto` |
| `style`, `children` | (`display: flex` imbriqué) | style du conteneur et éléments enfants | |

¹ `baseline` se comporte comme `flex-start` : 4D n'expose pas la ligne de base du texte d'un objet.
² CSS utilise `auto`. Le défaut 0 conserve le comportement de la 0.1.0 ; utiliser `"auto"` ou
`shrink: 0` pour qu'un objet ne rétrécisse pas sous sa taille naturelle.

## Pourcentages

Comme en CSS :
- marges et padding se calculent sur la **largeur** du bloc conteneur, sur les deux axes ;
- `gap` se calcule sur son propre axe ;
- `basis` se calcule sur la taille principale du conteneur ;
- `width`/`height` et min/max se calculent sur la taille intérieure du conteneur.

Un pourcentage qui dépend d'une taille indéfinie (par exemple la hauteur d'un conteneur imbriqué
dont la hauteur vient de son contenu) compte pour 0.

## Marges auto

Sur l'axe principal, les marges `auto` prennent l'espace libre positif **avant** l'application de
`justifyContent`. Sur l'axe transversal, elles centrent ou poussent l'élément et priment sur
`alignSelf`. Avec `grow`, les éléments grandissent d'abord : les marges auto n'ont que l'espace
restant.

## Comportements alignés sur Chrome

La fixture est mesurée dans Chrome ; quand la spécification laisse une marge d'interprétation, le
moteur suit Chrome :
- débordement : `space-between` se replie sur `flex-start` ; `space-around` et `space-evenly` se
  replient sur le début physique de l'axe ; `center` déborde des deux côtés, `flex-end` au début ;
- la taille max-content d'un conteneur imbriqué utilise les contributions de ses enfants bornées
  par un `basis` défini ; avec `wrap`, c'est max(somme, plus grand enfant) ; une colonne `wrap` de
  hauteur définie est aussi large que la somme de ses colonnes ;
- un conteneur imbriqué ne rétrécit jamais sous son padding.
