#!/usr/bin/env bash
# Copia o projeto para ~/dev sem metadados do iCloud/Documents (corrige codesign 255).
set -euo pipefail

SRC="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${1:-$HOME/dev/app-multa-mobile}"

echo "Origem:  $SRC"
echo "Destino: $DEST"
mkdir -p "$(dirname "$DEST")"
rm -rf "$DEST"
ditto --norsrc --noextattr "$SRC" "$DEST"

echo ""
echo "Pronto. Rode:"
echo "  cd \"$DEST\""
echo "  export DEV_API_HOST=\$(ipconfig getifaddr en0)"
echo "  ./scripts/run_ios_dev.sh"
