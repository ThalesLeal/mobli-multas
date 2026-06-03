#!/usr/bin/env bash
# Remove xattr/provenance do engine iOS (evita "resource fork... detritus not allowed" no codesign).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FLUTTER_ROOT="${FLUTTER_ROOT:-$ROOT/flutter-sdk}"
ENGINE="$FLUTTER_ROOT/bin/cache/artifacts/engine"

if [[ ! -d "$ENGINE" ]]; then
  echo "Engine iOS não encontrado. Rode: flutter precache --ios"
  exit 1
fi

sanitize_binary() {
  local file="$1"
  [[ -f "$file" ]] || return 0
  local tmp
  tmp="$(mktemp)"
  cat "$file" > "$tmp"
  chmod +x "$tmp"
  mv "$tmp" "$file"
  xattr -c "$file" 2>/dev/null || true
}

echo "Sanitizando binários Flutter em $ENGINE ..."
while IFS= read -r -d '' bin; do
  sanitize_binary "$bin"
done < <(find "$ENGINE" -type f \( -name Flutter -o -name App -o -name 'Flutter.*' \) -print0 2>/dev/null)

xattr -cr "$ENGINE" 2>/dev/null || true
echo "OK: engine sanitizado."
