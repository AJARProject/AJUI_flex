# Prise en main

[← README](../../README.fr.md) · [English](../en/getting-started.md)

## Prérequis

4D v21, mode projet. Voir [Compatibilité](compatibility.md).

## Installer comme composant

**Option 1 : dependencies.json (recommandé)**

1. Cloner ou copier le dépôt dans un dossier nommé `AJUI_flex`, à côté du dossier du projet hôte :
   ```
   MonAppli/
     Project/
   AJUI_flex/
     Project/
     Resources/
   ```
2. Le déclarer dans `Project/Sources/dependencies.json` de l'hôte :
   ```json
   { "dependencies": { "AJUI_flex": {} } }
   ```
3. Redémarrer le projet hôte.

**Option 2 : dossier Components**

Copier le dossier du dépôt dans le dossier `Components` de l'hôte, le renommer
`AJUI_flex.4dbase`, puis redémarrer l'hôte.

Le composant publie ses classes dans l'espace de noms `flex` : `cs.flex.FlexLayout` et
`cs.flex.FlexEngine`. Les méthodes partagées (`FlexLayout_demo`, `FlexLayout_demoNested`,
`FlexEngine_runFixture`, `FlexEngine_bench`) sont appelables depuis l'hôte.

## Vérifier l'installation

Exécuter `FlexEngine_runFixture` depuis l'hôte. La méthode rejoue la fixture de référence et
affiche `2342/2342` si le moteur donne les mêmes résultats que Chrome. Le rapport JSON est copié
dans le presse-papiers.

## Première mise en page

1. Dans un formulaire, dessiner un objet conteneur (un rectangle nommé `box`, par exemple). Si la
   fenêtre est redimensionnable, régler son redimensionnement horizontal et vertical sur
   *Agrandir*.
2. Ajouter les objets à disposer, avec un préfixe commun : `item_1`, `item_2`…
3. Cocher les événements `On Load` et `On Resize`, puis écrire la méthode formulaire :

```4d
Case of 
	: (FORM Event.code=On Load)
		Form.flex:=cs.flex.FlexLayout.new("box"; "item_"; {wrap: "wrap"; gap: 8; padding: 10})
		Form.flex.apply()
	: (FORM Event.code=On Resize)
		Form.flex.apply()
End case 
```

Avec `""` comme conteneur, c'est toute la fenêtre (ou l'objet sous-formulaire) qui sert de
conteneur.

Pour changer la mise en page en cours d'exécution, modifier le style ou un élément, puis rappeler
`apply()` :

```4d
Form.flex.style.justifyContent:="center"
Form.flex.item("item_2").grow:=1
Form.flex.apply()
```

Ensuite : [Référence de l'API](api-reference.md), [Exemples](examples.md).
