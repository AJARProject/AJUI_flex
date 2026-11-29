# Mesures de performances

[← README](../../README.fr.md) · [English](../en/benchmark.md)

Exécuter la méthode partagée `FlexEngine_bench` (paramètre facultatif : répétitions par mesure,
20 par défaut ; le quart pour les plus gros cas). Elle chronomètre `layout()` avec `Milliseconds`
et copie un rapport JSON dans le presse-papiers (version de 4D, mode compilé ou interprété, ms
moyennes par mise en page).

Scénarios :

| Scénario | Tailles |
|---|---|
| À plat, `wrap`, `grow` et marges auto mélangés | 10, 100, 500, 1000 éléments |
| Imbriqué, 4 enfants par niveau, ligne/colonne alternées, `wrap` | profondeur 1 à 5 (4 à 1024 feuilles, jusqu'à 1364 rects) |

À lancer en interprété et en compilé.

## Chiffres indicatifs (pas 4D)

`tests/bench_mini4d.py` exécute les mêmes scénarios dans mini4d. Ces chiffres viennent d'un
interpréteur Python et ne disent rien de la vitesse de 4D ; ils montrent seulement l'évolution du
coût :

- à plat, le coût est linéaire, à peu près le même par élément de 10 à 1000 éléments ;
- en imbriqué, le coût par rect augmente avec la profondeur, car chaque niveau mesure ses
  sous-arbres. Les tailles intrinsèques sont mémorisées pendant un appel à `layout()`, ce qui a
  divisé par 8 environ le temps du cas à 5 niveaux dans mini4d.

Les temps réels dans 4D restent à mesurer.
