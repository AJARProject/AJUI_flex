# Compatibilité

[← README](../../README.fr.md) · [English](../en/compatibility.md)

- **4D v21**, mode projet. Le code utilise le langage moderne (classes, `property`, littéraux
  objet et collection, opérateur ternaire, `return`, `break`) et a été écrit d'après la
  documentation 4D v21.
- Espace de noms du composant : `flex` (`<general component_classStore_name="flex"/>` dans
  `settings.4DSettings`).

## État de la validation

| Version | Ce qui a été vérifié | Où |
|---|---|---|
| 0.1.0 | `FlexEngine_runFixture` 1105/1105 (écart max 0,019 px), démo, espace de noms `cs.flex`, commandes `OBJECT` du composant agissant sur le formulaire hôte | **4D v21 réel** |
| 0.2.0 | Fixture 2342/2342 (écart max 0,07 px), 1200 cas hors échantillon, logique de l'adaptateur en arbre | mini4d contre Chrome 156 |

**La 0.2.0 n'a pas encore été exécutée dans 4D.** En attendant, considérer comme non vérifiés dans
4D : le nouveau code du moteur, l'adaptateur en arbre, `FlexEngine_bench` et le formulaire
`FlexDemoNested` écrit à la main (best size des boutons, ordre de superposition des rectangles et
des boutons). Merci de signaler le résultat de `FlexEngine_runFixture` et de `FlexEngine_bench`
sur votre configuration.

L'API de la 0.1.0 est inchangée en 0.2.0 : mêmes signatures, mêmes résultats sur les 1105 cas
d'origine.
