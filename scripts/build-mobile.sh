#!/usr/bin/env bash
# Build flipflip-capacitor (APK and IPA only) - Fixed version

set -e

HUB_DIR="/Users/alejandrovenegas/Desktop/Changelog FlipFlip+"
DESKTOP_DIR="/Users/alejandrovenegas/Desktop/Flip-Electron"
MOBILE_DIR="/Users/alejandrovenegas/Desktop/flipflip-capacitor"

PLATFORM="${1:-all}"

echo "[INFO] Building flipflip-capacitor (APK and IPA only)..."
echo "[INFO] Platform: $PLATFORM"

cd "$MOBILE_DIR" || exit 1

# Make sure dependencies are installed
if [ ! -d "node_modules" ]; then
    echo "[INFO] Installing dependencies..."
    npm ci || exit 1
fi

mkdir -p dist/release

# Build web once
echo "[INFO] Building web assets..."
npm run production || exit 1

if [ "$PLATFORM" = "all" ] || [ "$PLATFORM" = "android" ]; then
    echo "[INFO] Building Android APK..."
    if [ -f "scripts/build-android-release.sh" ]; then
        bash scripts/build-android-release.sh || {
            echo "[WARN] Android build failed or incomplete"
        }
    else
        echo "[WARN] build-android-release.sh not found"
        npx cap sync android || true
        cd android && ./gradlew assembleRelease 2>&1 | tail -30 || true
        cd ..
        APK_PATH=$(find android/app/build/outputs/apk -name "*release*.apk" 2>/dev/null | head -1)
        if [ -n "$APK_PATH" ] && [ -f "$APK_PATH" ]; then
            cp "$APK_PATH" dist/release/FlipFlip-Android.apk
            echo "[SUCCESS] APK copied"
        fi
    fi
fi

if [ "$PLATFORM" = "all" ] || [ "$PLATFORM" = "ios" ]; then
    echo "[INFO] Building iOS IPA..."
    if [ -f "scripts/build-ios-export.sh" ]; then
        bash scripts/build-ios-export.sh || {
            echo "[WARN] iOS build failed or incomplete (may need Xcode/signing setup)"
        }
    else
        echo "[WARN] build-ios-export.sh not found"
    fi
fi

echo "[SUCCESS] flipflip-capacitor build complete"
ls -lh dist/release/ 2>&1 | tail -10
