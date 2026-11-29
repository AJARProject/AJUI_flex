# Limites

[← README](../../README.fr.md) · [English](../en/limitations.md)

- AJUI_flex déplace des objets 4D existants ; ce n'est pas un moteur de rendu CSS. La mise en page
  se fait à l'appel de `apply()` (en général sur `On Load`, `On Resize` ou après un changement),
  pas en continu.
- `minWidth`/`minHeight` valent 0 par défaut, et non `auto` comme en CSS. `"auto"` est disponible
  élément par élément.
- L'alignement `baseline` se comporte comme `flex-start`.
- Non pris en charge : `flex-basis: content`, `start`/`end` et autres mots-clés logiques,
  `writing-mode`, `aspect-ratio`, enfants en `position: absolute`, `visibility: collapse`.
- Le conteneur racine a toujours une taille définie (objet conteneur ou fenêtre). Seuls les
  conteneurs imbriqués prennent la taille de leur contenu.
- La taille naturelle d'une feuille est son *best size* 4D ; pour les objets qui n'en ont pas
  (rectangles, groupes…), c'est la taille à la construction. Rappeler `measure()` après un
  changement de libellé. Le *best size* peut ne pas inclure le cadre d'un bouton : fixer
  `width`/`height` si besoin.
- Les pourcentages sont testés contre Chrome au premier niveau et dans quelques cas imbriqués
  écrits à la main ; les cas imbriqués aléatoires n'utilisent pas de pourcentages, donc les `gap`
  et `padding` en % imbriqués sont peu couverts.
- L'adaptateur arrondit les bords au pixel ; le moteur rend des réels.
- Dans l'arbre déclaratif, un préfixe ne doit pas attraper des noms qui appartiennent à un
  conteneur imbriqué.
