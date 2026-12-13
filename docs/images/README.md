# Illustrations de la documentation

Les six schémas sont créés pour ce projet. Ils représentent des exemples
pédagogiques et non des captures du jeu.

Chaque schéma est fourni en **PNG** pour la lecture dans les visionneuses
Markdown et en **SVG** pour conserver une source vectorielle éditable.
Les textes alternatifs et les explications figurent dans le document principal.

Pour régénérer les deux formats depuis la racine du dépôt :

```bash
python3 docs/images/generer_illustrations.py
```

Le script utilise Python 3 et Pillow, uniquement pour produire les illustrations.
Pillow n'est pas une dépendance du simulateur Godot. Il utilise les polices
DejaVu Sans installées dans `/usr/share/fonts/truetype/dejavu/`.

- `genes-et-caracteres` : interprétation du génome en morphologie.
- `chaines-et-ramifications` : deux organisations possibles des sections.
- `mutations` : modification de valeur, ajout, suppression et duplication.
- `croisement` : héritage de segments de deux chaînes de longueurs différentes.
- `cycle-evolution` : sélection manuelle et succession des générations.
- `prototype-une-section` : taille, forme et couleur RGB, avec une coupe au même
  indice chez les deux parents. Le format précis reste illustratif.

## Capture du prototype implémenté

`interface-prototype.png` est une capture réelle du prototype au tour 1 sous
Godot 4.8, distincte des six schémas pédagogiques. Elle n'est pas produite par
`generer_illustrations.py`. Le [guide des tests](../../tests/README.md) explique
comment obtenir de nouvelles captures.

## Journal de développement

Les captures historiques du [journal](../journal-developpement.md) sont rangées
par version dans `journal/version-1/`, puis dans un nouveau dossier pour chaque
prochaine version. Elles sont distinctes des schémas et de la capture générale
du README.

L'outil `tools/capture_devlog.gd` photographie cinq états réels du prototype et
contrôle les populations des tours 0, 1 et 4. Il nécessite Godot 4.8 et une session
graphique. Depuis la racine du dépôt, pour un **nouveau dossier de sortie** :

```bash
godot --path . --script tools/capture_devlog.gd -- --output-dir=res://docs/images/journal/nouvelle-prise
```

Le script refuse d'écraser les captures existantes. Pour reproduire une entrée
ancienne, utiliser le code de sa référence Git et un nouveau dossier de sortie ;
ne pas remplacer les captures d'une ancienne version par celles du code courant.
La génération des PNG du journal ne nécessite ni Python ni Pillow.
