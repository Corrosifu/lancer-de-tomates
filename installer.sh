#!/usr/bin/env bash
# À lancer une fois dans WSL2 (Ubuntu), depuis le dossier du projet : bash installer.sh
# Peut être relancé sans danger. Demande ton mot de passe Linux pour apt.
set -euo pipefail
cd "$(dirname "$0")"
KIT="$HOME/.local/share/jeu-satirique"
SKILLS_COMMIT=e78c7df014e56ac766a15aff46bd689ff40b8cc8   # version relue le 29/12/2026
GUT_COMMIT=aeb5d4f3f7f0a6c9b5e178876d6c99b791fda605      # GUT 9.7.1
GODOT_SHA=9aa00f7a605200940bce3027a567b782f49bd8e940dd06ae9e987bd65aee1b1467edd56ed84fcdcbdd44354bf613bdbb4e5d2913e925850368e150c59ed54c65
step() { printf '\n== %s\n' "$1"; }
stop() { printf '\nARRÊT : %s\n' "$1"; exit 1; }

[ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ] || stop "lance ce script dans WSL2 (Ubuntu), sur un PC 64 bits."
command -v claude >/dev/null || stop "Claude Code n'est pas installé dans WSL2. Voir https://code.claude.com/docs/en/setup"
v=$(claude --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
[ "$(printf '%s\n' 2.1.283 "$v" | sort -V | head -1)" = 2.1.283 ] || stop "Claude Code $v est trop ancien : lance 'claude update', puis recommence."

step "Paquets Linux"
SUDO=sudo; [ "$(id -u)" -eq 0 ] && SUDO=
$SUDO apt-get update -qq
$SUDO apt-get install -y -qq git curl unzip python3 bubblewrap socat ripgrep xvfb libgl1 libgl1-mesa-dri libxcursor1 libxinerama1 libxrandr2 libxi6 libxkbcommon0 libfontconfig1 >/dev/null
echo ok

step "Godot 4.7.2 (version Linux, pour les tests)"
mkdir -p "$KIT" "$HOME/.local/bin"
if ! "$HOME/.local/bin/godot" --version 2>/dev/null | grep -q '^4\.7\.2\.stable'; then
  curl -fL --progress-bar -o "$KIT/godot.zip" https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip
  echo "$GODOT_SHA  $KIT/godot.zip" | sha512sum -c --quiet || stop "le fichier Godot téléchargé est corrompu."
  unzip -oq "$KIT/godot.zip" -d "$KIT"
  install -m755 "$KIT/Godot_v4.7.2-stable_linux.x86_64" "$HOME/.local/bin/godot"
  rm -f "$KIT/godot.zip" "$KIT/Godot_v4.7.2-stable_linux.x86_64"
fi
"$HOME/.local/bin/godot" --version

# fetch <url> <commit> <dossier>
fetch() {
  [ "$(git -C "$3" rev-parse HEAD 2>/dev/null)" = "$2" ] && return
  rm -rf "$3"; git init -q "$3"
  git -C "$3" fetch -q --depth 1 "$1" "$2"
  git -C "$3" -c advice.detachedHead=false checkout -q FETCH_HEAD
}

step "GUT 9.7.1 (tests)"
fetch https://github.com/bitwes/Gut "$GUT_COMMIT" "$KIT/gut"
[ -d game/addons/gut ] || { mkdir -p game/addons; cp -r "$KIT/gut/addons/gut" game/addons/gut; }
echo ok

step "Plugins Claude Code : Context7 et godot-skills"
fetch https://github.com/MindsMaster/godot-claude-code-skills "$SKILLS_COMMIT" "$KIT/godot-skills"
claude plugin marketplace add "$KIT/godot-skills" >/dev/null 2>&1 || true
claude plugin marketplace add anthropics/claude-plugins-official >/dev/null 2>&1 || true
claude plugin install godot-skills@godot-claude-code-skills --scope project
claude plugin install context7@claude-plugins-official --scope project

step "Sandbox de ce projet"
if [ ! -f .claude/settings.local.json ]; then
  cat > .claude/settings.local.json <<'J'
{
  "sandbox": {
    "enabled": true,
    "failIfUnavailable": true,
    "autoAllowBashIfSandboxed": false,
    "allowUnsandboxedCommands": false,
    "filesystem": { "allowWrite": ["/tmp"] }
  }
}
J
fi
echo ok

step "Git"
[ -d .git ] || git init -q -b main
git config core.hooksPath tools/hooks
git config core.fileMode false
git config commit.gpgsign false   # la signature échoue dans la sandbox
git config user.name >/dev/null || git config user.name "$(whoami)"
git config user.email >/dev/null || git config user.email "$(whoami)@localhost"
chmod +x tools/hooks/pre-commit

step "Première vérification"
python3 tools/build_lines.py
bash tools/verify.sh || stop "la vérification échoue. Copie les lignes ci-dessus et demande de l'aide avant de lancer Claude Code."
bash tools/shot.sh .cache/essai.png 1 || echo "Captures d'écran indisponibles : Claude Code travaillera sans contrôle visuel."
if ! git rev-parse -q --verify refs/tags/kit >/dev/null; then
  git add -A
  git update-index --chmod=+x tools/hooks/pre-commit
  git commit -q -m "Kit de départ"
  git tag kit
fi

cat <<'FIN'

PRÊT. Ferme l'éditeur Godot s'il est ouvert, puis lance :

    claude --permission-mode auto

et colle le contenu de COMMANDE_A_COLLER.txt
FIN
