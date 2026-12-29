#!/usr/bin/env python3
"""REPLIQUES.csv -> game/data/lines.json. Les noms réels et les sources ne sont jamais exportés."""
import csv, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CSV = ROOT / "docs/REPLIQUES.csv"
OUT = ROOT / "game/data/lines.json"


def rows() -> list[dict]:
    with CSV.open(encoding="utf-8-sig", newline="") as f:
        data = list(csv.DictReader(f))
    ids = [r["id"] for r in data]
    if len(ids) != len(set(ids)):
        sys.exit("REPLIQUES.csv : identifiant en double")
    for r in data:
        if r["statut"] not in ("a_valider", "ok", "retire"):
            sys.exit(f"REPLIQUES.csv : statut inconnu pour {r['id']} : {r['statut']!r}")
        if r["type"] not in ("parole_publique", "invente"):
            sys.exit(f"REPLIQUES.csv : type inconnu pour {r['id']} : {r['type']!r}")
    return data


def render(release: bool) -> str:
    kept = [r for r in rows() if r["statut"] != "retire"]
    if release:
        wanted = {r["personnage"] for r in kept}
        kept = [r for r in kept if r["statut"] == "ok"]
        missing = wanted - {r["personnage"] for r in kept}
        if missing:
            sys.exit("Aucune réplique validée (statut ok) pour : " + ", ".join(sorted(missing)))
    lines = [
        {
            "id": r["id"],
            "personnage": r["personnage"],
            "texte": r["texte_exact"],
            "declencheur": r["declencheur"],
            "inventee": r["type"] == "invente",
        }
        for r in kept
    ]
    return json.dumps(lines, ensure_ascii=False, indent=1) + "\n"


if __name__ == "__main__":
    unknown = [a for a in sys.argv[1:] if a != "--release"]
    if unknown:
        sys.exit(f"Argument inconnu : {unknown}")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(render("--release" in sys.argv), encoding="utf-8", newline="\n")
    print(f"Écrit : {OUT.relative_to(ROOT)}")
