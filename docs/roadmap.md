# Liste des tâches

Le prototype à une section est implémenté et vérifié sous Godot 4.8. Les cases
cochées correspondent aux fonctionnalités livrées ; les étapes ultérieures
restent à faire. Voir le [guide des tests](../tests/README.md) pour les résultats
et la limite de fluidité du rendu à charge maximale.

## Étape 1 — Valider le concept avec une section

Référence : [ADR 0002](adr/0002-prototype-une-section.md).

Les [spécifications techniques acceptées](specifications-techniques.md) et
l'[ADR 0003 accepté](adr/0003-realisation-technique-prototype.md) précisent les
formats et algorithmes implémentés.

- [x] Définir un génome de longueur fixe pour la taille, la forme et la couleur
  `RRGGBB` ; fixer les valeurs autorisées et le décodage.
- [x] Fixer l'unité de coupe, les positions autorisées et le tirage aléatoire.
- [x] Implémenter l'encodage, le décodage et la validation d'un individu.
- [x] Dessiner une section à partir de ses trois caractères.
- [x] Autoriser toutes les couleurs RGB pour les individus et permettre à
  l'utilisateur de choisir la couleur du fond au démarrage et pendant la simulation,
  y compris en pause, sans redémarrage ni modification des génomes.
- [x] Proposer un fond sombre `#151922` au premier lancement ;
  reprendre le réglage précédent lors d'une nouvelle simulation dans la même session.
- [x] Proposer 100 individus par défaut et permettre de modifier ce nombre avant
  le démarrage, entre 2 et 1 000 inclus ; valider ces bornes à la saisie.
- [x] Créer et afficher une population initiale de l'effectif choisi, avec taille,
  forme et couleur tirées sans préférence parmi leurs valeurs autorisées : une
  chance sur quatre par forme et des chances égales entre tailles et entre couleurs,
  sans quotas imposés à la population.
- [x] Ajouter « Nouvelle simulation » pour revenir aux paramètres et générer
  une nouvelle population à l'âge zéro, sans sélection ni suivi de l'ancienne.
- [x] Demander confirmation avant d'abandonner la simulation courante ; annuler
  conserve les individus, leurs données et la sélection.
- [x] Préremplir le formulaire de démarrage avec les valeurs de la simulation
  précédente et permettre leur modification avant de générer une nouvelle population.
- [x] Déplacer les individus selon des règles communes, hors du génome, en leur
  permettant de se traverser sans interaction ni rebond entre eux.
- [x] Fixer la vitesse commune à 40 unités/seconde, sans réglage utilisateur.
- [x] Activer le déplacement dès le démarrage de chaque nouvelle simulation,
  même si la précédente était en pause, sans déclencher de tour automatiquement.
- [x] Ajouter « Pause » et « Reprendre » pour immobiliser les individus pendant
  l'examen et la sélection, sans modifier leurs données ni le groupe sélectionné.
- [x] Permettre « Tour suivant » pendant la pause avec une sélection valide,
  en appliquant les règles normales du tour sans relancer le déplacement des
  survivants ou des nouveau-nés.
- [x] Permettre la sélection manuelle d'un groupe de parents et le tirage d'un
  couple de parents distincts pour chaque descendant, avec réutilisation possible
  des parents entre couples ; exiger au moins deux individus sélectionnés et
  donner la même chance à chaque parent sélectionné.
- [x] Ajouter ou retirer un individu du groupe par clic et afficher un contour de
  sélection, y compris pendant la pause, sans modifier sa couleur génétique.
- [x] En cas de superposition, appliquer le clic uniquement à l'individu affiché
  au-dessus au point cliqué, sans modifier la sélection de ceux situés en dessous.
- [x] Conserver la sélection des parents survivants après chaque tour, retirer
  les individus disparus et permettre la modification du groupe entre les tours,
  sans ajout automatique des nouveau-nés.
- [x] Implémenter le croisement à un point, avec préfixe d'un parent et suffixe
  de l'autre au même indice ; préserver les génomes parentaux.
- [x] Appliquer le taux global comme une probabilité de mutation par descendant,
  puis tirer un caractère parmi taille, forme et couleur en cas de mutation,
  avec une chance sur trois pour chacun.
- [x] Muter la taille ou la couleur en tirant une valeur parmi toutes les valeurs
  autorisées et en conservant les autres caractères.
- [x] Muter la forme en tirant l'une des trois autres formes, sans conserver la
  forme héritée, indépendamment de son encodage.
- [x] Tirer uniformément parmi les autres valeurs autorisées de tout caractère
  muté, en excluant la valeur issue du croisement ; garantir une valeur décodée
  différente, sans changer les autres caractères et sans boucle de tirages non bornée.
- [x] Implémenter les mutations selon les règles retenues et permettre de choisir
  le taux global au démarrage, entre 0 % et 100 % inclus, avec 10 % par défaut,
  sans modification pendant la simulation.
- [x] Proposer une durée de vie de 4 tours par défaut, modifiable au démarrage ;
  valider un nombre entier compris entre 1 et 20 tours inclus.
- [x] Ajouter le bouton « Tour suivant » pour déclencher un tour de reproduction
  et de vieillissement, sans vieillissement lié au temps d'animation.
- [x] Implémenter les naissances à l'âge zéro, sans vieillissement au tour de
  naissance, avec possibilité de reproduction dès le tour suivant.
- [x] Placer les descendants à une position aléatoire dans la zone de simulation,
  indépendamment des parents, en autorisant les superpositions et en respectant
  l'état de pause du déplacement.
- [x] Initialiser tous les individus de départ à l'âge zéro, avec leur durée de
  vie complète et la possibilité d'être parents dès le premier tour.
- [x] Bloquer « Tour suivant » avec moins de deux parents vivants distincts
  sélectionnés, sans naissance, vieillissement ni avancée du compteur de tours.
- [x] Implémenter la durée de vie : possibilité de reproduction pendant le nombre
  de tours prévu, puis disparition en fin du dernier tour.
- [x] Ajouter le choix au démarrage du nombre total fixe de descendants par tour,
  distinct de l'effectif initial : 25 par défaut, entre 2 et 1 000 inclus.
- [x] Produire ce nombre de descendants à chaque tour avec un groupe valide et
  suivre l'effectif vivant après naissances et disparitions ; distinguer les
  tours de simulation des générations généalogiques dans le suivi.
- [x] Afficher au survol une fiche avec taille, forme, couleur, âge en tours et
  génome, sans modifier la sélection, y compris pendant la pause.
- [x] Afficher en permanence le tour, l'effectif vivant, le nombre de parents
  sélectionnés et les naissances et décès du dernier tour, y compris en pause.
- [x] Permettre une reproduction contrôlée de l'expérience : graine, paramètres,
  population initiale et sélections.
- [x] Vérifier le décodage, les coupes, les mutations, les bornes et l'indépendance
  des descendants ; valider visuellement les caractères hérités sur plusieurs générations.

La validation réalisée permet de sélectionner un groupe de parents, produire
des descendants, expliquer leur apparence par les portions héritées et observer
les effets des mutations. Les codes invalides doivent être traités explicitement.

## Étape 2 — Coder plusieurs sections en chaîne

- [ ] Étendre le génome à une liste ordonnée de sections, chacune avec ses caractères.
- [ ] Définir les attachements et le rendu d'un corps de type chenille.
- [ ] Définir les limites du nombre de sections et gérer les longueurs variables.
- [ ] Adapter le croisement aux génomes de longueurs différentes ; décider si les
  coupes respectent les frontières des sections.
- [ ] Ajouter les mutations structurelles : ajout, suppression et duplication de section.
- [ ] Vérifier la validité des corps et la conservation des parents après reproduction.

## Étape 3 — Coder une arborescence

- [ ] Choisir et documenter le codage des relations parent-enfants et des ramifications.
- [ ] Définir les angles, les points d'attachement, les limites de profondeur et de branches.
- [ ] Construire et dessiner des corps ramifiés sans animation des articulations.
- [ ] Définir le croisement de structures ramifiées ; évaluer le remplacement de sous-arbres.
- [ ] Étendre l'ajout, la suppression et la duplication aux branches, avec une
  règle explicite pour les descendants d'une section supprimée.
- [ ] Garantir une racine valide, l'absence de cycles et le respect des limites.

Les étapes 2 et 3 nécessiteront de nouvelles décisions sur le format et les
opérateurs génétiques. Le croisement du prototype n'est pas supposé s'y appliquer
sans adaptation.

## Évolution future — Favoriser certains parents

- [ ] Permettre à l'utilisateur d'attribuer des poids aux parents sélectionnés
  pour augmenter les chances de reproduction de certains individus.
- [ ] Définir les réglages, les règles de tirage et les vérifications de cette
  pondération. Cette évolution est indépendante des étapes sur la structure du
  corps et n'est pas incluse dans le prototype à chances égales.

## Évolution future — Mode avancé de mutation

- [ ] Permettre de détailler les taux de mutation, notamment selon les caractères.
- [ ] Définir les réglages avancés et leur articulation avec le taux global, qui
  reste le seul réglage de mutation proposé dans le prototype.

## Évolution future — Modifier le taux entre les tours

- [ ] Permettre de modifier le taux de mutation entre deux tours sans redémarrer
  la simulation, pour les descendants produits aux tours suivants.
- [ ] Conserver l'historique des taux utilisés afin de pouvoir reproduire l'expérience.

## Évolution future — Sauvegarder et reprendre une simulation

- [ ] Définir les données à conserver : individus et génomes, âges, tour courant,
  sélection, paramètres et état de l'aléatoire nécessaires à la reprise.
- [ ] Définir un format de sauvegarde versionné et les règles de compatibilité.
- [ ] Ajouter la sauvegarde et le chargement, puis vérifier qu'une simulation
  reprise se poursuit comme une simulation restée ouverte dans les mêmes conditions.

## Évolution future — Bilan détaillé des mutations

- [ ] Afficher après chaque tour les descendants ayant subi une mutation et le
  caractère modifié pour chacun d'eux.
- [ ] Définir la présentation de ce bilan et son lien avec les individus affichés.
  Ce bilan est distinct des indicateurs globaux et de la fiche au survol du prototype.

## Évolution future — Régler la vitesse commune

- [ ] Permettre de ralentir ou d'accélérer tous les individus ensemble en réglant
  leur vitesse commune, sans introduire de vitesse génétique.

## Amélioration technique — Charge maximale

- [ ] Améliorer encore le rendu à 20 000 individus sur la carte Intel HD 4000 :
  le prototype reste fonctionnel, mais la fréquence d’affichage baisse fortement.
- [ ] Reprendre les mesures sur le matériel cible avant de garantir un objectif
  de fluidité à cette charge.
