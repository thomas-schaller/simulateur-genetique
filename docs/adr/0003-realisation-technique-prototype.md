# ADR 0003 — Réalisation technique du prototype à une section

- Date : 2026-12-13.
- Statut : **Accepté** — validation explicite de l’utilisateur le 13 décembre 2026.
- S'appuie sur : [ADR 0002](0002-prototype-une-section.md).
- Détail : [spécifications techniques](../specifications-techniques.md).

## Contexte

Les règles fonctionnelles sont définies : groupe de parents sélectionnés,
naissances en nombre fixe, mutation globale et durée de vie en tours.
Les données et algorithmes doivent être précisés pour guider l'implémentation.

## Décisions

- Génome `TTFRRGGBB` de neuf chiffres hexadécimaux : taille de 0 à 255, forme
  `0` cercle, `1` carré, `2` triangle, `3` losange et couleur RGB.
- Un code unique par forme ; codes `4` à `F` invalides. Cela remplace la
  proposition antérieure de plusieurs codes pour une même forme.
- Taille convertie en 256 dimensions distinctes entre 20 et 120 unités de dessin.
- Coupe uniforme entre chiffres, aux indices 1 à 8 ; la forme est héritée entière.
- Couple ordonné uniforme de deux parents distincts à chaque naissance.
- Mutation uniforme parmi les autres valeurs du champ complet, sans boucle de tentatives.
- Tour préparé puis publié en une seule fois : naissances, vieillissement des
  individus présents au début, disparition des individus ayant atteint leur
  durée de vie et conservation de la sélection des survivants.
- Deux sources d'aléatoire contrôlé : génétique et présentation. Pas d'archive
  illimitée des morts ni de sauvegarde dans ce prototype.
- Dessin regroupé par MultiMesh et shader dans un contrôle commun, sans nœud
  physique par individu, dimensionné
  pour 20 000 vivants et jusqu'à 21 000 individus distincts avant retrait des morts.
- Vitesse commune fixe de 40 unités par seconde ; coordonnées périodiques et
  dessin des portions opposées pour un passage continu aux bords.
- Fond initial `#151922`, interface en français et tests GDScript headless sans dépendance.

## Conséquences

Le génome est lisible. Le croisement conserve un code de forme valide et les
mutations garantissent un changement de caractère. La taille est discrétisée en
256 valeurs ; toutes les couleurs RGB restent représentables.

Un échec de tour conserve l'état précédent, y compris les identifiants et l'état
de l'aléatoire génétique. Le dessin ne modifie pas les descendants produits.

Les performances ont été mesurées sur le matériel de développement ; le rendu
ralentit fortement à 20 000 individus. Voir le guide des tests pour les mesures.
La limite de 1 000 au démarrage ne limite pas le nombre global de vivants.
Les futurs corps en chaîne et en arbre demanderont un modèle et des opérateurs adaptés.

## Alternatives examinées

- Coupe entre bits : combinaisons plus fines mais moins lisibles pour cette validation.
- Coupe entre champs : transmet des caractères entiers sans recombinaison interne.
- Plusieurs codes par forme : ajoute une information génétique sans différence morphologique.
- Une scène physique par individu : inutile pour le déplacement sans interaction.

## Validation et réalisation

Les spécifications ont été acceptées explicitement le 13 décembre 2026. Le
prototype est implémenté et les vérifications sont décrites dans le
[guide des tests](../../tests/README.md).
