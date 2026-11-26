#!/usr/bin/env bash
# Rootless Vagrant install for Linux x86_64.
set -euo pipefail

VER="${1:-2.4.9}"
BIN_DIR="$HOME/.local/bin"
[ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ] || { echo "Linux x86_64 only" >&2; exit 1; }

ZIP="vagrant_${VER}_linux_amd64.zip"
SUMS="vagrant_${VER}_SHA256SUMS"
BASE="https://releases.hashicorp.com/vagrant/${VER}"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"

curl -fsSLO "$BASE/$ZIP"
curl -fsSLO "$BASE/$SUMS"
grep " ${ZIP}\$" "$SUMS" | sha256sum -c -

mkdir -p "$BIN_DIR"
unzip -oq "$ZIP" vagrant -d "$BIN_DIR"
chmod +x "$BIN_DIR/vagrant"

LINE='export PATH="$HOME/.local/bin:$PATH"'
grep -qxF "$LINE" "$HOME/.zshrc" 2>/dev/null || printf '\n%s\n' "$LINE" >> "$HOME/.zshrc"

"$BIN_DIR/vagrant" --version
echo "Done. Run: source ~/.zshrc"