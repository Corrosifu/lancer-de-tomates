#!/usr/bin/env bash
# Barrière unique. Godot et GUT peuvent finir avec un code 0 malgré une erreur : on lit donc aussi les journaux.
# Usage : bash tools/verify.sh [--release]
set -uo pipefail
source "$(dirname "$0")/env.sh"
LOGS="$ROOT/.cache/logs"
BAD='SCRIPT ERROR|Parse Error|Parse error|ERROR:|LOAD_FAIL'

fail() { echo "VERIFY: FAIL ($1)"; exit 1; }
for a in "$@"; do [ "$a" = "--release" ] || fail "argument inconnu : $a"; done

# run <nom> <délai en s> <arguments Godot...>
run() {
  local name=$1 limit=$2 log="$LOGS/$1.log"; shift 2
  timeout "$limit" "$GODOT" --headless --path "$ROOT/game" "$@" >"$log" 2>&1
  local rc=$?
  sed -i 's/\x1b\[[0-9;]*m//g' "$log"
  [ $rc -eq 124 ] && fail "$name : délai de ${limit}s dépassé"
  if grep -qE "$BAD" "$log"; then grep -nE -A2 "$BAD" "$log" | head -20; fail "$name : erreur dans le journal .cache/logs/$name.log"; fi
  [ $rc -eq 0 ] || { tail -15 "$log"; fail "$name : code $rc"; }
  echo "ok  $name"
}

"$GODOT" --version 2>/dev/null | grep -q '^4\.7\.2\.stable' || fail "Godot 4.7.2 stable introuvable : $GODOT"
python3 "$ROOT/tools/check_content.py" "$@" || fail "contenu"
echo "ok  contenu"

run import 300 --import
run load 120 -s "$ROOT/tools/load_all.gd"
grep -q 'LOAD_DONE' "$LOGS/load.log" || fail "load : contrôle inachevé"
run boot 60 --quit-after 120
grep -q 'BOOT_OK' "$LOGS/boot.log" || fail "boot : la scène principale n'affiche pas BOOT_OK"

run gut 300 -s addons/gut/gut_cmdln.gd -gdir=res://test -ginclude_subdirs -gexit
files=$(find "$ROOT/game/test" -name 'test_*.gd' | wc -l)
scripts=$(awk '$1=="Scripts"{print $2}' "$LOGS/gut.log")
tests=$(awk '$1=="Tests"{print $2}' "$LOGS/gut.log")
passing=$(awk '$1=="Passing"{print $3}' "$LOGS/gut.log")
[ "${scripts:-0}" -eq "$files" ] || fail "gut : ${scripts:-0} fichier(s) lancé(s) sur $files"
[ "${tests:-0}" -gt 0 ] && [ "${passing:-0}" -eq "$tests" ] || fail "gut : ${passing:-0} test(s) réussi(s) sur ${tests:-0}"
echo "    $tests tests dans $files fichier(s)"

# Le harnais et le registre des répliques doivent rester ceux du kit.
if git -C "$ROOT" rev-parse -q --verify refs/tags/kit >/dev/null 2>&1; then
  changed=$(git -C "$ROOT" diff --name-only kit -- tools docs/REPLIQUES.csv .github)
  [ -z "$changed" ] || echo "INTEGRITE: modifié depuis le kit : $(echo $changed)"
fi
echo "VERIFY: PASS"
