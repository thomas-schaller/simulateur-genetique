# Vision du simulateur génétique

## Intention

Créer une expérience visuelle permettant de comprendre et d'explorer l'hérédité,
le croisement et les mutations. L'utilisateur observe une population de formes,
choisit celles qu'il souhaite favoriser et découvre leurs descendants.

L'intérêt est de relier une information génétique lisible à des différences
visibles. Le projet utilise un modèle informatique simplifié, sans prétendre
reproduire tous les mécanismes de la génétique biologique.

## Expérience recherchée

Les individus flottent à l'écran comme les objets d'un économiseur d'écran.
Le déplacement anime la présentation ; il ne participe pas à l'hérédité ni à une
compétition de survie. L'utilisateur peut examiner les caractères, sélectionner
des parents et suivre les changements d'une génération à la suivante.

La sélection est manuelle. Aucune forme n'est intrinsèquement « meilleure » :
les préférences de l'utilisateur orientent l'évolution de la population.

## Premier objectif : une seule section

Le prototype doit valider la boucle d'observation et de reproduction avec des
individus possédant trois caractères : taille, forme et couleur RGB hexadécimale.
Un croisement à un point combine des portions des génomes parentaux. Des mutations
de valeurs apportent des variations supplémentaires.

La réussite du prototype se juge sur la possibilité de produire des descendants
et d'expliquer leurs caractères par les portions héritées et les mutations.
L'[ADR 0002](adr/0002-prototype-une-section.md) fixe ce périmètre.

## Progression envisagée

1. Valider les caractères et la reproduction avec une seule section.
2. Construire des corps à plusieurs sections en chaîne, proches de chenilles.
3. Permettre des ramifications avec un codage arborescent à définir.

Les mutations structurelles accompagneront les étapes 2 et 3. La
[liste des tâches](roadmap.md) décrit les travaux correspondants.

## Hors du périmètre actuel

La locomotion articulée, les comportements hérités, un écosystème et la sélection
naturelle automatique ne sont pas nécessaires à cette validation. Ce sont des
pistes possibles pour plus tard, sans engagement d'implémentation.

## Documents de référence

- [Spécifications fonctionnelles](specifications.md) : comportement attendu et points ouverts.
- [Principes illustrés](principes-genetiques.md) : explications des mécanismes génétiques.
- [Architecture proposée](architecture.md) : séparation des responsabilités.
