# Démo 1

## Nouveautés du 30/12

- Tarte (à la tête : aveuglé et immobile), poisson (le fait tourner), éponge (enlève les taches contre des points et calme).
- Furieux après 3 touches, chaque personnage attaque : harangue qui repousse, double en carton, écran de fumée.
- Pigeon : le toucher donne 5 secondes. Il lui arrive de s'oublier sur un personnage.
- Un défi par manche, points doublés les 10 dernières secondes, public qui réagit, bruits de BD.
- Fin de manche en une de journal, avec la photo du meilleur coup à la tête.

Réglages : groupes « Attaques et effets » et « Manche » de `game/data/tuning.tres`. Défis, titres et rangs : `game/scripts/round_stats.gd`.

## Lancer la démo sous Windows

1. Télécharge Godot 4.7.2 stable (version Windows, sans .NET) sur godotengine.org.
2. Récupère le dépôt : `git clone https://github.com/Corrosifu/lancer-de-tomates`.
3. Dans Godot : **Importer**, choisis `game/project.godot`, attends la fin de l'import, puis **F5**.
4. À la souris : attrape la zone sous la ligne rouge, glisse vite vers le personnage et relâche.

Pour juger la sensation au doigt, il faut un téléphone : branche un Android en débogage USB et utilise le déploiement en un clic de Godot (modèles d'export et SDK Android à installer d'abord).

## Vérifié automatiquement

Lancer par gestes simulés (touche, rate, doigt arrêté), priorités des répliques, délai, non-répétition, bandeau, bombe de farine, gags, duo, retrait de chaque personnage, partie du titre à la fin, rejouer, record conservé, sauvegarde abîmée. Une manche entière de 45 s a aussi été jouée par un robot, et les captures ont été relues, y compris au format 1080 × 2400.

## Non vérifié

- La sensation réelle au doigt et à la souris.
- Le son : les fichiers existent et sont joués, mais personne ne les a écoutés.
- Android, les performances sur téléphone, l'éditeur sous Windows.

## À juger à la main

1. Un geste naturel arrive-t-il sur le corps, et un geste vif à la tête ?
2. L'impact claque-t-il assez ? Compare avec « Secousses : non ».
3. Est-ce qu'on a envie de relancer après 45 secondes ?
4. Les bruitages sont-ils drôles ou agaçants ?

## Trois réglages à essayer d'abord

Ouvre `game/data/tuning.tres` dans l'inspecteur.

| Réglage | Valeur | Si c'est trop dur ou mou | Si c'est trop facile ou brusque |
|---|---|---|---|
| `swipe_max_speed` | 4200 | 3200 | 5500 |
| `flight_time_fast` | 0,28 | 0,20 | 0,38 |
| `hit_stop` | 0,055 | 0,09 | 0,03 |

## Défauts connus

- Pas de mise en scène propre au duo (Le Tribun ne désigne pas La Guetteuse) : seulement la réplique.
- La Guetteuse n'a qu'une réplique d'impact ; Le Sortant et Le Tribun ne parlent que sur leur objet ou en duo.
- Le contact est jugé sur des rectangles, pas sur le dessin exact.
- Pas de bouton pause.
- Toutes les répliques sont encore `a_valider` : `verify.sh --release` échouera tant qu'elles ne sont pas validées.
