#!/usr/bin/env python3
"""Réécrit docs/ASSETS.csv d'après les fichiers produits par les deux scripts de ce dossier."""
import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIELDS = ["fichier", "type", "auteur", "origine", "licence", "usage_commercial", "preuve", "outil_ia", "notes"]
with (ROOT / "docs/ASSETS.csv").open("r", encoding="utf-8", newline="") as f:
    others = [r for r in csv.DictReader(f) if not r["preuve"].startswith("art/make_")]
rows = []
for folder, ext, kind, script in (("art", "svg", "image", "make_svg.py"), ("audio", "wav", "bruitage", "make_sounds.py")):
    for p in sorted((ROOT / "game" / folder).glob(f"*.{ext}")):
        rows.append(dict(fichier=p.relative_to(ROOT).as_posix(), type=kind, auteur="Projet", origine="ia", licence="propriété du projet",
                         usage_commercial="oui", preuve=f"art/{script}", outil_ia="Claude", notes="Produit par script, sans source externe"))
with (ROOT / "docs/ASSETS.csv").open("w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, FIELDS, lineterminator="\n")
    w.writeheader(); w.writerows(others + rows)
print(len(rows), "médias déclarés")
