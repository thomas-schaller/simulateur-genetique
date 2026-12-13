# ADR 0001 — Morphologie génétique et déplacement des créatures

- Date : 2026-12-12
- Statut : Accepté pour le périmètre fonctionnel ; représentation du génome à préciser

## Évolution du périmètre

L'[ADR 0002](0002-prototype-une-section.md) précise la progression : le prototype
de validation est limité à une section par individu. Les sections multiples et
les ramifications décrites ici restent la cible des étapes suivantes. L'exigence
de prise en charge des ramifications ne s'applique donc pas au premier prototype.

## Contexte

Le simulateur représente des créatures en 2D dont la morphologie dépend d'un
génome. L'idée initiale est un corps composé de sections successives, semblable
à une chenille. Le modèle doit également permettre à une section de porter
plusieurs ramifications.

Les créatures se déplacent à l'écran comme les objets d'un économiseur d'écran.
Ce déplacement ne correspond pas à une locomotion : les sections ne s'articulent
pas et ne bougent pas les unes par rapport aux autres.

## Décision

### Morphologie

- Une créature est composée de sections attachées entre elles.
- Le génome décrit la morphologie : formes, dimensions, couleurs et ramifications.
- Le modèle permet aussi bien une chaîne de sections qu'un corps ramifié.
- Une section peut se terminer, prolonger une chaîne ou porter plusieurs branches.

### Déplacement

- Chaque créature se déplace comme un ensemble, sans animation interne du corps.
- Toutes les créatures suivent les mêmes règles de déplacement.
- La vitesse et le comportement de déplacement ne sont pas génétiques dans cette
  première version.
- Le déplacement sert à la présentation visuelle des créatures ; il ne constitue
  pas, à ce stade, un caractère soumis à l'évolution génétique.

Le calcul du déplacement doit donc rester séparé du modèle génétique et de
l'interprétation de la morphologie.

## Conséquences

- Le rendu doit prendre en charge les ramifications, même si les premières
  créatures peuvent avoir une silhouette de chenille.
- Déplacer une créature ne modifie ni son génome ni la disposition relative de
  ses sections.
- Les opérations génétiques ne doivent pas introduire de vitesse ou de règle de
  déplacement héréditaire dans cette version.
- Aucun mécanisme de marche, d'articulation ou de propulsion n'est nécessaire
  pour réaliser le déplacement visuel attendu.
- Une éventuelle évolution vers des déplacements génétiques devra faire l'objet
  d'une nouvelle décision.

## Points restant à définir

- L'encodage du génome et des ramifications. Une structure arborescente dans
  laquelle le nombre d'enfants détermine le nombre de branches est une piste,
  pas encore un format arrêté.
- Les limites du nombre de sections, de branches et de la profondeur du corps.
- Les formes primitives, les points d'attachement et les angles des branches.
- Les règles de croisement et de mutation des morphologies ramifiées.
- La valeur de la vitesse commune et les détails du passage de bord. La trajectoire
  rectiligne avec direction initiale aléatoire et la réapparition sur le bord
  opposé sont désormais retenues dans l'[ADR 0002](0002-prototype-une-section.md).

## Options écartées pour cette version

- Restreindre définitivement les créatures à une chaîne sans ramifications.
- Faire dépendre la vitesse ou le déplacement du génome.
- Animer les sections pour produire une locomotion articulée.
