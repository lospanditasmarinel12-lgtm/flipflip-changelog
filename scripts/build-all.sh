#!/usr/bin/env bash
# MAIN ORCHESTRATOR - Build all FlipFlip platforms - Fixed version

set -e

HUB_DIR="/Users/alejandrovenegas/Desktop/Changelog FlipFlip+"
DESKTOP_DIR="/Users/alejandrovenegas/Desktop/Flip-Electron"
MOBILE_DIR="/Users/alejandrovenegas/Desktop/flipflip-capacitor"

# Parse arguments
BUILD_ALL=false
BUILD_DESKTOP=false
BUILD_MOBILE=false
PLATFORM=""
SUBPLATFORM=""
VERSION_OVERRIDE=""
DO_PUBLISH=false
DO_UPDATE_PAGE=false
STAGE_ONLY=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --all)
            BUILD_ALL=true
            BUILD_DESKTOP=true
            BUILD_MOBILE=true
            shift
            ;;
        --desktop)
            BUILD_DESKTOP=true
            shift
            ;;
        --mobile)
            BUILD_MOBILE=true
            shift
            ;;
        --platform)
            PLATFORM="$2"
            shift 2
            ;;
        --subplatform)
            SUBPLATFORM="$2"
            shift 2
            ;;
        --version)
            VERSION_OVERRIDE="$2"
            shift 2
            ;;
        --publish)
            DO_PUBLISH=true
            shift
            ;;
        --no-publish)
            DO_PUBLISH=false
            shift
            ;;
        --update-page)
            DO_UPDATE_PAGE=true
            shift
            ;;
        --stage-only)
            STAGE_ONLY=true
            shift
            ;;
        *)
            shift
            ;;
    esac
done

# Check tools
command -v node >/dev/null 2>&1 || { echo "[ERROR] node not found"; exit 1; }
command -v npm >/dev/null 2>&1 || { echo "[ERROR] npm not found"; exit 1; }
command -v git >/dev/null 2>&1 || { echo "[ERROR] git not found"; exit 1; }
command -v shasum >/dev/null 2>&1 || { echo "[ERROR] shasum not found"; exit 1; }
command -v gh >/dev/null 2>&1 || { echo "[ERROR] gh not found"; exit 1; }

# Get versions
ELECTRON_VER=$(node -e "console.log(require('$DESKTOP_DIR/package.json').version)")
CAPACITOR_VER=$(node -e "console.log(require('$MOBILE_DIR/package.json').version)")

if [ -z "$ELECTRON_VER" ] || [ -z "$CAPACITOR_VER" ]; then
    echo "[ERROR] Failed to read versions"
    exit 1
fi

# Determine version
if [ -n "$VERSION_OVERRIDE" ]; then
    VERSION="$VERSION_OVERRIDE"
    echo "[INFO] Using override version: $VERSION"
else
    VERSION="$ELECTRON_VER"
    echo "[INFO] Using version from package.json: $VERSION"
fi

# Validate versions match
if [ "$ELECTRON_VER" != "$CAPACITOR_VER" ]; then
    echo "[ERROR] Version mismatch! Electron: $ELECTRON_VER, Capacitor: $CAPACITOR_VER"
    exit 1
fi
echo "[SUCCESS] Versions match: $VERSION"

echo "[INFO] Building version: $VERSION"

# Build
if [ "$BUILD_DESKTOP" = true ] || [ -n "$PLATFORM" ] && [[ "$PLATFORM" =~ ^(macos|windows|linux)$ ]]; then
    P="$PLATFORM"
    [ "$BUILD_ALL" = true ] && P="all"
    [ "$BUILD_DESKTOP" = true ] && [ -z "$PLATFORM" ] && P="all"
    echo "[INFO] Building desktop..."
    bash "$HUB_DIR/scripts/build-electron.sh" "$P" "$SUBPLATFORM" || echo "[WARN] Desktop build had issues"
fi

if [ "$BUILD_MOBILE" = true ] || [ -n "$PLATFORM" ] && [[ "$PLATFORM" =~ ^(android|ios)$ ]]; then
    P="$PLATFORM"
    [ "$BUILD_ALL" = true ] && P="all"
    [ "$BUILD_MOBILE" = true ] && [ -z "$PLATFORM" ] && P="all"
    echo "[INFO] Building mobile..."
    bash "$HUB_DIR/scripts/build-mobile.sh" "$P" || echo "[WARN] Mobile build had issues"
fi

# Stage artifacts
echo "[INFO] Staging artifacts..."
bash "$HUB_DIR/scripts/stage-artifacts.sh" "$VERSION" || exit 1

# Generate checksums
echo "[INFO] Generating checksums..."
bash "$HUB_DIR/scripts/gen-checksums.sh" "$VERSION" || exit 1

echo "[SUCCESS] Build complete!"
echo "[INFO] Staged files in: $HUB_DIR/dist/releases/$VERSION"
