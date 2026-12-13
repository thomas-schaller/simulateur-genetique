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
