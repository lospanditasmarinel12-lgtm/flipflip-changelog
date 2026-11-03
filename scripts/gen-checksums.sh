#!/usr/bin/env bash
# Generate SHA256 checksums - Fixed version

set -e

HUB_DIR="/Users/alejandrovenegas/Desktop/Changelog FlipFlip+"

VERSION="$1"
if [ -z "$VERSION" ]; then
    echo "[ERROR] Usage: $0 <version>"
    exit 1
fi

STAGE_DIR="$HUB_DIR/dist/releases"
STAGE_PATH="$STAGE_DIR/$VERSION"
if [ ! -d "$STAGE_PATH" ]; then
    echo "[ERROR] Stage directory not found: $STAGE_PATH"
    exit 1
fi

cd "$STAGE_PATH" || exit 1

echo "[INFO] Generating SHA256SUMS.txt..."

rm -f SHA256SUMS.txt
shasum -a 256 *.zip *.AppImage *.apk *.ipa 2>/dev/null | awk '{print $1"  "$2}' > SHA256SUMS.txt

if [ -f SHA256SUMS.txt ] && [ -s SHA256SUMS.txt ]; then
    echo "[SUCCESS] SHA256SUMS.txt generated:"
    cat SHA256SUMS.txt
else
    echo "[ERROR] Failed to generate checksums"
    exit 1
fi
