# Architecture du prototype

## Statut

Cette organisation est précisée par les [spécifications techniques](specifications-techniques.md)
et l’[ADR 0003 accepté](adr/0003-realisation-technique-prototype.md).
Le prototype implémente cette séparation. Les fichiers de chaque couche sont
présentés dans les spécifications techniques et vérifiés par les lanceurs de tests.

Le périmètre fonctionnel accepté est décrit dans les
[spécifications](specifications.md) et l'[ADR 0002](adr/0002-prototype-une-section.md).

## Objectif de séparation

Le calcul génétique doit pouvoir être vérifié sans charger une scène graphique.
Les cas d'usage coordonnent la simulation ; les nœuds Godot prennent en charge
l'affichage, les interactions et le déplacement visuel.

Le socle retenu est Godot 4 avec GDScript typé et le rendu Compatibility.
« Indépendant des scènes » ne signifie pas indépendant du runtime Godot : les
classes du domaine et de l’application sont basées sur `RefCounted`.

## Responsabilités

### Domaine — `domain/`

Contenir les données du génome et les règles qui les transforment : validation,
décodage des caractères, croisement et mutations. Le domaine ne dépend ni de
`Node`, ni d'une scène, ni de l'interface, ni d'une position à l'écran.

Le RGB hexadécimal et le principe du croisement à un point sont fixés. Le format
validé `TTFRRGGBB`, sa validation et les quatre codes de forme uniques sont
détaillés dans les spécifications techniques. Ils sont implémentés dans le codec et les opérateurs génétiques.

### Application — `application/`

Orchestrer les cas d'usage : initialiser une population, enregistrer une sélection,
demander une reproduction, appliquer les paramètres et passer à une génération
suivante. Cette couche appelle le domaine sans dessiner les individus.

Elle doit garder distincts les données génétiques, les paramètres de simulation
et les choix de l’utilisateur. Les règles de naissance et de durée de vie sont
définies : préparer les descendants, vieillir les individus présents au début du
tour et retirer ceux arrivés à leur durée de vie. Publier le résultat complet en
une fois, en conservant la sélection des survivants.

### Infrastructure — `infrastructure/`

Fournir les adaptations techniques réellement nécessaires, notamment la création
et la gestion de l'aléatoire contrôlé. La sauvegarde et la reprise de simulation
sont prévues comme évolution future, exclue du prototype. Une persistance pourra
alors s'ajouter ici, une fois son format défini ; aucune dépendance ni bibliothèque
de stockage n'est imposée à ce stade.

Les opérateurs génétiques reçoivent une source d'aléatoire contrôlable plutôt que
d'utiliser implicitement un état global. Le contrat `domain/random_source.gd` est adapté par
`infrastructure/random_source.gd`, et remplacé par des tirages contrôlés dans les tests.

### Présentation — `presentation/`

Contenir les scènes et scripts de rendu, la sélection visuelle, les commandes de
simulation et les informations sur les génomes. Le contrôle de population
gère le dessin regroupé par MultiMesh et shader ainsi que les positions, sans nécessiter un nœud par individu.

Le déplacement est une règle de présentation commune ; il n'entre ni dans le
génome ni dans le croisement. Les événements de l'interface déclenchent des cas
d'usage au lieu de contenir les algorithmes génétiques.

### Vérifications — `tests/`

Vérifier le domaine et les cas d'usage sans rendu graphique lorsque possible.
Les lanceurs GDScript `tests/run_tests.gd` et `tests/ui_flow_tests.gd` sont
implémentés sans framework supplémentaire. Voir le [guide des tests](../tests/README.md).

## Sens des dépendances

La présentation appelle l'application, et l'application utilise le domaine.
L'infrastructure fournit les adaptations nécessaires à leur assemblage.
Le domaine ne remonte pas vers l'interface ou le stockage.

Pour ce petit prototype, des classes et des paramètres explicites suffisent tant
qu'aucun besoin ne justifie d'interfaces ou de mécanismes plus complexes.

## Parcours d'une reproduction

1. L'interface transmet la sélection des parents et les paramètres à l'application.
2. L'application obtient leurs génomes et appelle le croisement avec l'aléatoire contrôlé.
3. Le domaine construit des données indépendantes pour le descendant et applique
   les mutations selon les règles validées.
4. Le résultat est validé ; la politique d'échec choisie est appliquée si nécessaire.
5. L'application met à jour la population ; la présentation affiche les caractères
   du descendant et initialise son déplacement indépendamment du génome.

## Propriétés à préserver

- Aucune mutation ni opération de croisement ne modifie un parent par référence partagée.
- Le décodage d'un même génome produit les mêmes caractères avec les mêmes règles.
- La simulation peut contrôler les tirages utilisés par les opérations génétiques.
- L'aléatoire du déplacement visuel doit rester distinct de celui de la reproduction,
  pour que la fréquence de rendu ne modifie pas les descendants produits.
- Les entrées invalides sont traitées explicitement, avec des tentatives bornées
  si une stratégie de nouvelle tentative est choisie.

## Évolutions

Le passage aux chaînes puis aux arbres modifiera le modèle génétique, son
interprétation et ses opérateurs. Il ne faut pas présumer que couper une chaîne
de caractères restera valide pour une structure ramifiée. Ces évolutions sont
suivies dans la [liste des tâches](roadmap.md) et donneront lieu à des ADR.

Les [conventions du dépôt](../AGENTS.md) encadrent la mise en œuvre ; les
évolutions structurantes seront documentées par de nouveaux ADR.
