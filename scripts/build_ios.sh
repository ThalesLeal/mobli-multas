#!/usr/bin/env bash
# Gera build iOS (requer Xcode no Mac).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter não encontrado. Instale: brew install --cask flutter"
  exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "Xcode não encontrado. Instale pela App Store e rode: sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
  exit 1
fi

flutter pub get

if [ "${1:-}" = "--no-codesign" ]; then
  flutter build ipa --release --no-codesign
  echo ""
  echo "IPA (sem assinatura): build/ios/ipa/"
else
  flutter build ipa --release
  echo ""
  echo "IPA: build/ios/ipa/"
fi
