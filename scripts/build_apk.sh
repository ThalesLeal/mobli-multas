#!/usr/bin/env bash
# Gera APK debug e release do app mobile.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter não encontrado. Instale: brew install --cask flutter"
  exit 1
fi

flutter pub get
flutter build apk --debug
flutter build apk --release

echo ""
echo "APKs gerados:"
echo "  debug:   $ROOT/build/app/outputs/flutter-apk/app-debug.apk"
echo "  release: $ROOT/build/app/outputs/flutter-apk/app-release.apk"
echo ""
echo "Instalar no celular:"
echo "  adb install \"$ROOT/build/app/outputs/flutter-apk/app-debug.apk\""
