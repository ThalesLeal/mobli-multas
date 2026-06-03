#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

export PATH="$ROOT/flutter-sdk/bin:$PATH"
export COPYFILE_DISABLE=1
export COPY_EXTENDED_ATTRIBUTES_DISABLE=1

DEV_HOST="${DEV_API_HOST:-$(ipconfig getifaddr en0 2>/dev/null || echo "10.40.1.73")}"
DEVICE_ID="${IOS_DEVICE_ID:-00008140-000575563678801C}"

if [[ "$ROOT" == *"/Documents/"* ]]; then
  echo "Este projeto está em Documents — no iOS isso costuma gerar erro 255 (codesign)."
  echo ""
  echo "Use a cópia em ~/dev:"
  echo "  ./scripts/setup_dev_copy.sh"
  echo "  cd ~/dev/app-multa-mobile"
  echo "  export DEV_API_HOST=\$(ipconfig getifaddr en0)"
  echo "  ./scripts/run_ios_dev.sh"
  exit 1
fi

echo "==> Flutter: $(flutter --version | head -1)"
flutter precache --ios
"$ROOT/scripts/sanitize_flutter_engine.sh"
flutter pub get
rm -rf build
flutter run -d "$DEVICE_ID" --dart-define="DEV_API_HOST=$DEV_HOST"
