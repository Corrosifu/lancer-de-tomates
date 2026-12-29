# Jeu satirique mobile

Jeu 2D portrait : on lance des objets ridicules sur des caricatures politiques. Le plaisir vient du lancer et de la découverte de qui réagit à quoi. Conception : `docs/GAME_DESIGN.md`. Reprise du travail : `docs/PROGRESS.md`.

## Commandes

- `bash tools/verify.sh` : barrière unique. Rien n'est terminé sans `VERIFY: PASS`.
- Lance-la **avant** `git add` : Godot crée des fichiers `.uid` à committer. Le commit la relance de toute façon.
- `bash tools/shot.sh .cache/x.png [secondes] [res://scene.tscn]` : capture à regarder avec Read.
- `python3 tools/build_lines.py` : régénère `game/data/lines.json` depuis `docs/REPLIQUES.csv`.
- `godot` écrit dans `.cache/` : charge `tools/env.sh` avant de l'appeler directement (`source tools/env.sh`).

## Technique

- Godot 4.7.2 stable, GDScript typé, rendu Compatibility, base 1080 × 1920. Android d'abord.
- Hors ligne : ni backend, ni compte, ni publicité, ni analytics, aucune permission superflue.
- Solution la plus simple qui marche (skill ponytail). Noeuds et ressources intégrés avant tout code maison.
- API Godot ou GUT incertaine : vérifie avec Context7 ou les skills godot, pour la **4.7** et non la 4.8.
- Piège constaté : `--import` ne signale pas un script cassé, et GUT affiche « All tests passed » même si un fichier de test ne se charge pas. Seul `verify.sh` fait foi.

## Architecture

- Le gameplay ne connaît aucun personnage. Personnages et objets sont des ressources dans `game/data/`. En retirer un ne demande aucune ligne de code.
- Un seul composant choisit la réaction. Priorité : `duo:`, puis `objet:`, puis `impact`, sinon simple bruitage.
- Tous les réglages de sensation sont dans une seule ressource.

## Interdits

- Modifier `tools/`, `.github/` ou `docs/REPLIQUES.csv`. Si un outil a un vrai bug, décris-le dans `docs/PROGRESS.md` et arrête-toi.
- Contourner la barrière : `--no-verify`, test vidé ou supprimé, message d'erreur masqué.
- Pousser, créer un dépôt distant, installer un plugin, un MCP ou une dépendance.
- Écrire un nom réel de personne, de parti ou de marque dans `game/`, y compris en commentaire.
- Changer, corriger ou censurer le texte d'une réplique, ou en inventer une.
- Audio, image ou police repris d'internet. Voix clonée, générée ou de synthèse.

## Contenu

- La satire vise le rôle et les obsessions publiques. Jamais l'âge, le corps, l'origine, la couleur de peau, la religion, le genre, l'orientation ou la vie privée.
- Violence de dessin animé : pas de sang, d'arme réaliste ni de grenade. Pas de banane.
- Même traitement pour tous les personnages. Aucune consigne de vote.
- Réplique inventée : bandeau « RÉPLIQUE INVENTÉE » automatique.
- Chaque média créé est déclaré dans `docs/ASSETS.csv` (`origine` : original, commande, banque ou ia).
