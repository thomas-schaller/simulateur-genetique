# Vérifications du prototype

Les scripts sont exécutables avec Godot 4.8, sans framework ni dépendance externe.
Ils renvoient un code de sortie non nul en cas d'échec. Les commandes sont à lancer
à la racine du dépôt ; adapter le chemin du binaire à l'installation.

## Moteur et rendu logique

```bash
godot --headless --path . --script tests/run_tests.gd
```

Ce lanceur vérifie le codec, les huit coupes, les tirages de parents, l'exclusion
uniforme de la valeur initiale en mutation, les caractères inchangés, les paramètres,
les cohortes d'âge, la dernière reproduction avant disparition, les nouveau-nés,
la sélection, la reproductibilité, l'annulation d'un tour invalide et les 20 000 vivants.
Les nombreuses vérifications incluent l'énumération des valeurs de taille et de forme.

Il vérifie également la détection des clics, les portions aux bords opposés, la
pause et l'indépendance du fond. Le mode headless ne valide pas les pixels du shader.

## Parcours de l'interface

```bash
godot --headless --path . --script tests/ui_flow_tests.gd
```

Le lanceur instancie la scène réelle et vérifie le formulaire, le refus d'une
valeur invalide, les valeurs par défaut, la sélection, la pause, les tours, les
indicateurs, la fiche, le fond et l'abandon avec conservation ou réinitialisation.
Il déclenche les commandes et signaux de l'interface ; il ne remplace pas un
contrôle visuel du comportement des fenêtres et du dessin.

## Contrôle graphique et charge

Une session graphique est nécessaire. Le script ouvre temporairement une fenêtre,
produit des captures dans `/tmp`, puis la ferme :

```bash
godot --path . --script tests/ui_flow_tests.gd -- --capture --benchmark
```

En mode graphique, il vérifie aussi des pixels : le triangle pointe vers le haut,
le dernier individu dessiné masque le précédent et la zone cliquable correspond
au dessin, y compris après mise à l'échelle de la fenêtre. La charge graphique
est mesurée avec exactement 20 000 individus, contrôlés avant la mesure.

Captures : `/tmp/genetic-form.png`, `/tmp/genetic-simulation.png`,
`/tmp/genetic-minimum.png` et `/tmp/genetic-shape-check.png`.
La capture conservée dans la documentation est un exemple de l'interface au tour 1.

## Résultats du 13 décembre 2026

Environnement : Godot `4.8.stable.official.6b1d9928d`, Linux, Compatibility,
OpenGL 4.2, Mesa 26.2.4, Intel HD Graphics 4000. Les contrôles sont passés :

- Moteur et rendu logique : 70 437 vérifications, zéro échec.
- Parcours de l'interface headless : 21 vérifications, zéro échec.
- Parcours avec captures, charge et contrôle des pixels : 49 vérifications, zéro échec.
- Dernière mesure du moteur : 22 tours avec 1 000 naissances et durée de vie 20,
  jusqu'à 20 000 vivants, en 4 151,6 ms au total ; tour le plus lent à 319,9 ms.
- Dernière mesure graphique sur 30 images : 26,8 ms/image pour 100 individus,
  112,9 ms/image pour 20 000 individus. D'autres passages ont mesuré 16,4 ms/image
  à 100 individus et 108,8 à 129,3 ms/image à 20 000.

Ces échantillons courts dépendent de la charge de la machine, du pilote et de la
synchronisation de l'affichage. Ils ne constituent pas une garantie de performance
sur d'autres ordinateurs. Le moteur reste fonctionnel à la charge maximale ;
le rendu y descend autour de 8 à 9 images/seconde sur cette ancienne carte.
L'objectif de 60 images/seconde n'est donc pas garanti, même si un passage au
réglage par défaut a atteint environ 16,4 ms/image.

Le formulaire, la simulation au tour 1, la fenêtre minimale et le contrôle ciblé
du dessin ont également été inspectés visuellement à partir des captures.
