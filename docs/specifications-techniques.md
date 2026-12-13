# Spécifications techniques du prototype

- Version : spécification validée le 13 décembre 2026.
- Statut : **Accepté** — validation utilisateur le 13 décembre 2026.
- Références : [spécifications fonctionnelles](specifications.md),
  [ADR 0002](adr/0002-prototype-une-section.md),
  [ADR 0003 accepté](adr/0003-realisation-technique-prototype.md).
- Le prototype est implémenté. Les commandes et résultats de vérification sont
  documentés dans le [guide des tests](../tests/README.md). Les fonctionnalités
  futures restent hors du prototype.

## 1. Objectif et périmètre

Réaliser le prototype à une section : taille uniforme, quatre formes, couleur
RGB, sélection d'un groupe de parents, reproduction par coupe, mutation d'un
caractère et vieillissement par tours manuels. Les fonctionnalités futures
restent hors de cette réalisation : sections multiples, arborescence,
pondération des parents, réglages avancés, sauvegarde et bilan détaillé des mutations.

L'implémentation s'appuie sur Godot 4, GDScript typé et le rendu Compatibility.
Le fichier `project.godot` mentionne actuellement la fonctionnalité `4.8` ;
la version vérifiée est `4.8.stable.official.6b1d9928d`. Ne pas
changer de version de moteur ou ajouter un plugin pour réaliser ce prototype.

## 2. Paramètres et valeurs de présentation

Les réglages fonctionnels validés sont :

- Population initiale : entier de 2 à 1 000, défaut 100.
- Descendants par tour : entier de 2 à 1 000, défaut 25.
- Durée de vie commune : entier de 1 à 20 tours, défaut 4.
- Mutation : de 0 à 100 %, défaut 10 % ; taux fixe pendant la simulation.
- Fond : sombre au premier lancement, modifiable aussi pendant la simulation.

Valeurs techniques validées :

- Taille visible : dimension de 20 à 120 unités de dessin.
- Vitesse commune fixe : 40 unités de dessin par seconde.
- Fond initial : `#151922` ; aucune restriction sur les couleurs des individus.
- Taux saisi par pas d'un point de pourcentage, converti en probabilité entre 0 et 1.
- Fenêtre initiale de 1 280 × 720, redimensionnable, minimum 960 × 640.
- Compteur initial : tour 0 ; naissances et décès du dernier tour : 0.
- Déplacement actif dès le démarrage, sélection vide.
- Aucun enregistrement de préférences sur disque dans le prototype. Les paramètres
  courants, y compris le fond modifié, préremplissent « Nouvelle simulation » en mémoire.

Les valeurs de présentation pourront être ajustées après examen du premier
rendu. Elles ne constituent pas des réglages supplémentaires dans l'interface.

## 3. Génome : un format fixe de neuf chiffres

Utiliser un format nommé `v1`, stocké comme une chaîne de neuf chiffres
hexadécimaux majuscules, sans espace ni préfixe `#` :

```text
TT F RR GG BB
3C 1 18 83 7E  →  3C118837E
```

Les positions sont fixes : taille aux indices 0 et 1, forme à l'indice 2,
couleur aux indices 3 à 8. La version du format est une constante du moteur,
non un gène supplémentaire.

### Taille — F02

`TT` représente un entier `t` de 0 à 255. Sa dimension visible est :

```text
dimension = 20.0 + 100.0 × t / 255.0
```

Cela donne 256 tailles distinctes et positives, de 20 à 120 inclus. Conserver
la valeur réelle pour le dessin, sans arrondir en pixels entiers dans le modèle.
La fiche affiche le code et une dimension à deux décimales pour distinguer
les valeurs proches. Un code `00` ne rend pas l'individu invisible.

### Forme — F03

Utiliser quatre codes, chacun avec une seule signification :

- `0` : cercle, diamètre égal à la dimension.
- `1` : carré, côté égal à la dimension.
- `2` : triangle équilatéral de base horizontale, pointe vers le haut, largeur
  égale à la dimension ; centrer sa boîte englobante sur la position de l'individu.
- `3` : losange dont les sommets sont au milieu des côtés d'une boîte carrée
  de largeur et hauteur égales à la dimension.

Les codes `4` à `F` sont invalides. Cela remplace la proposition antérieure de
quatre codes différents pour une même forme. On évite ainsi une information
redondante qui n'aurait aucun effet sur le dessin.

La taille produit un agrandissement uniforme ; les proportions propres à chaque
forme restent constantes. L'orientation du dessin est fixe et indépendante de
la direction de déplacement : le triangle ne tourne pas pour suivre sa trajectoire.

### Couleur — F04

`RRGGBB` représente un entier de 0 à 16 777 215 (`FFFFFF`). Chaque composante
est décodée sur huit bits puis divisée par 255 pour le dessin. L'opacité est fixe
à 1. La fiche présente la couleur sous la forme `#RRGGBB` avec un échantillon.

Toutes les couleurs sont valides, même identiques au fond. Le moteur ne les
éclaircit ni ne les remplace automatiquement pour améliorer le contraste.

### Validation — F09, F14

Un génome valide possède exactement neuf caractères hexadécimaux et un code de
forme de `0` à `3`. Les minuscules d'une éventuelle entrée sont normalisées avant
validation. Le prototype ne propose pas d'éditeur manuel du génome.

Chaque opération valide ses entrées. Les données générées sont valides par
construction ; aucun mécanisme de réparation aléatoire n'est nécessaire.

## 4. Données et responsabilités

Utiliser des classes GDScript typées basées sur `RefCounted` pour le domaine et
les cas d'usage, sans dépendance aux nœuds, scènes, coordonnées d'écran ou entrées.
Les fichiers ci-dessous sont présents dans le dépôt.

### Domaine — `domain/`

- `genome.gd` : valeur génétique validée ; remplacement d'un champ créant une
  nouvelle valeur. Ne pas exposer de modification en place d'un génome partagé.
- `genome_codec.gd` : encodage, validation et décodage des caractères.
- `genetic_operators.gd` : création aléatoire, croisement et mutation ; source
  d'aléatoire reçue explicitement.
- `individual.gd` : identifiant entier, génome, âge en tours, tour de naissance,
  identifiants des deux parents, génération généalogique.

Les individus initiaux ont un âge, un tour de naissance et une génération de 0,
et aucun parent. Un descendant a pour génération `1 + max(génération A, génération B)`.
Cette donnée interne ne doit pas être confondue avec le compteur de tours.

### Application — `application/`

- `simulation_config.gd` : paramètres validés, fixes pour une simulation.
- `simulation_state.gd` : individus vivants indexés par identifiant, ordre stable,
  identifiants sélectionnés, compteur de tour et dernier bilan.
- `simulation_controller.gd` : initialiser, sélectionner, préparer et valider un tour.
- `turn_result.gd` : nouveaux individus, identifiants disparus et bilan du tour.

Les identifiants augmentent au sein d'une simulation. Garder les références
parentales sous forme d'identifiants, pas de références fortes à tous les ancêtres.
Ne pas conserver indéfiniment tous les individus morts : le prototype n'affiche
pas d'historique généalogique ni de bilan détaillé des mutations.

### Infrastructure — `infrastructure/`

`infrastructure/random_source.gd` adapte le contrat de
`domain/random_source.gd` et fournit une source à graine contrôlable, avec tirage entier
uniforme à bornes inclusives et tirage de probabilité dans `[0, 1[`. L'adaptation
s'appuie sur `RandomNumberGenerator`. Les tests pourront fournir des tirages
contrôlés sans modifier l'algorithme de reproduction.

### Présentation — `presentation/`

- Une scène principale `main.tscn` avec formulaire initial, zone de dessin,
  commandes, indicateurs, fiche au survol et dialogue d'abandon.
- `population_view.gd` : positions, directions, dessin et détection de la cible souris.
- Un script d'interface coordonne les commandes avec l'application et actualise
  l'affichage à partir des résultats publiés.

Les positions et directions restent dans la présentation. Le génome est la
source de vérité pour la morphologie ; le rendu peut mettre en cache son décodage
par individu, sans le recalculer à chaque image.

## 5. Initialisation et aléatoire — F06, F16

Après validation des paramètres, créer exactement `N0` individus à l'âge zéro.
Pour chacun, tirer indépendamment une taille parmi 256 valeurs, une forme parmi
4 et une couleur parmi 16 777 216. Encoder le résultat au format `v1`.
Tirer les valeurs des caractères plutôt que neuf chiffres hexadécimaux quelconques,
car ces derniers pourraient créer un code de forme invalide.

Utiliser deux sources distinctes :

- Génétique : initialisation des génomes, choix des parents, coupes et mutations.
- Présentation : positions et directions initiales, y compris celles des nouveau-nés.

Fournir une graine génétique facultative dans le formulaire : vide pour un
tirage automatique, entier signé de 18 chiffres maximum pour un départ reproductible. La graine effectivement
utilisée est conservée en mémoire et consultable. Ne pas ajouter de commande
rejouant automatiquement les choix de l'utilisateur.

Pour les vérifications, une graine visuelle séparée peut être injectée sans
réglage supplémentaire dans l'interface. Changer le fond, déplacer la souris,
mettre en pause ou dessiner ne consomme aucun tirage génétique.

Pour un même moteur Godot, une même version des règles, les mêmes paramètres,
la même graine et les mêmes choix de parents, le résultat génétique doit être
identique. Trier les identifiants sélectionnés avant chaque tirage pour éliminer
la dépendance à l'ordre des clics ou d'un dictionnaire. Fixer l'ordre des tirages :
parents A/B, coupe, décision de mutation, caractère puis nouvelle valeur.

Godot ne garantit pas la stabilité de l'algorithme interne entre versions du
moteur ; relever sa version dans les résultats de vérification. La graine ne
constitue ni une sauvegarde ni un contrat de reproduction entre versions.

## 6. Couples et croisement — F07, F10, F13

Pour chaque descendant, repartir de la liste complète des `m` parents sélectionnés
encore vivants, triée par identifiant. Avec `m >= 2` :

1. Tirer `i` uniformément parmi `0` à `m-1` : parent A.
2. Tirer `j0` uniformément parmi `0` à `m-2`.
3. Définir `j = j0` si `j0 < i`, sinon `j = j0 + 1` : parent B.
4. Tirer la coupe `k` uniformément parmi `1` à `8`.
5. Créer `enfant = A[0:k] + B[k:9]`.

A donne le préfixe et B le suffixe. Les couples ordonnés sont équiprobables ;
un couple ou un individu peut être réutilisé pour un autre descendant. Aucun
quota de descendants n'est imposé par parent.

Exemple avec `k = 5` :

```text
A       = 3C118 | 837E
B       = 502E0 | 7040
enfant  = 3C1187040
```

La coupe se fait **entre chiffres hexadécimaux**, y compris dans une composante
RGB ou dans la taille. La forme tient sur un chiffre : son code ne peut pas être
fragmenté. Les deux parents et l'enfant restent valides, puisque le code de forme
est transmis entier par l'un des parents. Les coupes 0 et 9 sont exclues.

Le croisement ne produit pas automatiquement un deuxième enfant complémentaire.
Si 25 descendants sont demandés, réaliser exactement 25 tirages de couple et de coupe.

Cette proposition privilégie un génome lisible. Elle ne modélise pas une coupe
entre bits et n'a pas vocation à être appliquée telle quelle aux futurs arbres.

## 7. Mutation garantie différente — F11

Après le croisement, effectuer un tirage de probabilité. À 0 %, ne jamais muter ;
à 100 %, toujours muter. Entre les deux, comparer le tirage au taux configuré.
En cas de mutation, tirer uniformément un des trois caractères : taille, forme,
couleur. Au maximum un caractère change par descendant.

Pour tirer une valeur différente sans boucle de nouvelles tentatives, utiliser
cette règle pour un ensemble d'entiers `0` à `M-1`, de valeur actuelle `v` :

```text
r = tirage uniforme entre 0 et M-2 inclus
nouvelle_valeur = r si r < v, sinon r + 1
```

Chaque autre valeur a ainsi la même chance d'être tirée. Appliquer avec :

- Taille : `M = 256` ; remplacer les deux chiffres `TT`.
- Forme : `M = 4` ; remplacer `F` par l'un des trois autres codes.
- Couleur : `M = 16 777 216` ; remplacer les six chiffres RGB en conservant
  les zéros en tête, par exemple `00000F`.

La comparaison se fait avec la valeur du descendant **après croisement, avant
mutation**, et non avec les deux parents séparément. Les deux autres champs sont
conservés à l'identique. La fonction de taille étant strictement croissante et
les codes de forme uniques, le changement de valeur est aussi un changement de
caractère décodé. Une différence RGB ou de taille peut néanmoins être discrète.

## 8. Déroulement transactionnel d'un tour — F08, F18

Appliquer l’ordre suivant, sans appel au dessin au milieu de l’opération :

1. Refuser si une commande est déjà en cours ou si moins de deux individus vivants
   distincts sont sélectionnés. Aucun état de simulation ni tirage génétique ne change.
2. Prendre un instantané des individus vivants, de la sélection, du prochain
   identifiant et de l'état de la source génétique. Le prochain tour vaut `tour + 1`.
3. Construire exactement `B` nouveau-nés à partir de la sélection de début de tour,
   par croisement puis éventuelle mutation. Leur âge vaut 0 et leur tour de naissance
   est le nouveau tour. Ils ne deviennent pas parents pendant cette opération.
4. Pour chaque individu présent au début du tour, préparer une copie avec un âge
   augmenté de 1. Le conserver si cet âge est inférieur à `L`, sinon le retirer.
5. Composer la nouvelle population : survivants dans leur ordre antérieur, puis
   nouveau-nés dans l'ordre de création. Retirer les morts de la sélection ; ne
   pas ajouter les nouveau-nés. Calculer le bilan et vérifier les invariants.
6. Publier l'état complet, le compteur de tour et les compteurs de naissances et
   décès, puis notifier la présentation une seule fois.

Les données génétiques des parents restent inchangées ; leur âge peut évoluer
normalement. Un parent à son dernier tour reste éligible avant sa disparition.

Un échec de validation interrompt le tour : conserver l'ancien état et restaurer
le prochain identifiant et l'état de la source génétique. Afficher une erreur
explicite, sans réparation silencieuse ni boucle de tentatives. Désactiver les
commandes de tour pendant la transaction pour éviter une réentrée.

Exemple : individu né à la fin du tour 5, durée de vie 4. Il est âgé de 0 après
le tour 5, peut être parent aux tours 6, 7, 8 et 9, puis disparaît en fin de tour 9.
Si moins de deux parents survivent dans la sélection, le prochain tour est bloqué
jusqu'à ce que l'utilisateur complète le groupe parmi les individus vivants.

La pause n'interrompt pas cette transaction. Elle arrête uniquement les déplacements.

## 9. Population maximale et mémoire

Avec `N0` individus initiaux, `B` naissances par tour et une durée de vie commune `L`,
les règles fonctionnelles déterminent l'effectif après `t` tours réussis :

```text
N(t) = (N0 si t < L, sinon 0) + B × min(t, L)
```

Cette formule suppose les paramètres fixes et les `B` naissances à chaque tour
réussi. Les tours refusés n'incrémentent pas `t`.

Avec les valeurs par défaut, les effectifs aux tours 0 à 5 sont :
`100, 125, 150, 175, 100, 100`. Avec les maxima autorisés, la population publiée
peut atteindre **20 000 individus vivants**, et jusqu'à **21 000 individus distincts**
sont présents lors de la préparation des naissances avant retrait des morts.
Les copies de préparation du tour consomment de la mémoire supplémentaire.

Ne pas imposer silencieusement une limite globale de 1 000 : celle-ci concerne
seulement l'effectif initial et les naissances par tour. Éviter les archives
illimitées : conserver les vivants et le dernier bilan ; les traces détaillées
nécessaires aux tests peuvent être produites par le lanceur de vérification.

## 10. Dessin, déplacement et interactions — F05, F07, F15, F17, F19

### Rendu et ordre d'affichage

Utiliser un `Control` personnalisé pour la zone de simulation, avec un enfant
`MultiMeshInstance2D` et un shader de formes pour regrouper les instances en
conservant l'ordre d'affichage. Aucun nœud physique n'est créé par individu.
Mettre en cache les caractères et les polygones de détection à la création.
Le premier dessin direct a été remplacé après mesure de son coût à forte charge.
Le rendu parcourt la population dans son ordre stable : les derniers ajoutés
sont au-dessus. Le contour ne modifie pas cet ordre.

Utiliser le dessin personnalisé de Godot et demander un rafraîchissement quand
les positions, la sélection ou le fond changent. Le dessin ne fait ni reproduction
ni mutation. Cette approche évite de multiplier les nœuds pour de nombreuses
formes simples ; elle ne garantit pas à elle seule une fréquence d'affichage.

### Position et déplacement

Tirer uniformément le centre dans la zone visible et l'angle initial dans
`[0, 2π[`. Une position d'origine peut chevaucher un bord. La direction reste fixe :

```text
vitesse = 40 × (cos(angle), sin(angle))
position = position + vitesse × temps_ecoule
```

Normaliser chaque coordonnée par modulo positif de la largeur ou hauteur de la
zone. Le franchissement est défini par le centre. Pour rendre le passage visuel
continu, dessiner aussi les portions débordantes sur le bord opposé, découpées
aux limites de la zone. Ces copies visuelles partagent un même identifiant :
elles ne sont pas de nouveaux individus. Le contour suit ces copies.

Pendant la pause, ne pas intégrer de déplacement. Après un tour en pause, tirer
les positions des nouveau-nés mais ne pas les déplacer. En cas de redimensionnement,
conserver les positions relatives dans la nouvelle zone ; ne pas modifier le génome,
la taille logique, l'âge ou la direction.

### Clic et survol

Parcourir les individus dans l'ordre inverse du dessin, tester l'appartenance
à la forme réelle et s'arrêter au premier résultat. Inclure les portions visibles
au bord opposé dans ce test. Un clic inverse uniquement sa sélection ; un clic
vide ne change rien. Le même individu a toujours une seule entrée dans le groupe.

Au survol, viser également l'individu du dessus et afficher taille, forme, couleur,
âge et génome. La fiche ne capture pas les clics destinés à la zone et reste dans
la fenêtre. Elle disparaît si la cible n'existe plus ou n'est plus survolée.
La consultation et la sélection fonctionnent en mouvement comme en pause.

Contour de sélection : double trait noir puis blanc, sans teinter la
forme, afin de rester discernable sur des fonds et couleurs variés.

### Organisation de l'interface

Séparer la zone de simulation des commandes et indicateurs pour que les individus
ne soient pas dessinés sous les boutons. Utiliser une barre latérale avec tour,
effectif vivant, nombre de parents sélectionnés, naissances et décès du dernier
tour ; commandes Pause/Reprendre, Tour suivant, fond et Nouvelle simulation.
Le taux fixe et la durée de vie peuvent être affichés comme rappel non modifiable.

Le formulaire initial contient les quatre paramètres validés, le fond et la graine
facultative. Ne pas démarrer tant qu'un champ est invalide ; afficher l'erreur près
du champ. La saisie entière est obligatoire pour les effectifs et la durée de vie.

Après « Nouvelle simulation », demander confirmation avant d'abandonner ; Annuler
conserve l'état et la sélection. Figer temporairement le déplacement
pendant ce dialogue puis de restaurer l'état de pause initial en cas d'annulation.
Après confirmation, préremplir le formulaire avec les paramètres précédents ;
le nouveau démarrage remet le tour à 0, les bilans à 0, les âges à 0 et vide la
sélection. Le déplacement repart immédiatement, même si la précédente était en pause.
La graine automatique reste automatique ; une graine explicite conserve sa valeur.

## 11. Performance et validation visuelle

Cibles de vérification proposées, à mesurer sur la machine de développement :

- Déplacement et sélection fluides avec les 100 individus du réglage par défaut ;
  objectif de 60 images par seconde sur cette machine, à confirmer par mesure.
- Simulation fonctionnelle à 20 000 vivants et préparation d'un tour maximal de
  1 000 naissances, sans blocage durable, corruption ni croissance mémoire sans limite.
- Relever séparément le temps de calcul d'un tour, le temps de dessin, le temps
  de recherche au survol et la mémoire. Ne pas promettre 60 images par seconde
  à la charge maximale sans mesure.

Le déplacement et le dessin ont un coût proportionnel au nombre de vivants.
La recherche de cible parcourt au pire tous les individus. Prévoir son déclenchement
au changement de souris ou de positions ; ne pas modifier la logique génétique
pour compenser un problème de rendu. Si les mesures l'exigent, ajouter un index
spatial pour le survol ou revoir le regroupement du dessin, avant de déclarer
le prototype compatible avec tous les maxima autorisés.

## 12. Vérifications et critères d'acceptation

Le lanceur `tests/run_tests.gd`, basé sur `SceneTree`, exécute les vérifications
du moteur et du rendu logique sans dépendance externe. Le code de sortie est
non nul en cas d’échec. `tests/ui_flow_tests.gd` vérifie les parcours de l’interface.
Voir le guide des tests pour le contrôle graphique et les mesures de charge :

```bash
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/run_tests.gd
```

Dans les commandes, `godot` désigne le binaire Godot 4.8 installé. Adapter le nom
ou utiliser le chemin complet du binaire si nécessaire.

### Encodage et génétique — F01–F04, F09–F14

- Vérifier les 256 codes de taille, les quatre formes, les zéros RGB en tête,
  le noir et le blanc ; refuser les codes de forme 4 à F et les génomes mal formés.
- Vérifier les huit coupes d'exemples connus, la validité des descendants,
  l'ordre A/B et la préservation des génomes parentaux.
- Vérifier la mutation aux taux 0 et 100 %, et avec des tirages de part et d'autre
  du seuil ; vérifier qu'un seul caractère décodé change.
- Vérifier exhaustivement la règle d'exclusion sur les petites plages : chaque
  autre valeur doit être atteignable exactement une fois. Vérifier les cas
  extrêmes de couleur sans énumérer les 16 millions de valeurs.
- Vérifier les tirages de couples : jamais deux fois le même parent dans un
  couple, réutilisation possible entre descendants, symétrie des candidats.

### Tours et population — F06–F08, F18, F21

- Valider les paramètres aux bornes et refuser les valeurs hors plage ou non finies.
- Vérifier l'âge initial 0, l'exclusion des nouveau-nés du vieillissement de leur
  tour de naissance, la dernière reproduction avant disparition et les durées 1 et 20.
- Comparer l'effectif à la formule sur les réglages par défaut et les maxima.
- Vérifier la conservation de la sélection des survivants et le retrait des morts.
- Vérifier qu'un tour refusé ou en échec ne modifie ni état ni aléatoire génétique.
- Vérifier les compteurs initiaux et leur actualisation ; un refus conserve le dernier bilan.
- Rejouer les mêmes conditions et obtenir les mêmes génomes, même en changeant
  la fréquence du dessin, le fond ou l'ordre des clics de sélection.

### Interface — F05, F07, F15, F17, F19–F21

Examiner dans Godot les quatre formes et tailles extrêmes, le passage continu
aux bords et aux coins, les clics sur formes et portions opposées, la priorité
visuelle en superposition, le contour sur fond clair et sombre, la fiche et ses
mises à jour après un tour. Vérifier les tours pendant la pause, le dialogue
Annuler/Confirmer, le préremplissage des paramètres, le démarrage immédiat, le
changement de fond et le redimensionnement sans modification des données génétiques.

Les vérifications ont été exécutées sous Godot 4.8 ; voir les résultats et les
limites de performance dans le [guide des tests](../tests/README.md).

## 13. État de réalisation

Le codec, les tirages, les opérateurs génétiques, le tour atomique, l'âge, la
sélection, les bilans et l'interface sont implémentés. Le rendu utilise un
MultiMesh et un shader, avec contrôle graphique des formes et des clics.
Les mesures de performance sont propres au matériel et à la session de test ;
le rendu à 20 000 vivants est sensiblement plus lent que le réglage par défaut.
Les étapes suivantes restent celles de la [liste des tâches](roadmap.md).

## 14. Références techniques

- [Dessin personnalisé en 2D — documentation Godot](https://docs.godotengine.org/en/stable/tutorials/2d/custom_drawing_in_2d.html)
  : dessin de nombreuses formes dans un même nœud et actualisation explicite.
- [RandomNumberGenerator — documentation Godot](https://docs.godotengine.org/en/stable/classes/class_randomnumbergenerator.html)
  : graines et état contrôlables ; algorithme interne non contractuel entre versions.
- [Ligne de commande — documentation Godot](https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html)
  : import, exécution de scripts et mode headless.

- [MultiMesh — documentation Godot](https://docs.godotengine.org/en/stable/classes/class_multimesh.html)
  : instances regroupées pour réduire les appels de dessin.
