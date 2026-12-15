#!/usr/bin/env bash
# Builds the Chrome Web Store upload zip (extension files only).
set -euo pipefail
cd "$(dirname "$0")/.."
node scripts/check.mjs
VERSION=$(node -p "require('./manifest.json').version")
OUT="dist/ISI-DNS-${VERSION}-webstore.zip"
mkdir -p dist
rm -f "$OUT"
zip -q -r -X "$OUT" manifest.json background.js _locales blocked data filter icons lib popup setup welcome
echo "built $OUT"
