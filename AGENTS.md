# Conventions du projet

Ces consignes s'appliquent à l'ensemble du dépôt.

## Références

- Lire le [README](README.md) et les documents pertinents avant une modification.
- Le périmètre est fixé par l'[ADR 0002](docs/adr/0002-prototype-une-section.md) et les
  choix techniques acceptés par l'[ADR 0003](docs/adr/0003-realisation-technique-prototype.md).
- Consulter les [spécifications](docs/specifications.md), l'[architecture du prototype](docs/architecture.md)
  et la [liste des tâches](docs/roadmap.md).
- Distinguer les décisions acceptées, les propositions et les éléments implémentés.
- Documenter les nouvelles décisions structurantes dans `docs/adr/` et relier les
  décisions qui en précisent ou en remplacent d'autres.

## Technologies et périmètre

- Utiliser Godot 4, GDScript typé et le rendu Compatibility pour une application 2D.
- Le prototype possède une section par individu : taille, forme et couleur `RRGGBB`.
- Le croisement combine un préfixe et un suffixe à un même indice choisi aléatoirement.
- La vitesse, la position et le déplacement restent hors du génome.
- Les sections multiples et l'arborescence appartiennent aux étapes suivantes.
- Ne pas présenter `TTFRRGGBB` ou une unité de coupe comme définitifs sans décision.

## Organisation du code

- Séparer le domaine génétique, les cas d'usage, l'infrastructure et la présentation.
- Garder le domaine indépendant des scènes, des nœuds, du dessin et des entrées utilisateur.
- Privilégier la composition et des classes simples ; éviter les abstractions sans usage.
- Utiliser `snake_case` pour les fichiers, variables et fonctions, `PascalCase` pour
  les classes et `UPPER_SNAKE_CASE` pour les constantes.
- Copier les données génétiques héritées, y compris les collections imbriquées,
  pour que modifier un descendant ne modifie jamais ses parents.
- Rendre l'aléatoire contrôlable par une graine ; éviter un état aléatoire global
  implicite dans les opérateurs génétiques.

## Vérification et documentation

- Tester le décodage, les croisements, les mutations, les bornes et l'indépendance
  des descendants lors de l'implémentation du moteur.
- Exécuter les vérifications disponibles adaptées à la modification ; signaler
  celles qui ne peuvent pas être exécutées. Ne pas annoncer de tests inexistants.
- Vérifier visuellement les changements de rendu dans Godot lorsque possible.
- Justifier toute dépendance supplémentaire et distinguer les outils documentaires
  des dépendances du simulateur.
- Mettre à jour la documentation et les tâches concernées avec le comportement livré.
- Ne pas modifier les fichiers générés de `.godot/` comme sources du projet.
