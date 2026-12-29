# Session 1 : jusqu'à la première démo

Tu es le développeur principal. Ta mission : partir du squelette fourni et arriver, **sans t'arrêter pour me demander mon avis**, à une démo jouable de 45 secondes avec trois personnages.

Lis d'abord en entier `CLAUDE.md`, `docs/GAME_DESIGN.md`, `docs/REPLIQUES.csv` et `docs/PROGRESS.md`. Si `PROGRESS.md` indique une étape en cours, reprends là au lieu de recommencer.

## Déjà fait, à ne pas refaire

Godot 4.7.2, GUT, la sandbox, git, Context7, les skills Godot et ponytail sont installés. Le harnais (`tools/`) est construit et testé. Ne le modifie pas.

Contrôle de départ : `bash tools/verify.sh` doit finir par `VERIFY: PASS`. Lance aussi `bash tools/shot.sh .cache/depart.png 1`. Si les captures ne marchent pas, note-le et continue sans.

## Autonomie

- Écris ton plan dans `docs/PLAN.md` (30 lignes max), puis enchaîne.
- Devant un choix, prends l'option la plus simple et réversible, et note-la dans `docs/DECISIONS.md`.
- À la fin de chaque étape : `verify.sh` au vert, un commit, `docs/PROGRESS.md` à jour (fait, reste, problèmes). Mon quota peut couper la session à tout moment : une nouvelle session doit pouvoir reprendre avec ce seul fichier.
- Trois échecs sur le même problème : prends une approche plus simple. Si c'est impossible, note-le et passe à ce qui n'en dépend pas.
- Ne t'arrête que si la suite exige un paiement, un mot de passe, une modification de `tools/`, une publication ou la perte de fichiers que tu n'as pas créés.
- Pas de sous-agents. Limite les captures : une à deux par étape.

## Étape A : le lancer

- Glisser puis relâcher : direction et vitesse du doigt déterminent le lancer. L'objet tourne en vol.
- Une cible grise va de gauche à droite, avec deux zones : corps et tête.
- À l'impact : hitmarker, bref arrêt sur image, léger tremblement, recul, son. Une option désactive tremblement et arrêt sur image.
- Tous les réglages dans une seule ressource, avec des plages raisonnables dans l'inspecteur.
- Teste par simulation d'entrée qu'un glissé vers la cible la touche et qu'un glissé à côté la rate.

C'est l'étape la plus importante : si lancer sur un rectangle n'est pas agréable, le reste ne sert à rien.

## Étape B : les réactions

- `CharacterData` (Resource) : identifiant, nom affiché, scène ou visuel, vitesse, façon de bouger.
- `ProjectileData` (Resource) : identifiant, nom, masse, rotation, visuel, son.
- Trois objets : tomate, farine, assiette, choisis par trois gros boutons en bas.
- Un seul composant choisit la réplique dans `lines.json` : `duo:` si les personnages requis sont à l'écran, puis `objet:`, puis `impact`, sinon bruitage seul.
- Jamais deux fois le même son à la suite, délai minimal entre deux répliques.
- La réplique s'affiche en bulle lisible, avec le bandeau si elle est inventée. Le jeu doit être drôle sans le son.
- Déclencheur `combo_max` : au combo maximal, bombe de farine et « Explosion ! ».
- Ignore `special`, `rare`, `victoire` et `fin_partie` : aucun code pour eux dans cette session.

## Étape C : trois personnages

`tribun`, `guetteuse` et `sortant`, selon `GAME_DESIGN.md`.

- Dessins originaux et simples : formes vectorielles (SVG ou dessin Godot), silhouettes très différentes, contours épais, trois expressions (neutre, touché, furieux). Style cartoon, pas de portrait ressemblant.
- Gags : l'auréole du Tribun tombe avec la tomate ; La Guetteuse regarde toujours du mauvais côté ; Le Sortant disparaît dans un nuage de farine.
- Duo : Le Tribun touché pendant que La Guetteuse est à l'écran.
- Sons : bruitages synthétisés par script (impact, assiette, pouf, combo). Aucune voix : j'enregistrerai les répliques moi-même.

## Étape D : la boucle complète

- Écran titre : titre provisoire « LANCER DE TOMATES », bouton Jouer, et la mention : « Jeu parodique. Personnages caricaturaux, voix interprétées par un comédien. Aucune affiliation avec une personne ou un parti. »
- Manche de 45 secondes : score, combo, chrono. Les personnages se relaient ; le duo est possible à chaque partie.
- Écran de fin : score, meilleur score (sauvegarde locale), « réactions découvertes x sur y », Rejouer en un tap.
- Lisible sur un téléphone : boutons d'au moins 120 px de haut, rien d'important sous les bords arrondis.

## Étape E : contrôle final

Joue une partie complète simulée, regarde une capture de l'écran titre, d'un impact avec bulle, du duo et de l'écran de fin. Corrige ce qui est illisible, coupé ou superposé.

## Critères de la démo 1

1. `VERIFY: PASS`, sans ligne `INTEGRITE`.
2. Une partie simulée va du titre à l'écran de fin sans erreur.
3. Un glissé vers la cible touche, un glissé à côté rate (tests).
4. La tomate sur Le Tribun et la farine sur Le Sortant donnent leur réplique spéciale (tests).
5. Le duo Tribun et Guetteuse se déclenche (test).
6. Une réplique inventée affiche le bandeau (test).
7. Le combo maximal déclenche la bombe de farine (test).
8. Pas deux fois le même son à la suite, délai entre répliques respecté (tests).
9. Retirer un personnage ne demande que de supprimer ses données, et le jeu tourne encore (test).
10. Meilleur score conservé après relance (test).
11. Quatre captures regardées et jugées lisibles, ou l'impossibilité est expliquée.
12. `docs/DEMO.md` écrit et tout est committé.

`docs/DEMO.md` (une page) : comment lancer la démo depuis l'éditeur Godot sous Windows, ce qui est vérifié, ce qui ne l'est pas, ce que je dois juger à la main sur la sensation du lancer, les trois réglages à essayer en premier avec leurs valeurs, et les défauts connus.

Ton dernier message contient la sortie de `verify.sh`, celle de `git status --short` et les douze critères avec leur preuve. N'annonce jamais un critère rempli sans l'avoir vérifié.
