# Contribuer

Le projet et sa documentation sont en français. Le premier prototype utilise une
section par individu ; consulter les [spécifications](docs/specifications.md) et
la [liste des tâches](docs/roadmap.md) avant de proposer une nouvelle fonctionnalité.

## Environnement

- Godot **4.8 standard**, GDScript et rendu Compatibility ; pas de version .NET requise.
- Git pour versionner les sources. Aucun plugin Godot ni framework de tests requis.
- Python 3, Pillow et DejaVu Sans uniquement si vous modifiez les illustrations.

Cloner le dépôt, importer `project.godot` dans Godot puis utiliser F5.
Pour les commandes ci-dessous, `godot` désigne le binaire Godot 4.8 installé
sur votre machine. Il peut être nommé `godot4` ou être remplacé par son chemin.

## Vérifications avant une contribution

Depuis la racine du dépôt :

```bash
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/run_tests.gd
godot --headless --path . --script tests/ui_flow_tests.gd
```

Vérifier aussi les modifications visuelles dans Godot. Le
[guide des tests](tests/README.md) décrit le contrôle graphique et ses mesures.
Expliquer dans la pull request ce qui change et les vérifications effectuées.

## Fichiers à versionner

- Sources `.gd`, `.gdshader`, scènes, ressources et `project.godot`.
- Fichiers `.uid` et fichiers d'import adjacents aux images, comme `icon.svg.import`.
- Images sources, documentation et conventions communes dans `AGENTS.md`.
- Éventuels `export_presets.cfg` avec Godot 4.8, après vérification de leur contenu.

Le cache `.godot/`, les exports dans `exports/`, les journaux et réglages locaux
ne sont pas versionnés. Ne pas ajouter de règle globale `*.uid` ou `*.import` au
`.gitignore` : ces petits fichiers conservent les références et réglages d'import.
Le dossier historique `.import/` est un cache ; il est distinct des fichiers
`nom_image.png.import` placés à côté des sources.

Le `.gitattributes` existant impose des fins de ligne LF. Aucun fichier actuel
ne nécessite Git LFS ; les images de documentation restent dans Git classique.

## Conventions et licence

Suivre [AGENTS.md](AGENTS.md) : GDScript typé, séparation du domaine et de
l'affichage, aléatoire contrôlé et copies indépendantes des génomes descendants.
Documenter les nouvelles décisions structurantes dans un ADR.

Pour une nouvelle version visible, compléter le
[journal de développement](docs/journal-developpement.md) avec les changements,
la référence Git et des captures rangées dans un nouveau dossier par version.
Conserver les anciennes entrées et leurs images pour montrer l'évolution.

Les contributions au projet sont destinées à être distribuées sous la
[licence MIT](LICENSE). Pour un apport tiers, vérifier sa licence et ajouter
son attribution dans [CREDITS.md](CREDITS.md) ; ne pas lui attribuer automatiquement
la licence du projet.
