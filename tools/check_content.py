#!/usr/bin/env python3
"""Contrôles de contenu : répliques à jour, droits déclarés, aucun nom réel dans le jeu."""
import csv, re, sys, unicodedata
from pathlib import Path

import build_lines

ROOT = build_lines.ROOT
GAME = ROOT / "game"
ASSETS = ROOT / "docs/ASSETS.csv"
MEDIA = {".png", ".jpg", ".jpeg", ".webp", ".svg", ".ogg", ".wav", ".mp3", ".ttf", ".otf", ".woff2"}
REQUIRED = ("type", "auteur", "origine", "licence", "usage_commercial", "preuve")
errors: list[str] = []


def plain(s: str) -> str:
    s = unicodedata.normalize("NFKD", s.lower())
    s = "".join(c for c in s if not unicodedata.combining(c))
    return re.sub(r"[_\-]+", " ", s)


files = [p for p in GAME.rglob("*") if p.is_file() and not {".godot", "addons"} & set(p.relative_to(GAME).parts)]

# 1. lines.json correspond exactement au registre
expected = build_lines.render("--release" in sys.argv)
if not build_lines.OUT.exists() or build_lines.OUT.read_text(encoding="utf-8") != expected:
    errors.append("lines.json diffère de REPLIQUES.csv : lance python3 tools/build_lines.py")

# 2. chaque média est déclaré
with ASSETS.open(encoding="utf-8-sig", newline="") as f:
    declared = {r["fichier"]: r for r in csv.DictReader(f)}
present = {p.relative_to(ROOT).as_posix() for p in files if p.suffix.lower() in MEDIA}
errors += [f"média non déclaré dans ASSETS.csv : {p}" for p in sorted(present - declared.keys())]
errors += [f"ASSETS.csv cite un fichier absent : {p}" for p in sorted(declared.keys() - present)]
for name, r in declared.items():
    empty = [k for k in REQUIRED if not (r.get(k) or "").strip()]
    if r.get("origine") == "ia" and not (r.get("outil_ia") or "").strip():
        empty.append("outil_ia")
    if r.get("origine") not in ("original", "commande", "banque", "ia"):
        errors.append(f"ASSETS.csv : origine invalide pour {name}")
    if empty:
        errors.append(f"ASSETS.csv : champ vide pour {name} : {', '.join(empty)}")

# 3. aucun nom réel dans le jeu
names = {plain(r["auteur"]).split(" ", 1)[-1] for r in build_lines.rows() if r["type"] == "parole_publique"}
names = {re.sub(r"^(luc) ", "", n) for n in names}
pattern = re.compile(r"(?<![a-z])(" + "|".join(r"\s*".join(map(re.escape, n.split())) for n in sorted(names)) + r")(?![a-z])")
for p in files:
    text = p.relative_to(GAME).as_posix()
    if p.suffix.lower() not in MEDIA - {".svg"}:
        text += "\n" + p.read_text(encoding="utf-8", errors="ignore")
    text = re.sub(r"([a-z])([A-Z])", r"\1 \2", text)  # NomCompose -> Nom Compose
    if m := pattern.search(plain(text)):
        errors.append(f"nom réel « {m.group(1)} » dans {p.relative_to(ROOT)}")

for e in errors:
    print("CONTENU:", e)
sys.exit(1 if errors else 0)
