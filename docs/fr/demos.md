# Démos

[← README](../../README.fr.md) · [English](../en/demos.md)

Les deux démos sont des méthodes partagées, exécutables depuis le projet hôte.

## FlexLayout_demo (un niveau)

Ouvre `FlexDemo` : un conteneur et six boutons, avec des boutons qui font défiler les valeurs de
`direction`, `wrap`, `justifyContent`, `alignItems`, `alignContent`, `gap`, et `grow` sur un
élément. Redimensionner la fenêtre pour voir le retour à la ligne et l'alignement réagir.

## FlexLayout_demoNested (imbriqué)

Ouvre `FlexDemoNested` : une barre d'outils dont le bouton *Aide* est poussé à droite par une
marge auto, une barre latérale en colonne, une grille de cartes avec retour à la ligne et un pied
de page. Une carte a `grow: 1`. Le bouton du pied de page masque ou affiche la barre latérale : la
zone principale récupère la place libérée au `apply()` suivant.

La méthode formulaire de `FlexDemoNested` est un exemple complet d'arbre déclaratif.
