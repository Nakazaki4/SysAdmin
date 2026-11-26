#!/usr/bin/env bash
# Rootless HashiCorp Packer install for Linux.
# Usage: bash install-packer.sh [version]
set -euo pipefail

VER="${1:-1.16.0}"
BIN_DIR="$HOME/.local/bin"

case "$(uname -s)" in
  Linux) ;;
  *) echo "This script supports Linux only." >&2; exit 1 ;;
esac

case "$(uname -m)" in
  x86_64)        ARCH=amd64 ;;
  aarch64|arm64) ARCH=arm64 ;;
  *) echo "Unsupported arch: $(uname -m)" >&2; exit 1 ;;
esac

for cmd in curl sha256sum; do
  command -v "$cmd" >/dev/null || { echo "Missing: $cmd" >&2; exit 1; }
done

ZIP="packer_${VER}_linux_${ARCH}.zip"
SUMS="packer_${VER}_SHA256SUMS"
BASE="https://releases.hashicorp.com/packer/${VER}"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"

echo "Downloading Packer ${VER} (${ARCH})..."
curl -fsSLO "$BASE/$ZIP"
curl -fsSLO "$BASE/$SUMS"

# set -e stops the script if the checksum doesn't match
grep " ${ZIP}\$" "$SUMS" | sha256sum -c -

mkdir -p "$BIN_DIR"
if command -v unzip >/dev/null; then
  unzip -oq "$ZIP" packer -d "$BIN_DIR"
elif command -v python3 >/dev/null; then
  python3 -m zipfile -e "$ZIP" "$TMP/out"
  mv -f "$TMP/out/packer" "$BIN_DIR/packer"
else
  echo "Need unzip or python3 to extract." >&2
  exit 1
fi
chmod +x "$BIN_DIR/packer"

# Add to PATH in the shell rc file, only once
case "${SHELL:-}" in
  */zsh) RC="$HOME/.zshrc" ;;
  *)     RC="$HOME/.bashrc" ;;
esac
LINE='export PATH="$HOME/.local/bin:$PATH"'
grep -qxF "$LINE" "$RC" 2>/dev/null || printf '\n%s\n' "$LINE" >> "$RC"

"$BIN_DIR/packer" version
echo "Done. Open a new terminal or run: source $RC"
