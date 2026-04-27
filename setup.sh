#!/usr/bin/env bash
# Download and build Potree for COPC Viewer
# Run once: ./examples/copc-viewer/setup.sh

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

if [[ -d "build/potree" ]]; then
  echo "Potree already set up. Delete build/ and libs/ to re-download."
  exit 0
fi

echo "Downloading Potree..."
TMPDIR=$(mktemp -d)
curl -sL "https://github.com/potree/potree/archive/refs/heads/develop.zip" -o "$TMPDIR/potree.zip"
cd "$TMPDIR" && unzip -q potree.zip && cd potree-develop

echo "Installing dependencies..."
npm install --silent 2>/dev/null

echo "Building..."
npx gulp build 2>/dev/null

echo "Copying files..."
cp -r build "$SCRIPT_DIR/build"
mkdir -p "$SCRIPT_DIR/libs"
for lib in jquery spectrum jquery-ui other tween d3 proj4 openlayers3 i18next jstree copc three.js plasio; do
  cp -r "libs/$lib" "$SCRIPT_DIR/libs/" 2>/dev/null || true
done

# Download laz-perf.wasm
curl -sL "https://unpkg.com/laz-perf@0.0.5/lib/laz-perf.wasm" -o "$SCRIPT_DIR/laz-perf.wasm"

rm -rf "$TMPDIR"
echo "Done! COPC Viewer is ready."
