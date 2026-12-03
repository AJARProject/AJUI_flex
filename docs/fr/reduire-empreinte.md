# Réduire l'empreinte du composant AJUI_flex

[← README](../../README.fr.md) · [English](../en/footprint-reduction.md)

Ce guide recense les moyens de réduire la taille du composant AJUI_flex une fois compilé et généré, pour ceux que cela intéresse. **Aucune de ces options n'est mise en œuvre dans ce dépôt** : le projet reste tel quel (démo, formulaires et ressources comprises). Les gains annoncés sont des **estimations** calculées à partir de la taille des fichiers, **pas des mesures faites dans 4D** ; la section 4 explique comment mesurer.

## 1. Ce qui compose AJUI_flex

| Bloc | Contenu | Taille |
|---|---|---|
| Runtime minimal | `FlexEngine` (27 945 o, 787 lignes), `FlexLayout` (5 524 o, 148 l.), `FlexLayout_formObjects` (504 o, appelée par `FlexLayout.4dm` ligne 43) | **33 973 o, 951 l.** |
| Fichiers de projet | `AJUI_flex.4DProject`, `catalog.4DCatalog`, `settings.4DSettings` (déclare le namespace `flex`), `folders.json` | 1 254 o |
| Démo, guide, bench | 24 fichiers : formulaires `FlexDemo`, `FlexDemoNested`, `FlexGuide` (20 199 o), classe `FlexGuideState` (21 991 o), méthodes `FlexDemo*`, `FlexGuide_*`, `FlexLayout_demo*`, `FlexLayout_guide`, `FlexEngine_bench`, `FlexEngine_runFixture`, `FlexBench_tree` | **57 860 o, 1 812 l.** |
| `Resources/` | 5 × `FlexGuide.xlf` (95 811 o) et `fixtures/flex-fixture.json` (4 467 919 o) | **4 563 730 o** |
| Hors projet (jamais dans un build) | `tests/` 3 275 511 o (dont `holdout-seed777.json`, 3,18 Mo), `docs/` 65 273 o, `tools/` 58 786 o | — |

Total de `Project/` : 31 fichiers, 93 087 o, 2 814 lignes.

Méthodes partagées (`//%attributes = {"shared":true}`) : `FlexLayout_demo`, `FlexLayout_demoNested`, `FlexLayout_guide`,
`FlexEngine_bench`, `FlexEngine_runFixture`. Toutes les autres sont `invisible`. Le moteur n'est joignable que par les classes,
via le namespace `flex` : `cs.flex.FlexEngine`, `cs.flex.FlexLayout` (`Project/Sources/settings.4DSettings`,
`component_classStore_name="flex"`). `cs.flex.FlexGuideState` est exposée aussi, puisque toutes les classes du composant le sont.

La fixture représente environ 98 % des `Resources/`. Elle n'est lue que par `FlexEngine_runFixture`
(`File("/RESOURCES/fixtures/flex-fixture.json")`, ligne 8) et par les scripts Python de `tests/`.

« Runtime minimal » désigne ce dont un hôte a besoin pour utiliser le composant ; « démo » ce qui n'est utile que pour le montrer ou le tester.

## 2. Ce que dit la documentation 4D v21 (et ce qu'elle ne dit pas)

Les chemins sont ceux de la documentation 4D v21 embarquée dans l'environnement de travail (dossier `docs/`).

**Ce qu'elle dit**

- **Contenu d'un composant compilé** (`docs/Desktop/building.md`, § « Build component ») : le dossier `<destination>/Components/<Nom>.4dbase/Contents/` contient le `.4DZ` (la structure compilée), un dossier `Resources` (« any associated Resources are automatically copied into this folder ») et un `Info.plist`. Le `.4DZ` est décrit au § « Build compiled structure » comme « essentially a zipped (packed) version of the project folder ».
- **Ce que l'hôte voit** (`docs/Extensions/develop-components.md`, § « Protection of components: compilation ») : pour un composant compilé, seules les méthodes partagées, les classes et les fonctions sont visibles ; « the other project methods of the matrix project will never appear ». Elles sont masquées, mais la doc ne dit pas qu'elles sont retirées du `.4DZ`.
- **Partage des méthodes** (§ « Sharing of project methods ») : une méthode n'est appelable par l'hôte que si « Shared by components and host project » est coché (attribut `shared`).
- **Partage des classes** (§ « Sharing of classes ») : les classes ne sont exposées que si un namespace est déclaré. Une classe ou une fonction préfixée par `_` est « hidden » : elle n'apparaît plus dans la complétion, mais reste utilisable si on connaît son nom. Ce n'est donc pas un moyen de réduire la taille.
- **Formulaires** (§ « Use of forms ») : seuls les formulaires projet sont utilisables ; « inside a component, referencing a host project form using `DIALOG` or `Open form window` will throw an error » : un formulaire appelé par le composant doit appartenir au composant. À l'inverse, un hôte ouvre sans difficulté ses propres formulaires, qui s'appuient sur les classes du composant.
- **Pas de sous-composants.** « a component cannot use "sub-components" itself » (`docs/Extensions/develop-components.md`, § Basics) et, à la génération, « Any other components and/or plugins folders are not copied (a component cannot use plug-ins or other components) » (`docs/Desktop/building.md`, § Build component). Ici AJUI_flex n'a pas de dépendance ; ce point concerne AJUI_Alignment, qui dépend de lui.
- **Dépendances** (`docs/Project/components.md`) : un composant local déclaré dans `dependencies.json` est cherché au même niveau que le dossier du projet (§ « Local components ») ; ailleurs, `environment4d.json` donne un chemin relatif (relatif à ce fichier) ou absolu (§ « Customizing component paths », « Relative paths vs absolute paths »). Pour GitHub, la release est une archive ZIP que le mainteneur compose (§ « Configuring the GitHub repository ») : son contenu est donc entièrement sous contrôle.
- **Détection composant / hôte** : `Structure file` comparé à `Structure file(*)` (`docs/commands-legacy/structure-file.md`, exemple 2 : « True if method is called from a component ») ; `COMPONENT LIST` (`docs/commands-legacy/component-list.md`) ; `Is compiled mode` (`docs/commands-legacy/is-compiled-mode.md`) ne donne que le mode compilé ou interprété.
- **Fichier d'aide à la complétion** : avec l'option « Generate syntax file for code completion when compiled » (`docs/settings/general.md`) et un namespace déclaré, un fichier JSON est créé dans `Resources/en.lproj` (`docs/Extensions/develop-components.md`, § « Code completion for compiled components »). Il s'ajoute donc aux Resources du composant.

**Ce qu'elle ne dit pas**

- **Aucun mécanisme natif pour exclure des formulaires, des méthodes ou des fichiers de `Resources/`** à la génération d'un composant n'est décrit dans la documentation embarquée. La page « Compiled structure » de `docs/Desktop/building.md` ne propose que « Build compiled structure », « Include related folders » (structure compilée) et « Build component ».
- **Pas de préprocesseur** : la documentation ne décrit pas de compilation conditionnelle. Les « compiler directives » qu'elle mentionne (`docs/Concepts/interpreted.md`) servent au typage des variables.
- **Effet de la compilation sur la taille** des formulaires et des Resources : non chiffré dans la doc. Seule indication : les Resources sont copiés tels quels à côté du `.4DZ`.
- **`buildApp.4DSettings`** : la doc embarquée y renvoie (`docs/Desktop/building.md`, § « buildApp.4DSettings » ; `docs/commands-legacy/build-application.md`) vers la page externe « 4D XML Keys BuildApplication » (doc.4d.com). **Cette page n'a pas pu être consultée** pour ce guide : on ne peut donc pas affirmer qu'aucune clé d'exclusion n'existe. À vérifier avant de conclure.
- **Build4D** (`https://github.com/4d-depot/Build4D`, cité en `docs/Desktop/building.md`) : sa page n'a pas pu être lue (contenu vide), ses options d'exclusion éventuelles sont inconnues.

## 3. Options

Elles se combinent (A puis B, par exemple). Toutes visent le même objectif : que le composant généré ne contienne que le runtime minimal d'AJUI_flex (`Classes/FlexEngine.4dm`, `Classes/FlexLayout.4dm`, `Methods/FlexLayout_formObjects.4dm`, plus `Project/AJUI_flex.4DProject`, `Sources/catalog.4DCatalog`, `Sources/settings.4DSettings`).

### Option A : sortir la fixture des `Resources/`

- **Principe** : `Resources/fixtures/flex-fixture.json` (4,47 Mo) ne sert qu'à valider le moteur. La placer hors du dossier `Resources/` évite qu'elle soit copiée à côté du `.4DZ` (`docs/Desktop/building.md`, § « Build component »).
- **Public** : tout le monde ; c'est le gain le plus gros pour un effort faible.
- **Étapes**
  1. Déplacer le fichier hors de `Resources/`, par exemple vers `tests/fixtures/flex-fixture.json` (le dossier contient déjà `holdout-seed777.json`).
  2. Mettre à jour les références, relevées avec `rg "flex-fixture"` : `tests/run_fixture_mini4d.py` (ligne 6), `tests/reduce.py` (ligne 39), `tests/tools/package.json` (script `measure`), `docs/en/testing.md` et `docs/fr/testing.md` (lignes 8 et 30), `README.md` et `README.fr.md` (liste « Organisation du dépôt »).
  3. `FlexEngine_runFixture` lit `File("/RESOURCES/fixtures/flex-fixture.json")` (ligne 8) : dans un composant, `/RESOURCES` désigne ses propres Resources. Faire de cette méthode une méthode du **projet de test** (un hôte qui contient la fixture dans son propre `Resources/`), ou lui passer le chemin du fichier en paramètre. À noter : `FlexEngine_runFixture` est une méthode partagée documentée (`docs/en/testing.md`) ; changer sa signature est une modification de l'API publique.
  4. Relancer `python3 tests/run_fixture_mini4d.py` (attendu : 2342/2342).
- **Gain estimé** (somme de tailles de fichiers, **estimation, pas une mesure 4D**) : `Resources/` de 4 563 730 o à 95 811 o (−98 %). Aucun gain sur `Project/`.
- **Risques** : la validation « 1105/1105 dans 4D » (README) perd son chemin habituel tant que la méthode n'est pas déplacée ; chemins de test à corriger.
- **Testable hors 4D** : les scripts mini4d après correction des chemins. **Pas testable sans 4D** : `FlexEngine_runFixture` dans son nouvel emplacement.

### Option B : un projet hôte de démo séparé

- **Principe** : le composant ne contient que le runtime ; la démo, les formulaires associés, les `.xlf` et les tests vivent dans un **second projet 4D** (hôte) qui dépend du composant. Le composant n'embarque alors rien de la démo, sans aucune clé de build spécifique, et la démo reste complète quand l'hôte est lancé seul. Les formulaires de l'hôte utilisent les classes du composant par son namespace (`docs/Extensions/develop-components.md`, § « Sharing of classes » ; « Use of forms »).
- **Public** : mainteneurs qui veulent une séparation durable, sans dépendre d'une fonction de génération.
- **Étapes**
  1. Créer un second projet 4D (hôte de démo), par exemple `demo/` dans le dépôt, ou un dépôt voisin.
  2. Y déplacer : les formulaires `FlexDemo`, `FlexDemoNested`, `FlexGuide` ; la classe `FlexGuideState` ; les méthodes `FlexDemo*`, `FlexGuide_*`, `FlexLayout_demo`, `FlexLayout_demoNested`, `FlexLayout_guide`, `FlexEngine_bench`, `FlexEngine_runFixture`, `FlexBench_tree` ; les `FlexGuide.xlf` ; la fixture.
  3. Dans le projet de démo, remplacer `cs.FlexLayout` par `cs.flex.FlexLayout` (namespace du composant) ; le `FlexGuide` d'AJUI_Alignment utilise déjà cette forme.
  4. Déclarer le composant dans `demo/Project/Sources/dependencies.json` : `{"dependencies": {"AJUI_flex": {}}}`. Si les deux dossiers sont voisins (même niveau), c'est suffisant (`docs/Project/components.md`, § « Local components »). Si la démo est dans `demo/` du dépôt, ajouter un `environment4d.json` avec un chemin relatif, par exemple `{"dependencies": {"AJUI_flex": "../.."}}` (chemin relatif à ce fichier). Le `.gitignore` actuel ignore `environment4d.json` : prévoir une exception pour ce fichier.
  5. Mettre à jour les chemins des tests (`tests/run_flexguide_tests.py`, `tools/*.py`) : le moteur reste dans `Project/Sources/Classes`, la démo passe sous `demo/`. `run_flexguide_tests.py` doit déclarer `cs.flex` comme le fait la version d'AJUI_Alignment.
  6. Mettre à jour `README*`, `docs/*/demos.md`, `docs/*/getting-started.md`, `docs/*/testing.md` : les méthodes `FlexLayout_demo`, `FlexLayout_demoNested` et `FlexLayout_guide` ne sont plus appelables depuis un hôte quelconque.
- **Gain estimé** (somme de tailles de fichiers, **estimation, pas une mesure 4D**) : `Project/` de 93 087 o à environ 35 ko (−62 %) ; `Resources/` de 4,56 Mo à 0 (avec l'option A, la fixture suit avec la démo).
- **Risques** : Changement de l'API partagée (`FlexLayout_demo*`, `FlexLayout_guide`, documentées dans `docs/*/demos.md`) : à signaler comme changement cassant. Noms de méthodes, chemins des tests et `.gitignore` à adapter. Les préférences de langue du FlexGuide (`FlexGuide.json`) gardent leur code ; dans un hôte, `Folder(fk user preferences folder)` s'utilise sans `*` et `Localized string` lit les Resources de l'hôte, ce qui rend ces points plus ordinaires (mais toujours non testés dans 4D).
- **Testable hors 4D** : les suites mini4d et les vérificateurs après correction des chemins. **Pas testable sans 4D** : le chargement du composant par le projet de démo (`dependencies.json` / `environment4d.json`), l'ouverture des formulaires déplacés, `Localized string` dans l'hôte.

### Option C : script de build à liste blanche

- **Principe** : comme la doc embarquée ne décrit aucune exclusion à la génération, un petit script (par exemple `tools/build_lean.py`, à écrire) recopie dans un dossier de sortie **uniquement** les fichiers listés ; ce dossier est ensuite ouvert dans 4D, compilé (`docs/Desktop/building.md`, § « Build component ») ou compressé en ZIP pour une release GitHub (`docs/Project/components.md`, § « Configuring the GitHub repository »). Le dépôt garde son arborescence actuelle.
- **Public** : mainteneurs qui veulent garder un seul projet source, ou qui publient par release GitHub.
- **Étapes**
  1. Écrire le script : Liste blanche : `Project/AJUI_flex.4DProject`, `Project/Sources/catalog.4DCatalog`, `Project/Sources/settings.4DSettings`, `Project/Sources/Classes/FlexEngine.4dm`, `Project/Sources/Classes/FlexLayout.4dm`, `Project/Sources/Methods/FlexLayout_formObjects.4dm`, `LICENSE`. Pas de `folders.json` (il liste des méthodes absentes).
  2. Y ajouter une vérification : un test qui vérifie l'absence de `FlexDemo`, `FlexGuide` et `FlexLayout_guide` dans les fichiers copiés peut être écrit en Python et vérifié hors 4D.
  3. Exécuter le script, ouvrir le dossier produit dans 4D, compiler et générer le composant (section 4 ci-dessous), ou zipper le dossier pour la release.
  4. Documenter la commande dans le README (étape de publication).
- **Gain estimé** (**estimation, pas une mesure 4D**) : même effet sur le composant livré que l'option B : `Project/` d'environ 35 ko et `Resources/` vide (−62 % et −100 %).
- **Risques** : le projet livré est une copie dérivée : elle doit être régénérée à chaque modification ; elle n'est pas exécutée par les tests mini4d, qui travaillent sur le projet complet ; si la liste blanche oublie un fichier (par exemple `FlexLayout_formObjects` pour AJUI_flex), le composant ne compile pas ou échoue à l'exécution.
- **Testable hors 4D** : la liste de fichiers copiés et l'absence de références à la démo. **Pas testable sans 4D** : la compilation et le chargement du composant généré.
- Variante : si la page externe « 4D XML Keys BuildApplication » ou Build4D offrent une exclusion (voir section 2, non vérifié), elle remplacerait le script.

### Option D : garde-fous à l'exécution (complément)

- **Principe** : ne pas démarrer la démo quand le code s'exécute comme composant, avec `Structure file#Structure file(*)` (`docs/commands-legacy/structure-file.md`, exemple 2) ou en testant la présence du composant avec `COMPONENT LIST` (`docs/commands-legacy/component-list.md`).
- **Public** : ceux qui gardent la démo dans le composant et veulent seulement éviter les effets de bord (démarrage automatique, menus).
- **Étapes** : en tête des méthodes de démarrage, retourner immédiatement si `Structure file#Structure file(*)` est vrai.
- **Gain estimé** : **aucun** sur la taille (le code reste dans le `.4DZ`).
- **Risques** : faux sentiment d'optimisation. AJUI_flex n'a pas de méthode de démarrage : l'intérêt est faible.
- **Testable hors 4D** : non (commandes de structure non émulées par mini4d). **Pas testable sans 4D** : le résultat de `Structure file` dans un hôte et dans un composant.

## 4. Mesurer la taille réelle

Les chiffres ci-dessus sont des sommes de tailles de fichiers sources. Pour obtenir la taille réelle d'une variante :

1. Dans 4D, ouvrir le projet du composant (ou la copie produite par l'option C) et le compiler (`docs/Project/compiler.md`).
2. Menu de génération d'application (`docs/Desktop/building.md`), onglet « Compiled structure » : cocher **Build component**, nommer le composant, choisir le dossier de destination. La commande `BUILD APPLICATION` (`docs/commands-legacy/build-application.md`) permet de le faire par programme avec un fichier `buildApp.4DSettings`.
3. Relever, dans `<destination>/Components/AJUI_flex.4dbase/Contents/` : la taille du fichier **`AJUI_flex.4DZ`**, celle du dossier **`Resources/`** (voir aussi le fichier d'aide à la complétion éventuel dans `Resources/en.lproj`, section 2), et celle de l'`Info.plist`.
4. Refaire la mesure pour chaque variante (état actuel, option A, B, C) et comparer le total `.4DZ` + `Resources/`.
5. Inscrire les valeurs mesurées ici, en remplaçant les estimations.

Les chiffres mesurés dépendent de la version de 4D, du mode de compression du `.4dz` (`UseStandardZipFormat`, `docs/Desktop/building.md`) et de la plate-forme : les noter avec la version de 4D utilisée.

## 5. Sources et limites

- Chiffres : tailles et nombres de lignes des fichiers du dépôt à la date de rédaction (branche `feat/flexguide-language-memory`), sans compilation.
- Documentation 4D v21 embarquée : chemins cités section par section ci-dessus.
- Non consulté : la page externe **« 4D XML Keys BuildApplication »** (doc.4d.com) et le contenu de **Build4D**. Une clé d'exclusion de fichiers pourrait y exister.
- Rien de ce guide n'a été exécuté dans 4D. Aucune des options n'est implémentée dans ce dépôt.
