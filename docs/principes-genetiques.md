# Principes du simulateur génétique

Ce document reprend le concept discuté dans la conversation « Développer un
simulateur génétique » et les précisions apportées ensuite dans ce projet.
Il décrit l'objectif fonctionnel et donne des exemples pour préparer
l'implémentation. Le prototype à une section et le principe du croisement à un
point sont actés dans l'[ADR 0002](adr/0002-prototype-une-section.md).
Les exemples d'encodage restent illustratifs. Les chaînes et ramifications
correspondent aux étapes suivantes de la [liste des tâches](roadmap.md).

## Périmètre du prototype de validation

Chaque individu possède **une seule section**, décrite par sa **taille**, sa
**forme** et sa **couleur RGB hexadécimale**. Une couleur s'écrit `RRGGBB`,
avec deux chiffres hexadécimaux par composante : par exemple `18837E` représente
un rouge de `0x18`, un vert de `0x83` et un bleu de `0x7E`. Le `#` de la notation
usuelle `#18837E` est seulement un préfixe d'affichage.

Les génomes du prototype ont la même longueur. Un croisement choisit un indice
de coupe aléatoire commun aux deux parents et assemble le début de l'un avec
la fin de l'autre. Les mutations concernent uniquement les valeurs de taille,
forme et couleur ; l'ajout ou la suppression de sections viendra plus tard.

![Prototype : une section et croisement de deux génomes au même indice](images/prototype-une-section.png)

Dans cet exemple, le format **proposé** est `TTFRRGGBB` : deux chiffres pour la
taille, un pour la forme et six pour la couleur. La coupe après le cinquième
chiffre produit `3C1187040` à partir de `3C118837E` et `502E07040` : l'enfant
reçoit la taille `3C`, le code de forme `1` et la couleur `187040`.
Les valeurs de taille et les codes de forme sont des exemples sans correspondance
graphique définitive. L'unité de coupe (chiffre, bit ou frontière de champ)
reste à préciser ; le schéma illustre une coupe entre chiffres hexadécimaux.

## 1. Observer et orienter une évolution

Une population rassemble plusieurs créatures. Chacune possède un génome qui
décrit sa morphologie. L'utilisateur observe leurs différences et choisit les
individus qu'il souhaite reproduire. Le croisement combine du matériel génétique
des parents ; des mutations peuvent ensuite introduire des variations.

En répétant ce cycle, on obtient des générations successives dont les formes
reflètent à la fois les choix de l'utilisateur et les variations aléatoires.
La sélection est ici manuelle : aucun objectif automatique de survie, de vitesse
ou de performance n'est défini pour cette première version.

![Cycle : population, sélection manuelle, croisement, mutations et génération suivante](images/cycle-evolution.png)

L'utilisateur choisit l'effectif initial au démarrage. L'espérance de vie est
également définie au début de la simulation, en tours. La reproduction ne remplace
donc pas systématiquement toute la population. Un clic sur « Tour suivant »
déclenche la reproduction et le vieillissement ; le temps d'animation ne fait pas
vieillir les individus. L'ordre des opérations, les règles exactes de disparition,
le nombre de descendants et l'évolution de l'effectif
restent à préciser. Le cycle illustré décrit l'hérédité ; un tour de simulation
ne doit pas être confondu avec une génération généalogique.

## 2. Des gènes aux caractères visibles

Le vocabulaire suivant sert de modèle de travail :

- **Un caractère** est une propriété observable, par exemple la couleur d'une
  section, sa longueur ou la présence d'une branche.
- **Un gène** est une information héréditaire utilisée pour déterminer un caractère
  ou contribuer à sa construction. Sa valeur peut varier d'un individu à l'autre.
- **Un segment génétique** regroupe les informations décrivant une section du
  corps : forme, dimensions, couleur et informations d'attachement.
- **Le génome** rassemble ces segments et les relations permettant d'assembler
  les sections. Le prototype se limite à un segment de longueur fixe ; sa taille
  pourra varier avec la prise en charge de plusieurs sections.
- **Le génotype** est cette description génétique ; **le phénotype** est la
  morphologie obtenue après interprétation et dessin.

Dans ce simulateur, « transcrire les caractères » désigne donc l'interprétation
du génome pour construire une forme. Il s'agit d'une abstraction informatique
inspirée de la génétique, pas d'une simulation de la transcription moléculaire,
des protéines ou du développement biologique.

![Un segment décrit une ellipse turquoise ; trois segments assemblés produisent une créature](images/genes-et-caracteres.png)

Par exemple, une section peut être décrite par une forme « ellipse », une
longueur de 60 unités, une largeur de 32 unités et une couleur turquoise.
Changer le gène de longueur allonge la section ; changer celui de couleur
modifie sa teinte. Ces valeurs et unités sont uniquement illustratives.

La relation n'est pas nécessairement « un gène = un caractère indépendant » :
la silhouette entière dépend aussi du nombre de sections et de leur assemblage.
La gestion de plusieurs copies d'un gène, de dominance ou de caractères récessifs
n'est pas définie à ce stade.

## 3. Des chaînes et des ramifications

Cette partie décrit les étapes 2 et 3, après validation du prototype à une section.

Une succession de sections forme une chenille. Une section pouvant porter
plusieurs prolongements permet de construire une créature ramifiée.

Une représentation possible est un arbre : une section racine porte des sections
enfants, qui peuvent à leur tour en porter d'autres. Dans cette représentation,
zéro enfant termine une branche, un enfant prolonge le corps, et plusieurs enfants
créent une ramification. Le nombre d'enfants donne alors le nombre de branches,
sans stocker un compteur séparé susceptible de devenir incohérent.

![Une même notion de section permet une chaîne ou une structure ramifiée](images/chaines-et-ramifications.png)

Cette représentation arborescente reste une **proposition**, conformément à
l'[ADR 0001](adr/0001-morphologie-genetique-et-deplacement.md).
Le format concret, l'ordre des branches, leurs angles et les limites de taille
doivent encore être décidés. Une chaîne serait simplement un cas particulier
sans section possédant plusieurs enfants.

## 4. Les mutations : introduire des variations

Une mutation est une modification aléatoire du génome d'un descendant. Dans le
prototype, elle garantit un changement de valeur du caractère choisi par rapport
au résultat du croisement, sans modifier les deux autres caractères. Elle n'est
pas dirigée vers une forme « meilleure ». Une différence de taille ou de couleur
peut rester discrète à l'écran. La sélection de l'utilisateur détermine quelles variations seront
favorisées lors des reproductions suivantes.

### Modifier une caractéristique

Dans le prototype, une mutation de taille remplace la valeur héritée par un
tirage dans les limites fixes. Une mutation de couleur tire une nouvelle couleur
parmi toutes les couleurs RGB. Une mutation de forme choisit au hasard l'une des
trois autres formes. Dans tous les cas, la valeur héritée est exclue du tirage.
Une couleur différente nécessite qu'au moins une composante RGB change.

À terme, des mutations pourraient également modifier les dimensions ou
l'orientation des sections dans les corps plus complexes.

La **probabilité** décide si une mutation a lieu. L'**amplitude** détermine
l'importance d'une variation numérique. Une mutation fréquente et faible peut
produire des effets différents d'une mutation rare et forte.

### Modifier la structure

Ces mutations sont prévues pour les étapes suivantes et sont exclues du prototype
à une section.

Les mutations structurelles changent le nombre ou l'organisation des sections :

- **Ajout** : créer une section, en prolongement ou comme nouvelle branche.
- **Suppression** : retirer une section ou une branche.
- **Duplication** : copier une section ou un ensemble de sections, puis attacher
  cette copie au corps. Les copies pourront évoluer indépendamment.

![Exemples distincts : allongement, ajout d'une branche, suppression et duplication d'une section terminale](images/mutations.png)

Chaque ligne montre une opération isolée appliquée à une même forme de départ.
Les images ne montrent pas une suite obligatoire de mutations.

La suppression d'une section interne nécessite une règle explicite : retirer
tous ses descendants, les rattacher ou refuser l'opération. De même, la portée
d'une duplication doit être fixée : section seule ou sous-arbre complet.
Ces choix restent ouverts.

### Paramétrer les mutations

Le prototype propose un seul taux global de mutation choisi par l'utilisateur au
démarrage et fixe pendant la simulation. Sa modification entre les tours est
prévue comme évolution future. La valeur par défaut est de 10 %.
Ce taux s'applique à chaque descendant après le croisement : à 10 %, chacun a
10 % de chances de subir une mutation, sans quota exact imposé sur une population.
En cas de mutation, un caractère est choisi au hasard parmi taille, forme et
couleur, avec une chance sur trois pour chacun. La nouvelle valeur est tirée sans
préférence parmi toutes les autres valeurs autorisées du caractère. Un mode avancé avec des
taux détaillés est prévu pour plus tard.

## 5. Le croisement : combiner deux parents

Le croisement construit le génome d'un descendant à partir de deux parents
sélectionnés. Il réassemble de l'information existante ; les mutations apportent
ensuite des modifications supplémentaires. Les parents doivent rester inchangés.

### Extension future : exemple pédagogique sur une chaîne

Le prototype coupe à un même indice dans deux génomes de même longueur, comme
illustré plus haut. L'exemple ci-dessous concerne une évolution ultérieure vers
plusieurs sections et ne définit pas la règle de croisement du prototype.

Pour comprendre le principe, considérons deux génomes linéaires :

```text
Parent A : A1 — A2 | A3 — A4
Parent B : B1      | B2 — B3
Enfant   : A1 — A2 — B2 — B3
```

Dans cet exemple, on garde le début de A et la fin de B. Les points de coupe
sont choisis séparément dans chaque parent. Les étiquettes A1 et B2 désignent
des segments, pas des valeurs numériques à additionner. Cet exemple montre
qu'un descendant peut combiner des parents de longueurs différentes ; il ne
définit pas encore la méthode de sélection des points de coupe.

![Croisement : le descendant reçoit le préfixe A1-A2 et le suffixe B2-B3, sans mutation](images/croisement.png)

Il existe d'autres possibilités, comme choisir des valeurs chez l'un ou l'autre
parent pour des sections mises en correspondance. Cela demanderait une règle
permettant de déterminer quelles sections correspondent entre deux corps.
Une couleur intermédiaire ou une moyenne de dimensions ne résulte donc pas
automatiquement du croisement : une telle interpolation serait un choix distinct.

### Adapter le croisement aux ramifications

Si le génome est un arbre, une piste consiste à copier le corps de A, choisir
un sous-arbre dans cette copie, puis le remplacer par une copie d'un sous-arbre
de B. Le descendant conserve alors une partie de la structure de A et reçoit
une branche de B. Ce procédé est une **proposition à évaluer**, pas une décision.

Il faudra définir les points d'attachement compatibles, le cas où la racine est
choisie, les limites de profondeur et de taille, ainsi que le comportement en
cas de résultat invalide. Un croisement peut changer la taille du génome même
sans mutation structurelle.

## 6. Construire un descendant cohérent

Un enchaînement de travail proposé est : sélectionner les parents, copier et
combiner leurs informations, appliquer les mutations, vérifier le résultat,
puis construire sa représentation graphique.

Le moteur devra préserver les propriétés suivantes :

- Les opérations sur un descendant ne modifient pas les parents : les données
  héritées sont copiées, y compris les branches imbriquées.
- Les dimensions restent positives et dans les bornes retenues.
- Les types de forme et les valeurs de couleur restent valides.
- Dans le cas d'un arbre, chaque section hors racine possède un seul parent et
  aucune branche ne revient vers un ancêtre.
- Les limites du nombre de sections, de branches et de profondeur sont respectées.
- La politique en cas d'échec est explicite : nouvelle tentative, réparation ou
  autre solution à décider, avec un nombre de tentatives borné.

Pour reproduire une expérience, il faudra conserver une graine aléatoire,
les génomes initiaux, les paramètres et la suite des sélections de l'utilisateur.
La version des algorithmes et l'ordre des tirages comptent également : la graine
seule ne suffit pas si les règles ou les actions changent.

## 7. Le déplacement reste indépendant

Les créatures se déplacent globalement comme dans un économiseur d'écran.
Leurs sections restent fixes les unes par rapport aux autres : il n'y a pas de
marche ni d'articulation animée dans cette version.

La vitesse et les règles de déplacement sont communes, hors du génome. La
position d'une créature à l'écran ne se transmet pas à ses descendants. Lorsqu'elle
quitte la zone de simulation par un bord, elle réapparaît du côté opposé. Elle
avance en ligne droite dans une direction initiale aléatoire, conservée lors du
passage au bord opposé. Le moment précis du passage de bord reste à définir.
Les créatures peuvent se superposer et se traversent sans interaction ; une
rencontre ne change pas leur trajectoire et ne déclenche pas de reproduction.

Cette séparation permet de modifier la présentation sans changer les règles
d'hérédité. Elle est actée dans l'[ADR 0001](adr/0001-morphologie-genetique-et-deplacement.md).

## 8. Décisions restant à prendre

Avant l'implémentation du moteur, les prochaines décisions concernent :

1. L'encodage exact de la taille et de la forme, puis celui de plusieurs sections
   et de leurs relations.
2. Les formes disponibles, les valeurs initiales et les bornes des caractères.
3. L'unité de coupe du prototype, puis le croisement des corps de tailles et de
   topologies différentes.
4. Les probabilités, amplitudes, portées et ordre des mutations.
5. La taille de la population et les règles de remplacement des générations.
6. La validation des descendants et le traitement des opérations impossibles.

Les illustrations utilisent des ellipses et des couleurs simplifiées pour
expliquer ces principes. Elles ne fixent pas le style graphique final.
