# Journal de développement

Ce journal présente l'évolution visible du simulateur : pour chaque version,
les principales fonctionnalités, les écrans et les limites de cette étape.
Les captures sont conservées dans un dossier propre à chaque version pour
permettre les comparaisons au fil du développement.

Il contient pour le moment une seule version. Les prochaines entrées seront
ajoutées au-dessus de celle-ci, en conservant les captures précédentes.

## Version 1 — Premier prototype

**Date :** 13 décembre 2026.  
**Référence Git :** [`7d58e26` — « 1ere version »](https://github.com/thomas-schaller/simulateur-genetique/commit/7d58e2688e92ea074de79e5225f400059f0bdb8b).  
**Objectif :** valider la sélection, l'hérédité, les mutations et la durée de vie
avec des individus composés d'une seule section.

### Fonctionnalités principales

- Quatre formes : cercle, carré, triangle et losange. Chaque individu possède
  une taille, une forme et une couleur RGB déterminées par son génome.
- Création d'une population aléatoire, avec choix de l'effectif au démarrage.
- Déplacement en ligne droite, à vitesse commune fixe et avec direction initiale
  aléatoire. Les individus traversent les bords et réapparaissent du côté opposé ;
  ils se traversent sans interaction.
- Sélection d'un groupe de parents par clic, signalée par un contour. Chaque
  descendant est issu de deux parents distincts tirés au hasard, à chances égales.
- Croisement à un point et mutation éventuelle d'un seul caractère, avec une
  nouvelle valeur toujours différente de celle héritée.
- Tours manuels, nombre fixe de naissances par tour et durée de vie commune.
  Les parents sélectionnés restent dans le groupe tant qu'ils sont vivants.
- Pause du déplacement, fiche au survol, couleur de fond modifiable et indicateurs
  permanents de population. Les tours restent utilisables pendant la pause.
- Nouvelle simulation avec confirmation d'abandon et reprise des paramètres précédents.

### Écran de démarrage — Choisir les paramètres

Le formulaire propose **100 individus**, **25 descendants par tour**,
**4 tours de vie** et **10 % de mutation**. Ces valeurs sont modifiables avant
le démarrage. La graine facultative permet de contrôler le départ génétique ;
la valeur `123` est renseignée ici pour cette démonstration.

![Version 1 : formulaire de démarrage avec les paramètres et la graine 123](images/journal/version-1/01-parametres.png)

### Écran de simulation — Observer et sélectionner

Au tour 0, les **100 individus initiaux** sont présents. Quatre parents ont été
sélectionnés ; leur contour permet de les repérer. Le déplacement a été mis
en pause pour faciliter l'observation. Le bouton « Tour suivant » est disponible
car le groupe contient au moins deux parents.

![Version 1 : population initiale de 100 individus en pause, avec quatre parents sélectionnés](images/journal/version-1/02-population-selection.png)

### Premier tour — Reproduire et examiner un individu

Le passage au tour 1 ajoute **25 nouveau-nés**, portant la population à
**125 individus**, sans décès à ce stade. Les individus initiaux ont maintenant
un tour d'âge ; les nouveau-nés commencent à zéro. La fiche de l'individu #99
affiche sa taille, sa forme, sa couleur, son âge et son génome.

Le déplacement reste en pause pendant ce passage de tour. Le taux de mutation
agit lors de la création des descendants ; cette version ne présente pas encore
de bilan identifiant les mutations une par une.

![Version 1 : tour 1 avec 125 individus, 25 naissances et fiche détaillée d'un parent âgé d'un tour](images/journal/version-1/03-reproduction-fiche.png)

### Quatrième tour — Voir les effets de la durée de vie

Avec une durée de vie de quatre tours, les **100 individus initiaux disparaissent
à la fin du tour 4**, après leur dernière possibilité de reproduction. Ce tour
compte 25 naissances et 100 décès ; les quatre cohortes de descendants totalisent
alors **100 individus vivants**.

Les parents sélectionnés ayant disparu, la sélection est vide. « Tour suivant »
est bloqué jusqu'à la constitution d'un nouveau groupe de parents vivants.

![Version 1 : tour 4, avec 100 individus vivants, 25 naissances, 100 décès et aucune sélection de parents](images/journal/version-1/04-vieillissement.png)

### Nouvelle simulation — Confirmer avant de recommencer

Une confirmation précède l'abandon de la simulation. « Annuler » permet de
la conserver ; « Nouvelle simulation » revient aux paramètres, préremplis avec
les valeurs précédentes. Le prochain démarrage crée une nouvelle population
à l'âge zéro, avec déplacement actif et sélection vide.

![Version 1 : dialogue de confirmation avant l'abandon et le démarrage d'une nouvelle simulation](images/journal/version-1/05-nouvelle-simulation.png)

### Limites de cette version

- Une seule section par individu ; les chaînes et ramifications sont prévues
  pour les étapes suivantes.
- Vitesse fixe et taux global de mutation non modifiable en cours de simulation.
- Pas de sauvegarde/reprise, de pondération des parents ou de bilan détaillé des mutations.
- Le rendu ralentit fortement aux effectifs extrêmes sur l'Intel HD 4000 utilisée
  pour les vérifications. Voir les [résultats des tests](../tests/README.md).

Les évolutions prévues sont suivies dans la [liste des tâches](roadmap.md).

### Références des captures

Captures réalisées dans le prototype sous Godot 4.8, en 1 280 × 720, avec les
paramètres décrits ci-dessus. La graine génétique est `123` et la graine de
présentation `321`. Les captures montrent les tours 0, 1 et 4 de la même simulation.
Le script de capture contrôle les effectifs attendus avant d'enregistrer les écrans.

Les fichiers sont archivés dans `docs/images/journal/version-1/`.

## Ajouter une prochaine version

Pour chaque version documentée :

1. Ajouter une entrée datée en tête du journal, avec sa référence Git ou son tag.
2. Décrire ce qui a changé depuis la précédente : fonctionnalités, écrans et limites.
3. Prendre les captures dans le code correspondant à cette version et les ranger
   dans un nouveau dossier, sans écraser celles des versions précédentes.
4. Légender chaque capture pour expliquer le comportement visible.

L'[outil de capture](../tools/capture_devlog.gd) et les
[instructions des images](images/README.md) fournissent un point de départ pour
les prochaines prises de vue. Son scénario sera à adapter aux nouvelles fonctionnalités.
