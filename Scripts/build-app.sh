#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIGURATION="${CONFIGURATION:-Release}"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/.build/DerivedData}"

cd "$ROOT"

xcodebuild \
  -project MacOSTools.xcodeproj \
  -scheme MacOSTools \
  -configuration "$CONFIGURATION" \
  -derivedDataPath "$DERIVED_DATA" \
  -destination 'platform=macOS' \
  build

APP_SOURCE="$DERIVED_DATA/Build/Products/$CONFIGURATION/MacOSTools.app"
APP_DESTINATION="$ROOT/Build/MacOSTools.app"

mkdir -p "$ROOT/Build"
rm -rf "$APP_DESTINATION"
ditto "$APP_SOURCE" "$APP_DESTINATION"
codesign --verify --deep --strict "$APP_DESTINATION"

echo "Built: $APP_DESTINATION"

if [[ "${1:-}" == "--open" ]]; then
  open "$APP_DESTINATION"
fi
