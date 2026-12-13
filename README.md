# Simulateur génétique

Un prototype Godot 4.8 dans lequel des formes 2D héritent de leur taille,
forme et couleur. Sélectionnez un groupe de parents, faites avancer les tours
et observez les descendants, les mutations et la disparition des individus âgés.

![Interface du prototype au premier tour](docs/images/interface-prototype.png)

## Essayer le prototype

Importer `project.godot` dans Godot 4.8, puis appuyer sur **F5**.
La scène principale est `presentation/main.tscn`.

1. Choisir les paramètres puis cliquer sur **Démarrer la simulation**.
2. Cliquer sur au moins deux individus pour constituer le groupe de parents.
   Un second clic retire un parent ; un contour indique les individus sélectionnés.
3. Utiliser **Pause** pour faciliter l'examen et la sélection. Survoler un
   individu pour lire son génome, ses caractères et son âge.
4. Cliquer sur **Tour suivant** : les descendants naissent, les individus présents
   vieillissent et ceux arrivés à leur durée de vie disparaissent. Cela fonctionne
   aussi en pause, sans relancer les déplacements.
5. Compléter la sélection si des parents disparaissent. **Nouvelle simulation**
   revient aux paramètres après confirmation, en reprenant les valeurs précédentes.

Au démarrage : 100 individus, 25 descendants par tour, 4 tours de vie et 10 % de
mutation par défaut. Le fond est modifiable à tout moment. La vitesse est fixe
et les rencontres ne provoquent aucune interaction. Le temps d'animation ne fait
pas vieillir les individus.

Une graine facultative permet de contrôler le départ génétique. Le même résultat
nécessite aussi les mêmes paramètres, choix de parents et version du moteur.
Il n'y a pas de sauvegarde ou de reprise sur disque dans ce prototype.

## Vérifier le projet

Installer [Godot 4.8 standard](https://godotengine.org/download/). Dans les commandes
ci-dessous, `godot` désigne votre binaire Godot 4.8 ; adapter le nom (`godot4`) ou
utiliser son chemin complet si nécessaire. Depuis la racine du dépôt :

```bash
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/run_tests.gd
godot --headless --path . --script tests/ui_flow_tests.gd
```

Les tests ne nécessitent aucun plugin. Le [guide des tests](tests/README.md)
décrit le contrôle graphique et les résultats. À 20 000 individus vivants,
l'animation ralentit fortement sur l'Intel HD 4000 utilisée pour la vérification ;
les paramètres par défaut sont plus fluides. Les limites des champs ne sont pas
une garantie de 60 images par seconde sur tout matériel.

## Licence et contributions

Une licence [MIT](LICENSE) est préparée pour le projet : réutilisation, modification
et redistribution autorisées, y compris commerciales, avec conservation de la
notice de copyright et de licence. Elle n’impose pas de publier les modifications.
Les éléments tiers conservent leurs propres licences : voir [CREDITS.md](CREDITS.md).
Pour proposer une correction ou une évolution, lire [CONTRIBUTING.md](CONTRIBUTING.md).

## Documentation

- [Journal de développement : versions, écrans et fonctionnalités](docs/journal-developpement.md)
- [Vision du projet](docs/vision.md)
- [Spécifications fonctionnelles](docs/specifications.md)
- [Spécifications techniques acceptées](docs/specifications-techniques.md)
- [Architecture du prototype](docs/architecture.md)
- [Principes illustrés : gènes, mutations et croisement](docs/principes-genetiques.md)
- [Liste des tâches et évolutions](docs/roadmap.md)
- [ADR 0001 : morphologie et déplacement](docs/adr/0001-morphologie-genetique-et-deplacement.md)
- [ADR 0002 : périmètre fonctionnel](docs/adr/0002-prototype-une-section.md)
- [ADR 0003 accepté : réalisation technique](docs/adr/0003-realisation-technique-prototype.md)
- [Illustrations et capture](docs/images/README.md)
- [Conventions de développement](AGENTS.md)

## État

Le prototype à une section est implémenté et les vérifications passent sous
Godot `4.8.stable.official.6b1d9928d`, avec rendu Compatibility. Le moteur génétique
est séparé de l'application et de la présentation. Le rendu utilise un MultiMesh
et un shader pour dessiner les quatre formes et leurs contours sans nœud physique
par individu.

Les sections multiples, l'arborescence et les autres évolutions de la liste des
tâches ne sont pas encore implémentées. Les schémas pédagogiques plus complexes
restent des illustrations de ces étapes futures.
