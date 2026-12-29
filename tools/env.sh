# Commun à verify.sh et shot.sh. Godot écrit dans le projet et non dans le dossier personnel : la sandbox l'exige.
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-$(command -v godot || echo "$HOME/.local/bin/godot")}"
export XDG_DATA_HOME="$ROOT/.cache/data" XDG_CONFIG_HOME="$ROOT/.cache/config" XDG_CACHE_HOME="$ROOT/.cache/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME" "$ROOT/.cache/logs"
