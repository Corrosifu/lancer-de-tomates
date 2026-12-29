# Plan de la session 1

- Un seul écran de jeu (`game/scenes/game.tscn`), piloté par `game/main.tscn` qui montre titre, partie ou fin.
- **Lancer** : la direction du doigt donne la ligne de tir, sa vitesse donne la hauteur d'arrivée (faible : trop court, moyenne : corps, forte : tête). L'objet « atterrit » dans le plan du personnage, on ne teste le contact qu'à ce moment. Sinon, un tir venu du bas toucherait toujours le corps avant la tête.
- **Réglages** : `game/data/tuning.tres`, rien ailleurs.
- **Données** : un `.tres` par personnage dans `game/data/characters/`, un par objet dans `game/data/projectiles/`. Le jeu liste ces dossiers. Aucun identifiant de personnage dans le code.
- **Gags** : comportements génériques choisis dans les données (accessoire qui tombe, disparition en nuage, regard opposé).
- **Réactions** : `game/scripts/reactions.gd` choisit seul la réplique et la variante de bruitage.
- **Images et sons** : générés par `art/make_svg.py` et `art/make_sounds.py`, déclarés dans `docs/ASSETS.csv`.

| Étape | Livrable | Contrôle |
|---|---|---|
| A | lancer sur cible grise, impact, réglages, option effets | glissé simulé : touche, rate |
| B | objets, réactions, bulle, bombe de farine | priorités, délai, non-répétition, bandeau, combo |
| C | trois personnages, expressions, gags | répliques spéciales, duo, retrait d'un personnage |
| D | titre, manche de 45 s, fin, sauvegarde | partie complète, record conservé |
| E | quatre captures, `docs/DEMO.md` | relecture visuelle |

Mise à jour du 29/12 : après la démo 1, style graphique refait en BD franco-belge vectorielle (voir `docs/DECISIONS.md`).
