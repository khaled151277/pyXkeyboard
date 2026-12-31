#!/bin/bash
# PyXKeyboard - Build Linux distribution packages (.deb, .rpm, .pkg.tar.zst, .apk) via nFPM

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

if ! command -v nfpm >/dev/null 2>&1; then
    echo "Error: nfpm not found in PATH." >&2
    exit 1
fi

export VERSION
VERSION="$(tr -d '[:space:]' < ver.txt)"
OUT_DIR="$PROJECT_DIR/dist"
mkdir -p "$OUT_DIR"

echo "Building PyXKeyboard v${VERSION} packages into $OUT_DIR ..."

for fmt in deb rpm archlinux apk; do
    echo "-> Building $fmt package..."
    nfpm package --config nfpm.yaml --packager "$fmt" --target "$OUT_DIR/"
done

echo ""
echo "Done! Generated packages:"
ls -lh "$OUT_DIR"/pyxkeyboard*"${VERSION}"*
