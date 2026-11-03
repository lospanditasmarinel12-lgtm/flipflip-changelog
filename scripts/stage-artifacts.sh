#!/usr/bin/env bash
# Stage artifacts to hub - Fixed version

set -e

HUB_DIR="/Users/alejandrovenegas/Desktop/Changelog FlipFlip+"
DESKTOP_DIR="/Users/alejandrovenegas/Desktop/Flip-Electron"
MOBILE_DIR="/Users/alejandrovenegas/Desktop/flipflip-capacitor"

VERSION="$1"
if [ -z "$VERSION" ]; then
    echo "[ERROR] Usage: $0 <version>"
    exit 1
fi

STAGE_DIR="$HUB_DIR/dist/releases"
STAGE_PATH="$STAGE_DIR/$VERSION"
mkdir -p "$STAGE_PATH"

echo "[INFO] Staging artifacts to $STAGE_PATH"

# Copy from Electron
if [ -d "$DESKTOP_DIR/release" ]; then
    echo "[INFO] Copying from Flip-Electron/release..."
    for f in FlipFlip-macOS-arm64.zip FlipFlip-macOS-x64.zip FlipFlip-Windows-x64.zip FlipFlip-Windows-32bit.zip FlipFlip-Linux.zip FlipFlip-Linux-32bit.zip FlipFlip-Linux-x86_64.AppImage FlipFlip-Audio-Setup-macOS.zip; do
        if [ -f "$DESKTOP_DIR/release/$f" ]; then
            cp "$DESKTOP_DIR/release/$f" "$STAGE_PATH/" && echo "[SUCCESS] Copied $f"
        fi
    done
fi

# Copy from Capacitor
if [ -d "$MOBILE_DIR/dist/release" ]; then
    echo "[INFO] Copying from flipflip-capacitor/dist/release..."
    for f in FlipFlip-Android.apk FlipFlip-iOS.ipa; do
        if [ -f "$MOBILE_DIR/dist/release/$f" ]; then
            cp "$MOBILE_DIR/dist/release/$f" "$STAGE_PATH/" && echo "[SUCCESS] Copied $f"
        else
            echo "[WARN] Not found: $f"
        fi
    done
fi

echo "[INFO] Staged files:"
ls -lh "$STAGE_PATH/" 2>&1 | tail -20

echo "[SUCCESS] Staging complete"
