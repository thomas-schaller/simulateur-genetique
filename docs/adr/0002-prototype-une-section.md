# ADR 0002 — Valider le concept avec une section et un croisement à un point

- Date : 2026-12-12
- Statut : Accepté pour le périmètre et le principe du croisement
- Précise : [ADR 0001](0001-morphologie-genetique-et-deplacement.md)

## Contexte

Les corps à plusieurs sections et les ramifications compliquent le modèle et
le croisement. Une forme simple suffit pour observer l'hérédité des caractères,
les mutations et les effets de la sélection manuelle.

## Décision

- Le prototype représente chaque individu par une seule section.
- Les individus se déplacent immédiatement au démarrage de chaque nouvelle
  simulation, même si la simulation précédente était en pause.
- Afficher en permanence le numéro du tour, l'effectif vivant, le nombre de
  parents sélectionnés et les nombres de naissances et de décès du dernier tour,
  y compris pendant la pause.
- Le bilan détaillé des mutations après chaque tour (descendants concernés et
  caractère modifié) est une évolution future, exclue du prototype. Les indicateurs
  globaux et la fiche individuelle au survol restent prévus dans le prototype.
- « Nouvelle simulation » revient aux paramètres de démarrage et permet de
  générer une nouvelle population, à l'âge zéro et sans sélection de parents.
  Une confirmation est requise avant d'abandonner une simulation en cours ;
  annuler conserve la simulation et la sélection.
  Le formulaire est prérempli avec les valeurs de la simulation précédente,
  que l'utilisateur peut conserver ou ajuster avant le nouveau démarrage.
- La sauvegarde d'une simulation et sa reprise ultérieure sont des évolutions
  futures, exclues du prototype. Le contrôle de l'aléatoire reste prévu pour les
  vérifications du moteur.
- Une commande « Pause » immobilise les individus pour faciliter leur examen et
  la sélection des parents ; « Reprendre » relance le déplacement. La pause ne
  modifie ni les génomes, ni les âges, ni la sélection par elle-même. « Tour suivant »
  reste utilisable pendant la pause avec une sélection valide et applique les
  règles normales du tour. Les survivants et les nouveau-nés restent immobiles
  jusqu'à « Reprendre ».
- L'espérance de vie des individus est définie au début de la simulation et
  exprimée en tours : 4 tours par défaut, modifiables avant le démarrage, avec
  un minimum de 1 tour et un maximum de 20 tours.
  Un individu peut se reproduire
  pendant le nombre de tours prévu et disparaît à la fin de son dernier tour,
  après sa dernière possibilité de reproduction. La reproduction n'implique pas un
  remplacement systématique de toute la population.
- Un clic sur « Tour suivant » déclenche la reproduction et le vieillissement.
  L'écoulement du temps entre deux clics ne fait pas vieillir les individus.
- Les nouveau-nés apparaissent à l'âge de zéro tour. Leur tour de naissance ne
  compte pas dans leur durée de vie ; ils peuvent se reproduire dès le tour suivant,
  qui est leur premier tour de vie comptabilisé.
- Chaque descendant apparaît à une position aléatoire dans la zone de simulation,
  indépendamment de la position de ses parents ; les superpositions sont autorisées.
  Un descendant né pendant la pause reste immobile jusqu'à « Reprendre ».
- L'utilisateur choisit le nombre d'individus de la population initiale au démarrage.
  La valeur par défaut est de 100 individus, modifiable avant le démarrage.
  Les limites autorisées sont de 2 à 1 000 individus inclus pour la population initiale.
- Tous les individus de la population initiale commencent à l'âge zéro, avec leur
  durée de vie complète ; ils peuvent être sélectionnés pour le premier tour.
- L'utilisateur choisit également au démarrage le nombre total de descendants
  à produire par tour. Ce nombre est fixe pendant la simulation, distinct de
  l'effectif initial et ne s'applique pas séparément à chaque couple. La valeur
  par défaut est de 25 descendants par tour, avec un minimum de 2 et un maximum
  de 1 000.
- Le passage au tour suivant est bloqué si moins de deux individus vivants
  distincts sont sélectionnés. Aucun vieillissement, aucune naissance et aucune
  avancée du compteur de tours ne se produisent dans ce cas.
- La sélection des parents encore vivants est conservée après chaque tour. Les
  individus disparus en sont retirés ; les nouveau-nés n'y sont pas ajoutés
  automatiquement. L'utilisateur peut modifier le groupe entre les tours.
- La taille, la forme et la couleur de chaque individu de la population initiale
  sont tirées au hasard sans préférence parmi les valeurs autorisées : une chance
  sur quatre pour chaque forme et des chances égales entre tailles, ainsi qu'entre
  couleurs. Il n'y a pas de quota imposant des effectifs égaux.
- Le génome code trois caractères : la taille, la forme et la couleur.
- Le prototype propose un seul taux global de mutation choisi par l'utilisateur
  au démarrage, avec une valeur par défaut de 10 %, puis fixe pendant toute la
  simulation. La possibilité de le
  modifier entre les tours est une évolution future.
  La plage autorisée est de 0 % à 100 % inclus : aucune mutation à 0 % et un
  caractère muté chez chaque descendant à 100 %.
  Ce taux est une probabilité par descendant de subir une mutation après le
  croisement ; le caractère touché est choisi au hasard parmi taille, forme et
  couleur, avec une chance sur trois pour chacun. Il n'impose pas de quota exact
  de descendants mutés ni de mutations par caractère.
  Pour la taille et la couleur, la mutation remplace la valeur héritée par un
  tirage parmi toutes les valeurs autorisées du caractère, plutôt que par une
  petite variation. Toute mutation garantit une valeur différente de celle issue
  du croisement pour le caractère touché, en conservant les deux autres caractères.
  Pour la couleur, au moins une composante RGB change.
  Pour la forme, tirer l'une des trois autres formes : la forme héritée est exclue.
  Pour tout caractère muté, toutes les autres valeurs autorisées sont équiprobables.
  Un mode avancé avec des taux détaillés
  est prévu comme évolution future, sans être inclus dans le prototype.
- L'utilisateur sélectionne un groupe de parents par clic : un clic ajoute un
  individu et un second le retire. Un contour signale les individus sélectionnés,
  sans modifier leur couleur génétique, y compris pendant la pause.
  En cas de superposition, seul l'individu affiché au-dessus au point cliqué
  reçoit le clic, sans changement de sélection des individus situés en dessous.
  Au survol, une fiche affiche taille, forme, couleur, âge en tours et génome,
  sans modifier la sélection, y compris pendant la pause.
  Pour chaque descendant, le
  simulateur tire deux parents distincts au hasard dans ce groupe. Un individu
  peut participer à plusieurs couples ; un couple peut être tiré à nouveau.
  Au moins deux individus distincts doivent être sélectionnés. Tous les parents
  sélectionnés ont la même chance de se reproduire dans le prototype, sans quota
  imposant le même nombre de descendants à chacun.
- Favoriser certains parents par une pondération est une évolution prévue pour
  plus tard, suivie dans la liste des tâches et exclue du prototype.
- La taille est un paramètre unique qui agrandit ou réduit uniformément la forme
  en conservant ses proportions ; largeur et hauteur ne sont pas codées séparément.
- Les limites minimale et maximale de taille sont fixes dans le prototype et ne
  sont pas réglables par l'utilisateur. Leurs valeurs restent à définir.
- Les formes disponibles sont le cercle, le carré, le triangle et le losange.
- La couleur est exprimée en RGB hexadécimal, sous la forme `RRGGBB` : deux
  chiffres par composante, de `00` à `FF`, sans canal alpha. Le préfixe `#` peut
  servir à l'affichage ; il n'est pas une donnée héréditaire.
- Toutes les couleurs RGB sont autorisées pour les individus, sans restriction
  de palette. L'utilisateur peut choisir la couleur du fond, qui reste un réglage
  de présentation indépendant du génome.
- La couleur du fond peut être modifiée pendant la simulation, y compris pendant
  la pause, sans redémarrer ni modifier les couleurs génétiques des individus.
- Le fond est sombre par défaut au premier lancement. Sa teinte précise reste
  à définir ; l'utilisateur peut toujours choisir une autre couleur.
- Le croisement utilise un point choisi aléatoirement : le descendant reçoit le
  préfixe d'un parent et le suffixe de l'autre. Pour le prototype, les génomes
  auront la même longueur et la coupe se fera au même indice chez les deux parents.
- La vitesse et le déplacement restent communs et non génétiques.
- La vitesse commune est fixe et non réglable dans le prototype ; sa valeur reste
  à définir. Un réglage pour tous les individus est prévu comme évolution future.
- Chaque individu avance en ligne droite dans une direction initiale aléatoire,
  conservée pendant le déplacement et lors du passage au bord opposé.
- Un individu quittant la zone de simulation par un bord réapparaît du côté opposé.
- Les individus se traversent sans interaction et peuvent se superposer ; leurs
  rencontres ne changent pas leur trajectoire et ne déclenchent pas de reproduction.
- Le codage de plusieurs sections en chaîne, puis celui d'une arborescence,
  sont deux étapes ultérieures distinctes de la [liste des tâches](../roadmap.md).

## Proposition d'encodage à préciser

Un format de longueur fixe facilite la coupe et conserve les positions des
caractères. Exemple illustratif : `TTFRRGGBB`, où `TT` code une taille, `F` une
forme et `RRGGBB` une couleur. Les largeurs de champs, la correspondance entre
taille et dimensions et les codes de forme ne sont pas encore arrêtés.

Une coupe pourrait se faire entre deux chiffres hexadécimaux, y compris au sein
d'un caractère. Le choix de cette unité, plutôt que le bit ou la frontière entre
champs, reste à préciser avant l'implémentation. Une coupe interne à la couleur
permettrait de recombiner ses composantes ou leurs chiffres.

## Conséquences

- Aucun attachement ni mutation structurelle n'est nécessaire dans le prototype.
- Le croisement ne calcule pas une moyenne : il conserve des portions des codes
  parentaux. La couleur obtenue peut différer des deux couleurs parentales.
- Les parents restent inchangés ; le descendant possède ses propres données.
- La validité du résultat doit être vérifiée : des chiffres hexadécimaux valides
  ne garantissent pas une taille visible ou un code de forme autorisé.
- Les schémas de chaînes, de branches et de mutations structurelles restent des
  illustrations des évolutions futures.

## Points restant à définir

- Le format exact de la taille et les valeurs de ses limites fixes.
- L'encodage des quatre formes et le traitement des codes inutilisés.
- L'unité de coupe et la distribution du tirage aléatoire. Une coupe strictement
  interne est proposée pour hériter d'une portion non vide de chaque parent.
- Le choix de l'ordre des parents et la production éventuelle du descendant
  complémentaire (préfixe B et suffixe A).
- Les mutations de valeurs, leurs probabilités et la gestion des génomes invalides.
- Les règles de population et de remplacement des générations.
