#!/usr/bin/env bash
# Capture d'écran sans bureau. Usage : bash tools/shot.sh sortie.png [secondes] [res://scene.tscn]
set -uo pipefail
source "$(dirname "$0")/env.sh"
[ $# -ge 1 ] || { echo "Usage : bash tools/shot.sh sortie.png [secondes] [res://scene.tscn]"; exit 2; }
out="$(realpath -m "$1")"; shift
mkdir -p "$(dirname "$out")"; rm -f "$out"
n=$((RANDOM % 400 + 100))
# TCP local et -nolock : la sandbox bloque les sockets Unix et l'écriture dans /tmp.
Xvfb ":$n" -screen 0 1080x1920x24 -ac -nolock -nolisten unix -listen tcp >"$ROOT/.cache/logs/xvfb.log" 2>&1 &
xpid=$!; trap 'kill $xpid 2>/dev/null' EXIT
for _ in $(seq 50); do (exec 3<>"/dev/tcp/127.0.0.1/$((6000 + n))") 2>/dev/null && break; sleep 0.1; done
DISPLAY="127.0.0.1:$n" timeout 120 "$GODOT" --path "$ROOT/game" --rendering-driver opengl3 --audio-driver Dummy \
  --resolution 1080x1920 -s "$ROOT/tools/shot.gd" -- "$out" "$@" >"$ROOT/.cache/logs/shot.log" 2>&1
if [ -s "$out" ]; then echo "SHOT_OK $out"; else tail -n 15 "$ROOT/.cache/logs/shot.log" "$ROOT/.cache/logs/xvfb.log"; echo "SHOT_FAIL"; exit 1; fi
