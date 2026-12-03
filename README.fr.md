# AJUI_flex

[English](README.md) · **Français**

La mise en page flexbox de CSS pour les formulaires 4D, en pur code 4D v21.

AJUI_flex est un composant 4D (mode projet) qui implémente l'algorithme de mise en page du
[module W3C CSS Flexible Box Layout Level 1](https://www.w3.org/TR/css-flexbox-1/#layout-algorithm)
et l'applique aux objets d'un formulaire 4D. On décrit un conteneur et ses éléments comme en CSS
(direction, retour à la ligne, justification, alignement, gap, grow, shrink…), et AJUI_flex
déplace et redimensionne les objets du formulaire. Sans plug-in ni zone web.

```4d
Case of 
	: (FORM Event.code=On Load)
		Form.flex:=cs.flex.FlexLayout.new("box"; "item_"; {wrap: "wrap"; justifyContent: "space-between"; alignItems: "center"; gap: 8; padding: 10})
		Form.flex.item("item_3").grow:=1
		Form.flex.apply()
	: (FORM Event.code=On Resize)
		Form.flex.apply()
End case 
```

## Fonctionnalités

- Résolution complète des longueurs flexibles (§9.7) : grow, shrink pondéré par la base, bornes
  min/max avec gel, sommes de facteurs inférieures à 1.
- `direction`, `wrap` (y compris `wrap-reverse`), `justifyContent`, `alignItems`, `alignSelf`,
  `alignContent`, `gap` / `rowGap` / `columnGap`, `padding`, `margin`, `order`.
- Marges `auto` sur les deux axes (pousser un bouton à droite avec `margin: {left: "auto"}`).
- Pourcentages (`"25%"`) pour basis, width/height, min/max, marges, padding et gaps.
- Conteneurs flex imbriqués : un élément qui a des `children` est lui-même un conteneur flex,
  dimensionné selon son contenu, et tout l'arbre est posé en un seul appel.
- `minWidth`/`minHeight: "auto"` en option (taille minimale selon le contenu).
- Un moteur de calcul pur (`FlexEngine`), sans commande de formulaire, réutilisable pour
  l'impression, le SVG ou tout ce qui a besoin de rectangles, et un adaptateur de formulaire
  (`FlexLayout`).

## État

| | |
|---|---|
| 0.1.0 (flexbox à un niveau) | Validée dans 4D v21 : `FlexEngine_runFixture` 1105/1105, démo OK. |
| 0.2.0 (marges auto, %, imbrication) | Validée contre Google Chrome avec *mini4d*, un petit interpréteur qui exécute le source `.4dm` lui-même (2342/2342 cas). **Pas encore exécutée dans 4D.** |

Détails dans [Compatibilité](docs/fr/compatibility.md).

## Documentation

- [Prise en main](docs/fr/getting-started.md) : installation comme composant, première mise en page
- [Référence de l'API](docs/fr/api-reference.md) : `FlexEngine`, `FlexLayout`
- [Propriétés](docs/fr/properties.md) : propriétés prises en charge, comparées à CSS
- [Exemples](docs/fr/examples.md) : barre d'outils, grille, mise en page imbriquée, pourcentages
- [Démos](docs/fr/demos.md)
- [FlexGuide](docs/fr/flexguide.md) : guide interactif des propriétés prises en charge (`FlexLayout_guide`, cinq langues)
- [Réduire l'empreinte](docs/fr/reduire-empreinte.md) : options pour alléger le composant généré (guide seulement, rien d'implémenté)
- [Tests](docs/fr/testing.md) : fixture mesurée dans Chrome, mini4d
- [Mesures de performances](docs/fr/benchmark.md)
- [Limites](docs/fr/limitations.md) : différences avec CSS
- [Compatibilité](docs/fr/compatibility.md)
- [Historique des versions](CHANGELOG.md) (en anglais)

## Organisation du dépôt

```
Project/            projet 4D (le composant : classes, méthodes, formulaires)
Resources/fixtures/ fixture de référence utilisée par FlexEngine_runFixture
docs/en, docs/fr    documentation
tests/              interpréteur mini4d et scripts de test (Python)
tools/              générateurs et vérificateur du formulaire FlexGuide et de ses traductions (Python)
tests/tools/        génération de la fixture et mesure dans Chrome (Node.js)
```

La racine du dépôt est la racine du composant : on le clone à côté du projet hôte et on le
déclare dans `dependencies.json` (voir [Prise en main](docs/fr/getting-started.md)).

Les commentaires du code et les formulaires de démo sont en français.

## Auteur

Maurice Inzirillo, AJAR S.A.

## Licence

[MIT](LICENSE) © 2026 Maurice Inzirillo / AJAR S.A.
