#!/usr/bin/env bash
# Sincroniza Documents -> ~/dev e roda no iPhone (evita build antigo sem mapa/CEP/câmera).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
"$ROOT/scripts/setup_dev_copy.sh"
cd "$HOME/dev/app-multa-mobile"
export PATH="$PWD/flutter-sdk/bin:${PATH}"
export DEV_API_HOST="${DEV_API_HOST:-$(ipconfig getifaddr en0 2>/dev/null || echo 127.0.0.1)}"
flutter pub get
./scripts/run_ios_dev.sh
