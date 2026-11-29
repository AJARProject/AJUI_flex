# Tests

[← README](../../README.fr.md) · [English](../en/testing.md)

## Dans 4D

Exécuter la méthode partagée `FlexEngine_runFixture` (paramètre facultatif : tolérance en pixels,
0,1 par défaut). Elle calcule chaque cas de `Resources/fixtures/flex-fixture.json`, compare chaque
rect au rect attendu, affiche un résumé et copie un rapport JSON dans le presse-papiers.

Résultat attendu : **2342/2342**, écart maximal d'environ 0,07 px.

## Construction de la fixture

Les rects attendus viennent d'un vrai moteur flexbox, Google Chrome (version 156, headless) :

1. `tests/tools/gen_cases.js` génère les cas : les 1105 cas de la 0.1.0 (écrits à la main, une
   propriété à la fois, plus des cas aléatoires à graine fixe), 37 cas 0.2.0 écrits à la main
   (marges auto, pourcentages, taille minimale auto, imbrication jusqu'à trois niveaux,
   combinaisons) et 1200 arbres 0.2.0 aléatoires à graine fixe.
2. `tests/tools/chrome_measure.js` rend chaque cas en HTML dans Chrome via puppeteer-core et
   relève le rect de chaque élément. Les éléments feuilles contiennent une boîte de leur taille
   naturelle : Chrome voit donc les mêmes tailles intrinsèques que le moteur.
   `min-width/min-height: 0` est explicite, sauf si le cas demande `auto`.

```sh
cd tests/tools
npm install                       # puppeteer-core
node gen_cases.js cases.json
CHROME_PATH=/chemin/vers/chrome node chrome_measure.js cases.json ../../Resources/fixtures/flex-fixture.json
```

Chrome calcule en unités de 1/64 px, d'où des écarts de quelques centièmes de pixel.

## mini4d

`tests/mini4d.py` est un petit interpréteur du sous-ensemble du langage 4D utilisé par le moteur.
Il exécute les fichiers `FlexEngine.4dm` et `FlexLayout.4dm` eux-mêmes, pas une traduction, et
applique les règles de 4D qui causent le plus de bogues : précédence stricte de gauche à droite,
`:=` contre `=`, collections indexées à partir de 0, Undefined/Null, typage strict. C'est un
garde-fou, pas un remplaçant de 4D.

```sh
python3 tests/test_mini4d.py            # auto-tests de l'interpréteur
python3 tests/run_fixture_mini4d.py     # 2342/2342 attendu
python3 tests/test_adapter_mini4d.py    # adaptateur FlexLayout avec un formulaire simulé
```

`tests/fixtures/holdout-seed777.json` contient 1200 cas aléatoires supplémentaires (graine 777),
jamais utilisés pendant la mise au point du moteur ; tous passent dans mini4d.

Outils de débogage (Node et Chrome nécessaires) : `tests/probe.py cases.json` affiche côte à côte
les rects de Chrome et du moteur ; `tests/reduce.py "nom du cas"` réduit un cas en échec à un cas
minimal.

Prérequis : Python 3.9+ ; Node.js 18+ et Google Chrome seulement pour régénérer la fixture.
