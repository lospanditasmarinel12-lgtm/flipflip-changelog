# FlipFlip Build Orchestrator

This orchestrator builds all FlipFlip platforms from source, stages artifacts with correct filenames, generates SHA256 checksums, and can publish to GitHub Releases on the changelog repo.

**Note:** The `build-all.sh` script will be published as it contains build configuration for APKs and iOS IPAs.

## Prerequisites

- Node.js and npm
- Git
- GitHub CLI (`gh`) authenticated
- Platform-specific tools:
  - **macOS**: Xcode Command Line Tools (for codesigning Electron builds)
  - **Android**: Android SDK, Java
  - **iOS**: Xcode, valid signing certificates/provisioning profiles
- Both `Flip-Electron` and `flipflip-capacitor` must have the same version in package.json

## Usage

From the `Changelog FlipFlip+` directory:

```bash
# Interactive menu
./scripts/build-all.sh

# Build everything
./scripts/build-all.sh --all

# Build desktop only
./scripts/build-all.sh --desktop

# Build mobile only (APK and IPA)
./scripts/build-all.sh --mobile

# Build specific platform
./scripts/build-all.sh --platform macos
./scripts/build-all.sh --platform android
./scripts/build-all.sh --platform ios

# Build and stage only (no publish)
./scripts/build-all.sh --all --no-publish

# Build, update page, commit and push, publish to releases
./scripts/build-all.sh --all --update-page --publish

# Override version (must match both package.json)
./scripts/build-all.sh --all --version 6.2.0
```

## Workflow

1. Reads version from both `Flip-Electron/package.json` and `flipflip-capacitor/package.json` (must match)
2. Builds Electron (all platforms by default on Mac) via wrapper
3. Builds Capacitor for APK and IPA only
4. Stages artifacts to `dist/releases/<version>/` with correct filenames
5. Generates `SHA256SUMS.txt`
6. Optionally updates changelog page, commits and pushes (binaries go to Releases only)
7. Optionally publishes to GitHub Releases on `flipflip-changelog` repo

## Expected Filenames

- `FlipFlip-macOS-arm64.zip`
- `FlipFlip-macOS-x64.zip`
- `FlipFlip-Windows-x64.zip`
- `FlipFlip-Linux-x86_64.AppImage`
- `FlipFlip-Android.apk`
- `FlipFlip-iOS.ipa`
- `FlipFlip-Audio-Setup-macOS.zip`
- `SHA256SUMS.txt`

## Notes

- Binaries are NEVER committed to git - only uploaded to GitHub Releases
- Audio-Setup zip is handled as-is
- Only APK and IPA are built for mobile (no capacitor web artifact)
- The orchestrator runs from your main machine
