# Avancement

Étape en cours : aucune. Démo 1 terminée, voir `docs/DEMO.md`.

Fait : étapes A à E de `docs/PROMPT_SESSION_1.md`, puis tous les dessins refaits en BD franco-belge (`art/make_svg.py`). L'ancien style est sur la branche `v1-cartoon`. Le 30/12 : objets à effet, attaques spéciales, pigeon, défis, public et une de journal (voir `docs/DEMO.md`).

Reste (décision de Bilal) : régler le lancer à la main, écouter les bruitages, enregistrer les répliques, tester sur Android avec 5 amis avant d'ajouter du contenu.

Problèmes :
- L'étiquette git `kit` existe seulement dans la copie de travail de la session 1 : GitHub l'a refusée. Pour que `verify.sh` contrôle l'intégrité ailleurs : `git tag kit 6dcb6b5`.
- Captures : `bash tools/shot.sh .cache/x.png 1 res://test/capture.tscn impact` (ou `duo`, `bombe`, `nuage`, `harangue`, `carton`, `fumee`, `tarte`, `poisson`, `pigeon`, `fin`, `partie`).
- Avant un export, exclure `test/` et `addons/gut/`.
