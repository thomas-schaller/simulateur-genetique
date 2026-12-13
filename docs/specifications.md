# Spécifications fonctionnelles

Une [proposition technique complète](specifications-techniques.md) détaille les
données, algorithmes et vérifications possibles. Elle distingue les choix
confirmés des propositions restant à discuter.

## Statut et périmètre

Ce document décrit le comportement attendu, pas les fonctionnalités déjà livrées.
Le projet est en conception. L'[ADR 0002](adr/0002-prototype-une-section.md) précise
l'[ADR 0001](adr/0001-morphologie-genetique-et-deplacement.md) : le prototype utilise
une section ; les chaînes et ramifications sont reportées aux étapes suivantes.

## Individu et caractères

- **F01 — Corps simple.** Un individu possède exactement une section.
- **F02 — Taille.** Le génome détermine un paramètre unique qui agrandit ou réduit
  uniformément la forme en conservant ses proportions. La largeur et la hauteur
  ne sont pas des caractères indépendants. Les limites minimale et maximale sont
  fixes pour le prototype, sans réglage par l'utilisateur. Leurs valeurs et
  l'encodage restent à définir.
- **F03 — Forme.** Le génome détermine l'une des quatre formes retenues : cercle,
  carré, triangle ou losange. Leur encodage et le traitement des codes inutilisés
  restent à définir dans les spécifications techniques.
- **F04 — Couleur.** Le génome contient une couleur RGB `RRGGBB`, avec deux chiffres
  hexadécimaux par composante. Le préfixe d'affichage `#` ne fait pas partie des gènes.
  Toutes les couleurs RGB sont autorisées, y compris les très sombres et les très
  claires, sans restriction de palette liée à la couleur du fond.
- **F05 — Présentation.** Chaque individu se déplace globalement sans animation
  interne. Les règles et la vitesse sont communes, hors du génome. La vitesse est
  fixe et non réglable par l'utilisateur dans le prototype ; sa valeur reste à
  définir. Chaque individu
  suit une ligne droite dans une direction initiale aléatoire, conservée pendant
  ses déplacements et lors des passages au bord opposé. Lorsqu'un
  individu quitte la zone de simulation par un bord, il réapparaît du côté opposé.
  Les individus peuvent se superposer et se traversent sans interaction : leur
  rencontre ne provoque ni rebond, ni changement de trajectoire, ni reproduction.
  Le moment précis du passage de bord reste à définir.

## Présentation et commandes

- **F21 — Indicateurs permanents.** Afficher en permanence le numéro du tour,
  le nombre d'individus vivants, le nombre de parents sélectionnés et le nombre
  de naissances et de décès du dernier tour. Les indicateurs restent visibles
  pendant la pause. Un tour bloqué ne change pas les résultats du dernier tour
  effectué ; le nombre de parents sélectionnés suit les changements de sélection.

- **F20 — Nouvelle simulation.** Un bouton « Nouvelle simulation » permet de
  revenir à l'écran des paramètres de démarrage, de les modifier si souhaité et
  de générer une nouvelle population initiale. La nouvelle simulation possède
  sa propre population, sans parents sélectionnés et avec des individus à l'âge
  zéro. Si une simulation est en cours, demander confirmation avant de l'abandonner.
  Annuler conserve la simulation, ses individus et la sélection ; confirmer permet
  de revenir aux paramètres de démarrage, préremplis avec les valeurs de la
  simulation précédente. L'utilisateur peut les conserver ou les ajuster avant
  de générer la nouvelle population. Ce préremplissage dans la session ouverte
  ne constitue pas une sauvegarde permettant de reprendre la population précédente.

- **F19 — Pause du déplacement.** Les individus se déplacent immédiatement au
  démarrage de chaque nouvelle simulation, même si la précédente était en pause.
  Un bouton « Pause » les immobilise pour faciliter leur examen et la sélection
  des parents. Une commande « Reprendre »
  permet de relancer le déplacement. La pause ne modifie ni les génomes, ni les
  âges, ni la sélection par elle-même. « Tour suivant » reste utilisable pendant
  la pause si au moins deux parents vivants distincts sont sélectionnés. Il applique
  normalement les naissances, le vieillissement et les disparitions, sans relancer
  le déplacement : les survivants et les nouveau-nés restent immobiles jusqu'à
  « Reprendre ».

- **F17 — Couleur du fond.** L'utilisateur peut choisir la couleur du fond de la
  zone de simulation au démarrage et la modifier pendant la simulation, y compris
  pendant la pause, sans redémarrage. Ce réglage est indépendant du génome et
  ne modifie pas les couleurs génétiques des individus. Au premier lancement,
  le fond est sombre par défaut ; sa teinte précise reste à définir. Lors d'une
  nouvelle simulation dans la même session, le réglage précédent est repris
  dans le formulaire conformément à F20. La conservation entre deux lancements
  de l'application reste à préciser.

## Population et sélection

- **F06 — Population initiale.** Afficher plusieurs individus présentant des
  variations de caractères. Le nombre proposé par défaut est de 100 individus ;
  l'utilisateur peut le modifier avant le démarrage, entre 2 et 1 000 inclus.
  Tous les individus initiaux commencent à l'âge zéro, avec leur durée de vie
  complète et la possibilité d'être sélectionnés pour le premier tour.
  La taille, la forme et la couleur de chaque individu initial sont tirées au hasard,
  dans les limites et parmi les valeurs autorisées, sans préférence : chaque forme
  a une chance sur quatre et chaque taille ou couleur autorisée a la même chance
  d'être tirée que les autres valeurs de son caractère. Ces probabilités n'imposent
  pas des effectifs égaux dans une population donnée. Ce choix
  ne fixe pas encore l'effectif des générations suivantes.
- **F07 — Sélection manuelle.** L'utilisateur sélectionne un groupe d'individus
  autorisés à se reproduire et déclenche la reproduction. Un clic sur un individu
  l'ajoute au groupe ; un second clic le retire. Un contour distingue les individus
  sélectionnés, sans modifier leur couleur génétique. Ce fonctionnement reste
  disponible pendant la pause. En cas de superposition au point cliqué, seul
  l'individu affiché au-dessus reçoit le clic ; sa sélection est inversée sans
  modifier celle des individus situés en dessous. Pour chaque descendant,
  le simulateur tire deux parents distincts au hasard dans ce groupe. Un même
  individu peut participer à plusieurs couples, y compris pour produire plusieurs
  descendants avec le même partenaire. La sélection doit contenir au moins deux
  individus distincts pour permettre la reproduction. Tous les parents sélectionnés
  ont la même probabilité d'être tirés. Cela ne garantit pas un nombre identique
  de descendants par parent sur un tour donné.
  Après chaque tour, les parents encore vivants restent sélectionnés et les
  individus disparus sont retirés de la sélection. Les nouveau-nés ne sont pas
  automatiquement sélectionnés ; l'utilisateur peut modifier le groupe avant
  le tour suivant. Si moins de deux parents restent sélectionnés, il doit
  compléter le groupe pour débloquer le passage au tour suivant.
  Aucune sélection automatique fondée sur la vitesse, la survie ou une fonction
  de performance n'est prévue ici.
- **F08 — Tours et générations.** Permettre de suivre les descendants au fil de
  la simulation en tenant compte de la durée de vie des individus (F18). Produire
  des descendants ne signifie pas remplacer systématiquement toute la population.
  Un clic sur « Tour suivant » déclenche un tour : reproduction à partir du groupe
  sélectionné et vieillissement des individus. Le temps passé à regarder les
  déplacements ne fait pas avancer les tours ni l'âge des individus. L'utilisateur
  choisit au démarrage un nombre fixe de descendants à produire à chaque tour,
  pour l'ensemble du groupe sélectionné, et non par couple. Ce nombre reste constant
  pendant la simulation et constitue un réglage distinct de l'effectif initial.
  Le nombre proposé par défaut est de 25 descendants par tour, avec un minimum
  autorisé de 2 et un maximum de 1 000. Si moins de deux individus
  vivants distincts sont sélectionnés, le passage au tour suivant est bloqué :
  aucune naissance, aucun vieillissement ni incrément du numéro de tour n'a lieu.
  L'effectif vivant évolue avec les naissances et
  les disparitions ; distinguer les tours des générations généalogiques.
- **F18 — Durée de vie.** L'espérance de vie des individus est définie au début de
  la simulation et exprimée en tours : 4 tours par défaut, modifiables par
  l'utilisateur avant le démarrage, entre 1 et 20 tours inclus.
  Un individu peut être choisi
  comme parent pendant le nombre de tours prévu, puis disparaît à la fin de son
  dernier tour, après avoir eu la possibilité de se reproduire. La sélection
  dans un groupe ne garantit pas qu'il sera effectivement tiré comme parent.
  Les nouveau-nés apparaissent à l'âge de zéro tour ; leur tour de naissance ne
  compte pas dans leur durée de vie. Ils peuvent être sélectionnés comme parents
  dès le tour suivant, qui constitue leur premier tour de vie comptabilisé.
  Chaque descendant apparaît à une position tirée au hasard dans la zone de
  simulation, indépendamment de la position de ses parents. Les superpositions
  sont autorisées. Pendant la pause, les nouveau-nés restent immobiles à cette position.

## Croisement et mutations

- **F09 — Génomes compatibles.** Les génomes du prototype ont la même longueur et
  les caractères occupent les mêmes positions chez tous les individus.
- **F10 — Croisement à un point.** Choisir un indice aléatoire commun aux deux
  parents ; le descendant reçoit le préfixe de l'un et le suffixe de l'autre.
  L'unité de coupe et les positions autorisées restent à préciser. Le croisement
  ne calcule pas de moyenne des caractères.
- **F11 — Mutations de valeurs.** Permettre des mutations de taille, forme et
  couleur, avec un seul taux global choisi par l'utilisateur au démarrage et fixe
  pendant toute la simulation dans le prototype. La valeur par défaut est de 10 %.
  Les valeurs autorisées vont de 0 % à 100 % inclus : 0 % désactive les mutations,
  et 100 % garantit une mutation d'un caractère chez chaque descendant.
  Le taux s'applique à chaque descendant : avec un taux de 10 %, chaque descendant
  a 10 % de chances de subir une mutation après le croisement, sans imposer un
  quota exact de descendants mutés. En cas de mutation, un seul caractère est
  choisi au hasard parmi la taille, la forme et la couleur, avec une probabilité
  de 1/3 pour chacune. Cette égalité des chances n'impose pas un quota par caractère
  sur un tour donné. Une mutation de taille
  remplace la taille héritée par une valeur tirée au hasard dans les limites fixes.
  Une mutation de couleur remplace la couleur héritée par une couleur RGB tirée
  au hasard parmi toutes les couleurs autorisées. Une mutation de forme choisit
  au hasard l'une des trois autres formes et change donc effectivement la forme.
  Quel que soit le caractère choisi, sa valeur après mutation doit être différente
  de sa valeur avant mutation, issue du croisement. Pour la couleur, au moins une
  composante RGB doit changer ; il n'est pas nécessaire de modifier les trois.
  Les deux autres caractères restent inchangés.
  Toutes les autres valeurs autorisées du caractère touché ont la même chance
  d'être choisies ; une mutation de forme donne donc une chance sur trois à
  chacune des autres formes. Cette règle porte sur les valeurs des caractères,
  indépendamment de leur encodage.
  Un mode avancé permettant de détailler les taux est prévu
  pour plus tard ; il n'est pas inclus dans le prototype.
- **F12 — Corps inchangé en structure.** Le prototype ne permet ni ajout,
  suppression, duplication de section, ni ramification.
- **F13 — Parents préservés.** Reproduire deux individus ou modifier un descendant
  ne modifie pas les données génétiques de ses parents.
- **F14 — Descendants valides.** Vérifier les génomes avant le rendu : taille dans
  les bornes, forme autorisée, couleur valide. La stratégie en cas de résultat
  invalide reste à choisir ; elle ne doit pas produire de boucle sans fin.

## Compréhension et reproductibilité

- **F15 — Fiche au survol.** Au survol d'un individu, afficher une fiche indiquant
  sa taille, sa forme, sa couleur, son âge en tours et son génome, afin d'expliquer
  son apparence. Le survol ne modifie pas sa sélection comme parent. La fiche est
  consultable également pendant la pause.
- **F16 — Aléatoire contrôlé.** Prévoir une graine contrôlable. Reproduire une
  expérience nécessite aussi les paramètres, la population initiale, les sélections
  et une même version des algorithmes. Ce contrôle de l'aléatoire ne constitue
  pas une sauvegarde : enregistrer une simulation et la reprendre plus tard
  sont exclus du prototype et prévus comme évolution future.

## Scénario de validation du concept

Le comportement principal du prototype est suffisamment défini pour passer à
la conception technique. Aucun nouveau choix de fonctionnalité n'est nécessaire
à ce stade. Les détails encore ouverts (encodage, bornes visuelles de taille,
valeur de vitesse, teinte sombre initiale, gestion technique des bords et des
entrées invalides) seront précisés dans les spécifications techniques. La
conservation des préférences entre lancements n'est pas nécessaire pour valider
le concept et ne doit pas bloquer cette étape.

1. Générer et afficher une population variée d'individus à une section.
2. Consulter les caractères des individus et sélectionner un groupe de parents.
3. Produire un descendant avec mutations désactivées et une coupe connue lors de
   la vérification ; constater qu'il possède exactement le préfixe de A et le
   suffixe de B, les deux parents tirés dans le groupe. Vérifier que les parents
   sont inchangés et qu'aucun parent n'a été choisi hors du groupe sélectionné.
4. Interpréter le génome du descendant et vérifier sa taille, sa forme et sa couleur.
5. Démarrer une autre expérience avec un taux de mutation non nul ; utiliser des
   tirages contrôlés pour vérifier les cas
   avec et sans mutation, la validité des caractères produits et le changement
   effectif de la valeur du caractère choisi, sans modification des deux autres.
6. Recommencer sur plusieurs générations et vérifier la reproductibilité à
   conditions identiques. Le changement de valeur est garanti ; une petite
   différence de taille ou de couleur peut rester difficile à percevoir à l'écran.

## Étapes ultérieures

Le réglage de la vitesse commune de déplacement est une évolution future.
Il permettra de ralentir ou d'accélérer tous les individus ensemble, sans rendre
la vitesse génétique. Le prototype utilise une vitesse fixe.

Le bilan détaillé des mutations après chaque tour est réservé à une évolution
future : il permettra d'identifier les descendants mutés et le caractère modifié.
Le prototype conserve les indicateurs globaux (F21) et la fiche individuelle au
survol (F15), sans ce bilan détaillé.

La sauvegarde d'une simulation et sa reprise ultérieure sont prévues pour plus
tard. Le format, les données à conserver et la compatibilité entre versions
restent à définir ; aucune commande de sauvegarde ou de chargement n'est prévue
dans le prototype.

Un mode avancé permettra de détailler les taux de mutation, notamment selon les
caractères. Le prototype présente uniquement un taux global. Les réglages précis
du mode avancé et son articulation avec le taux global restent à définir.
La modification du taux de mutation entre les tours est également prévue comme
évolution future ; elle n'est pas disponible dans le prototype.

La possibilité d'attribuer des poids aux parents sélectionnés pour en favoriser
certains est prévue pour plus tard. Le prototype conserve des chances égales,
sans réglage de préférence individuelle. Les modalités de cette pondération
future restent à définir.

Le codage de plusieurs sections en chaîne, les mutations structurelles et le
codage d'une arborescence sont détaillés dans la [liste des tâches](roadmap.md).
Leurs opérateurs génétiques feront l'objet de décisions spécifiques. L'exemple
`TTFRRGGBB` des [principes illustrés](principes-genetiques.md) reste une proposition.
