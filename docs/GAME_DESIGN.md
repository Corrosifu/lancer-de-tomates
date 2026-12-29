# Conception du jeu (titre provisoire : à choisir)

Jeu mobile 2D satirique, portrait, parties de 45 secondes. On lance des objets ridicules sur des caricatures politiques. **Le plaisir vient de deux choses : un lancer agréable, et la découverte de qui réagit à quoi.**

Ce document n'emploie que des noms de personnages. Les personnes réelles et les sources figurent uniquement dans `REPLIQUES.csv`, qui n'est jamais livré avec le jeu.

## Boucle de jeu

1. Un personnage apparaît et bouge selon son caractère.
2. Le joueur choisit un objet, glisse et relâche.
3. Impact : hitmarker, recul, son, réplique éventuelle.
4. Combo, puis bombe de farine au maximum.
5. Fin de manche, score, découvertes débloquées (« 7 réactions sur 24 »), relance en un tap.

## Trois types de réaction

| Type | Déclencheur | Exemple |
|---|---|---|
| Normale | n'importe quel impact | son court, grimace |
| Spéciale | le bon objet sur le bon personnage | farine sur Le Sortant |
| Duo | deux personnages à l'écran | Le Tribun et La Guetteuse |

## Objets

Tomate, farine, assiette, poisson, tarte, éponge. Au combo maximal : **bombe de farine** (gros « pouf », tout le monde est blanc, la foule crie « Explosion ! »).

Interdits : banane, arme réaliste, grenade, liquide dangereux projeté sur quelqu'un.

## Personnages

| Id | Nom | Caractère | Gag principal | Attaque spéciale |
|---|---|---|---|---|
| `tribun` | Le Tribun | Colérique, cravate rouge, auréole, cordon de musée « Ne pas toucher » | La tomate fait tomber l'auréole, il hurle | Harangue qui repousse les objets |
| `guetteuse` | La Guetteuse | Scrute partout avec de grands gestes | Les objets arrivent du côté où elle ne regarde pas | Désigne une fausse cible |
| `sortant` | Le Sortant | Sûr de lui, valise à la main | La farine déclenche sa réplique | Nuage de poudre |
| `javel` | Monsieur Javel | Maniaque du propre, balai et jet de mousse | Frotte frénétiquement, même quand c'est propre | Broyeuse : projectiles transformés en confettis |
| `baptiseur` | Le Baptiseur | Tient un calendrier | Rebaptise chaque objet « Corinne », l'étiquette change à l'écran | Tous les objets s'appellent Corinne |
| `colosse` | Le Colosse | Calme, en kimono sans logo. **Boss** | Attrape des objets et les renvoie par une prise | Regard fixe, puis ippon |
| `adjudant` | L'Adjudant | Raide, képi | Aligne les tomates par taille, craque à la troisième, le képi décolle | Sifflet : les objets en vol se mettent en rang |
| `premier` | Le Premier de la classe | Cartable, doigt levé | Lance une éponge : le joueur frotte l'écran | Efface du score au correcteur blanc |
| `lyrique` | Le Lyrique | Théâtral, pupitre, bras au ciel | Étire ses fins de phrase jusqu'à s'essouffler | Serre une mini-statue dans ses bras et devient intouchable |

Apparition seulement : `arbitre` (L'Arbitre), passe la tête dans le décor.

## Duos du lancement

1. **Tribun + Guetteuse** : raté sur elle, touché sur lui. Il se montre du doigt, puis la désigne.
2. **Premier + Javel** : au mot « nettoies », Monsieur Javel surgit, fou de joie.
3. **Premier + Adjudant + Arbitre** : les deux premiers se bousculent sur une chaise, L'Arbitre commente.
4. **Lyrique + Tribun** : dispute devant un vieux contrat déchiré.

## Répliques inventées

Toute réplique de type `invente` affiche automatiquement le bandeau **« RÉPLIQUE INVENTÉE »**. Pour `guetteuse_02` : raccord vidéo volontairement raté, bip, bandeau « MONTAGE GROSSIER, ELLE N'A JAMAIS DIT ÇA ». Le jeu doit pouvoir sortir sans elle.

## Limites

- On se moque du rôle, des phrases et des obsessions publiques. Jamais de l'âge, du corps, de l'origine, de la couleur de peau, de la religion, du genre, de l'orientation ou de la vie privée.
- Même férocité, mêmes mécaniques pour tous. Aucun message de vote.
- Ne jamais évoquer la victime des propos détournés par Le Baptiseur.
- Aucun nom réel, logo de parti, de club, de fédération ou de marque dans le jeu, la fiche store, les mots-clés ou la publicité.
- Voix jouées par Bilal, en jeu parodique. Pas d'archive audio, pas de clonage.

## Calendrier visé

| Période | Étape |
|---|---|
| Début janvier | Session 1 : première démo (Tribun, Guetteuse, Sortant). Créer le compte Google Play |
| Mi-janvier | Réglage du lancer, puis test de la démo avec 5 amis. **Si le lancer n'amuse pas, on corrige avant d'ajouter du contenu** |
| Avant tout dessin final | Relecture du casting et de `REPLIQUES.csv` par un avocat |
| Fin janvier à mi-février | Autres personnages, voix, duos, menus |
| 22 février au 8 mars | Test fermé Google Play : 12 testeurs, 14 jours d'affilée |
| Vers le 22 mars | Sortie visée, trois semaines avant le premier tour (11 avril) |

En cas de retard, on retire des personnages, pas des finitions. Ordre de coupe : Baptiseur, Colosse, Adjudant.
