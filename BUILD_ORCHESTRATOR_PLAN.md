# Build Orchestrator Plan (FlipFlip)

## Goal
Create a unified, local orchestrator (run from your main machine) to build everything from source/artifacts, normalize filenames to match the changelog website, generate SHA256 hashes ("ashes"), and publish only to GitHub Releases on the changelog repo. Make both projects clone-and-build friendly, keep versions in sync, and support flexible build options with optional page updates/commits.

**IMPORTANT NOTES:**
- The ALL-BUILD orchestrator script WILL be published (it contains keys/config for building APKs and iOS IPAs). Store it in `Changelog FlipFlip+/scripts/` as the hub control center.
- Only publish to GitHub Releases on the changelog repo. Do NOT commit large binaries to git.
- Audio-Setup (FlipFlip-Audio-Setup-macOS.zip) stays as-is - no changes.
- Mobile builds produce ONLY APK and IPA (no capacitor web artifact needed).
- Electron and Capacitor MUST share the same version. Scripts read from their respective package.json and enforce synchronization.
- Website download links must NOT break. Filenames must match exactly what `index.html` expects.
- "Update github page and commit and push all with the builded files" option should update the page if needed so links don't break, commit, and push in the changelog repo. Binaries go to Releases only.

## Current State
- **Changelog hub**: `Changelog FlipFlip+/` (website repo) at `https://github.com/lospanditasmarinel12-lgtm/flipflip-changelog.git`. `index.html` pulls from `releases/latest/download/` and fetches release metadata via GitHub API. PLATFORMS array expects specific filenames.
- **Electron**: `Flip-Electron/` at `https://github.com/lospanditasmarinel12-lgtm/FlipFlip-Electron.git`. Has `Makefile` (electron-packager) and `scripts/build-mac.sh` (advanced but uses `/tmp/eeltpl*`, hardcoded cert hash, prebuilt helpers). Version in package.json.
- **Capacitor**: `flipflip-capacitor/` at `https://github.com/lospanditasmarinel12-lgtm/flipflip-capacitor.git`. Version in package.json. Has custom plugins. Recent changes documented in `CHANGES.md` (local media preview fix, scene playback fix, drag-and-drop removal, etc.).

## Expected Filenames (must match exactly)
- `FlipFlip-macOS-arm64.zip`
- `FlipFlip-macOS-x64.zip`
- `FlipFlip-Windows-x64.zip`
- `FlipFlip-Linux-x86_64.AppImage`
- `FlipFlip-Android.apk`
- `FlipFlip-iOS.ipa`
- `FlipFlip-Audio-Setup-macOS.zip`
- `SHA256SUMS.txt` (attached to release)

## Architecture

```
Desktop/
├── Flip-Electron/                      # source for desktop
├── flipflip-capacitor/                 # source for mobile (APK/IPA only)
└── Changelog FlipFlip+/                # HUB (website + orchestrator)
    ├── scripts/
    │   ├── lib/
    │   │   ├── common.sh               # shared helpers, logging, version detection
    │   │   └── config.sh               # config loading
    │   ├── config.env.example          # example config
    │   ├── build-electron.sh           # wrapper for Flip-Electron builds
    │   ├── build-mobile.sh             # wrapper for flipflip-capacitor (APK/IPA)
    │   ├── stage-artifacts.sh          # normalize and stage to dist/releases/<version>/
    │   ├── gen-checksums.sh            # generate SHA256SUMS.txt
    │   ├── update-page.sh              # update github page if needed, ensure links don't break
    │   ├── publish-release.sh          # gh release create/upload to changelog repo ONLY
    │   ├── build-all.sh                # MAIN ORCHESTRATOR (will be published - has build keys)
    │   └── README.md
    ├── dist/
    │   └── releases/                   # staged outputs (gitignored)
    └── posts/                          # changelog posts
```

## Implementation Plan

### Phase 1: Make Projects Clone-and-Build Friendly

#### 1.1 Flip-Electron (`/Users/alejandrovenegas/Desktop/Flip-Electron/`)
- [ ] **Parameterize `scripts/build-mac.sh`**
  - Read env vars with defaults: `DEV_ID_HASH`, `ELECTRON_TEMPLATES_DIR` (default: repo-local `build/templates/`), `AUDIO_HELPER_DIR` (default: `audio_helper/build/`), `VERSION`/`BUILD_NUMBER` from package.json or env
  - Remove hard dependency on `/tmp/eeltpl*`; fallback to instructions if missing
  - Call audio helper builder if needed
- [ ] **Add `scripts/build-audio-helpers.sh`**
  - Build both arm64 and x86_64 with `swiftc -O` if binaries missing/outdated
  - Output to `audio_helper/build/`
- [ ] **Add `scripts/build-desktop.sh`** (portable entrypoint)
  - Detect OS/arch, orchestrate builds
  - Support building specific platforms
  - Read version from package.json
- [ ] **Update `package.json` scripts**
  - Add `build:desktop`, `build:desktop:mac`, `build:desktop:win`, `build:desktop:linux`
- [ ] **Improve `Makefile`**
  - Keep similar style to current Makefile but add version awareness in messages
  - Produce outputs in expected locations/names
- [ ] **Ensure filename normalization**
  - Outputs: `FlipFlip-macOS-arm64.zip`, `FlipFlip-macOS-x64.zip`, `FlipFlip-Windows-x64.zip`, `FlipFlip-Linux-x86_64.AppImage`
  - Keep `FlipFlip-Audio-Setup-macOS.zip` handling as-is
- [ ] **Add `BUILDING.md`**

#### 1.2 flipflip-capacitor (`/Users/alejandrovenegas/Desktop/flipflip-capacitor/`)
- [ ] **Add `scripts/build-android-release.sh`**
  - Build web: `npm run production`
  - Sync: `cap sync android`
  - Build: `./gradlew assembleRelease` in `android/`
  - Copy signed APK to `dist/release/FlipFlip-Android.apk`
  - Document keystore setup (never commit secrets)
- [ ] **Add `scripts/build-ios-export.sh`**
  - Build web: `npm run production`
  - Sync: `cap sync ios`
  - Archive with xcodebuild to `build/`
  - Export archive with xcodebuild using `ExportOptions.plist` to produce `FlipFlip-iOS.ipa`
  - Copy to `dist/release/FlipFlip-iOS.ipa`
  - Handle workspace/scheme correctly
- [ ] **Add `scripts/build-mobile-all.sh`**
  - Build web once
  - Build APK and IPA if possible on current machine
  - Output to `dist/release/` with exact names
- [ ] **Update `package.json` scripts**
  - Add `build:mobile:apk`, `build:mobile:ipa`, `build:mobile:all`
- [ ] **Create `dist/release/` directory structure**

### Phase 2: Hub Orchestrator in Changelog FlipFlip+

Create in `/Users/alejandrovenegas/Desktop/Changelog FlipFlip+/scripts/`:

- [ ] **`lib/common.sh`**
  - Logging functions (info, warn, error, success)
  - Get version from package.json (jq/node)
  - Validate versions match between Electron and Capacitor
  - Check required tools
  - Git helpers

- [ ] **`lib/config.sh`**
  - Load config from env or config.env

- [ ] **`config.env.example`**
  - Example configuration

- [ ] **`build-electron.sh`**
  - Wrapper calling Flip-Electron build scripts
  - Collect outputs
  - Normalize names if needed

- [ ] **`build-mobile.sh`**
  - Wrapper calling flipflip-capacitor scripts
  - Collect APK/IPA

- [ ] **`stage-artifacts.sh`**
  - Copy from source outputs to `../dist/releases/<version>/`
  - Ensure exact filenames match website
  - Verify required files exist
  - Copy audio setup if exists

- [ ] **`gen-checksums.sh`**
  - Generate `SHA256SUMS.txt` with `shasum -a 256` (macOS format: `hash  filename`)
  - Place in staged directory

- [ ] **`update-page.sh`**
  - Check if any changes needed so links don't break
  - Verify filenames match PLATFORMS in index.html
  - Ensure downloadBase points correctly to releases/latest/download on this repo
  - Update if necessary
  - Can prepare for commit

- [ ] **`publish-release.sh`**
  - Use `gh` CLI to create/edit release `v<version>` on `flipflip-changelog` repo ONLY
  - Attach all staged files + `SHA256SUMS.txt`
  - Add release notes if provided

- [ ] **`build-all.sh` (MAIN ORCHESTRATOR - WILL BE PUBLISHED)**
  - Interactive menu and CLI options:
    - `--all` - build everything
    - `--desktop` - build all desktop platforms
    - `--mobile` - build APK and IPA
    - `--platform macos|windows|linux|android|ios` - specific platform
    - `--subplatform arm64|x64|x86_64` - granular
    - `--version X.Y.Z` - override version (otherwise read from both, enforce match)
    - `--no-publish` / `--publish` - control publishing
    - `--update-page` - update github page, commit and push all with built files (binaries go to Releases only)
    - `--stage-only` - build and stage without publishing
  - Read versions from both package.json files, abort if different
  - Build in order, stage, generate checksums
  - Optionally update page, commit/push (in changelog repo)
  - Optionally publish to GitHub Releases

- [ ] **`README.md`** in scripts/

### Phase 3: Check Recent Changes (VR/SBS)

Look for recent changes related to VR/SBS in capacitor project:
- Search for VR, SBS, stereoscopic, side-by-side patterns
- Check git log/history
- Look for recent modified files
- Check for any .md files documenting changes
- Update changelog page with changes if found
- Bump versions in both Electron and Capacitor if needed

### Phase 4: Implementation

Execute all changes, test builds where possible without publishing.

## Safety Rules
- NO publishing yet - only build files, make sure things work
- Binaries go to Releases only, never committed to git
- Audio-Setup unchanged
- Versions must match
- Filenames must match exactly
- Only publish to changelog repo releases
