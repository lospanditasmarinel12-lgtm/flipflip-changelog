#!/usr/bin/env bash
# Menu core logic

HUB_DIR="/Users/alejandrovenegas/Desktop/Changelog FlipFlip+"
DESKTOP_DIR="/Users/alejandrovenegas/Desktop/Flip-Electron"
MOBILE_DIR="/Users/alejandrovenegas/Desktop/flipflip-capacitor"
RELEASE_REPO="lospanditasmarinel12-lgtm/flipflip-changelog"

action_build_all() {
    draw_header
    echo "BUILD ALL (Desktop + Mobile APK/IPA)"
    echo "══════════════════════════════════════════════════════════════════════════"
    echo ""
    echo "This will build everything from scratch (no publish)."
    echo ""
    read -p "Continue? [y/N]: " confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        bash "$HUB_DIR/scripts/build-all.sh" --all --no-publish
    fi
    pause
}

action_build_project() {
    while true; do
        draw_header
        echo "BUILD BY PROJECT"
        echo "══════════════════════════════════════════════════════════════════════════"
        echo ""
        echo "[1] Flip-Electron (Desktop)"
        echo "[2] flipflip-capacitor (Mobile - APK + IPA only)"
        echo "[0] Back to Main Menu"
        echo ""
        read -p "Select: " choice
        case $choice in
            1)
                draw_header
                echo "Flip-Electron Build"
                echo "══════════════════════════════════════════════════════════════════════════"
                echo ""
                echo "[1] All platforms"
                echo "[2] macOS only"
                echo "[3] Windows only"
                echo "[4] Linux only"
                echo "[0] Back"
                echo ""
                read -p "Select: " c2
                case $c2 in
                    1) bash "$HUB_DIR/scripts/build-electron.sh" all ;;
                    2) bash "$HUB_DIR/scripts/build-electron.sh" macos ;;
                    3) bash "$HUB_DIR/scripts/build-electron.sh" windows ;;
                    4) bash "$HUB_DIR/scripts/build-electron.sh" linux ;;
                    0) continue ;;
                esac
                pause
                ;;
            2)
                draw_header
                echo "flipflip-capacitor Build (APK + IPA only)"
                echo "══════════════════════════════════════════════════════════════════════════"
                echo ""
                echo "[1] Both (APK + IPA)"
                echo "[2] Android APK only"
                echo "[3] iOS IPA only"
                echo "[0] Back"
                echo ""
                read -p "Select: " c2
                case $c2 in
                    1) bash "$HUB_DIR/scripts/build-mobile.sh" all ;;
                    2) bash "$HUB_DIR/scripts/build-mobile.sh" android ;;
                    3) bash "$HUB_DIR/scripts/build-mobile.sh" ios ;;
                    0) continue ;;
                esac
                pause
                ;;
            0) break ;;
        esac
    done
}

action_build_platform() {
    while true; do
        draw_header
        echo "BUILD BY PLATFORM"
        echo "══════════════════════════════════════════════════════════════════════════"
        echo ""
        echo "[1] macOS (arm64 / x64)"
        echo "[2] Windows (x64)"
        echo "[3] Linux (x86_64)"
        echo "[4] Android (APK)"
        echo "[5] iOS (IPA)"
        echo "[0] Back to Main Menu"
        echo ""
        read -p "Select: " choice
        case $choice in
            1) bash "$HUB_DIR/scripts/build-electron.sh" macos ;;
            2) bash "$HUB_DIR/scripts/build-electron.sh" windows ;;
            3) bash "$HUB_DIR/scripts/build-electron.sh" linux ;;
            4) bash "$HUB_DIR/scripts/build-mobile.sh" android ;;
            5) bash "$HUB_DIR/scripts/build-mobile.sh" ios ;;
            0) break ;;
        esac
        pause
    done
}

action_stage_existing() {
    draw_header
    echo "STAGE EXISTING BUILDS"
    echo "══════════════════════════════════════════════════════════════════════════"
    echo ""
    local electron_ver=$(node -e "console.log(require('$DESKTOP_DIR/package.json').version)")
    echo "Version: $electron_ver"
    echo ""
    read -p "Stage existing builds? [y/N]: " confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        bash "$HUB_DIR/scripts/stage-artifacts.sh" "$electron_ver"
    fi
    pause
}

action_regen_checksums() {
    draw_header
    echo "REGENERATE CHECKSUMS"
    echo "══════════════════════════════════════════════════════════════════════════"
    echo ""
    local electron_ver=$(node -e "console.log(require('$DESKTOP_DIR/package.json').version)")
    echo "Version: $electron_ver"
    echo ""
    read -p "Regenerate checksums? [y/N]: " confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        bash "$HUB_DIR/scripts/gen-checksums.sh" "$electron_ver"
    fi
    pause
}

action_view_staged() {
    draw_header
    echo "VIEW STAGED ARTIFACTS"
    echo "══════════════════════════════════════════════════════════════════════════"
    echo ""
    local electron_ver=$(node -e "console.log(require('$DESKTOP_DIR/package.json').version)")
    local stage_dir="$HUB_DIR/dist/releases/$electron_ver"
    if [ -d "$stage_dir" ]; then
        echo "Location: $stage_dir"
        echo ""
        ls -lh "$stage_dir"
        echo ""
        if [ -f "$stage_dir/SHA256SUMS.txt" ]; then
            echo "── SHA256SUMS.txt ──"
            cat "$stage_dir/SHA256SUMS.txt"
        fi
    else
        echo "No staged artifacts for v$electron_ver"
    fi
    pause
}

action_publish() {
    draw_header
    echo "PUBLISH TO GITHUB RELEASES"
    echo "══════════════════════════════════════════════════════════════════════════"
    echo ""
    echo "WARNING: This will publish to GitHub Releases on"
    echo "         lospanditasmarinel12-lgtm/flipflip-changelog ONLY"
    echo "         Binaries will NOT be committed to git"
    echo ""
    local electron_ver=$(node -e "console.log(require('$DESKTOP_DIR/package.json').version)")
    echo "Version: v$electron_ver"
    echo ""
    read -p "Run pre-publish checker first? [Y/n]: " run_check
    if [[ ! "$run_check" =~ ^[Nn]$ ]]; then
        run_preflight_check
    fi
    echo ""
    echo "Type 'PUBLISH' to confirm uploading to GitHub Releases:"
    read -p "> " confirm
    if [ "$confirm" = "PUBLISH" ]; then
        bash "$HUB_DIR/scripts/publish-release.sh" "$electron_ver"
    else
        echo "Cancelled."
    fi
    pause
}

action_update_page() {
    draw_header
    echo "UPDATE PAGE + COMMIT/PUSH"
    echo "══════════════════════════════════════════════════════════════════════════"
    echo ""
    echo "This will update the changelog page if needed and commit/push in the hub repo."
    echo "Binaries go to Releases only (not committed)."
    echo ""
    local electron_ver=$(node -e "console.log(require('$DESKTOP_DIR/package.json').version)")
    echo "Version: $electron_ver"
    echo ""
    read -p "Continue? [y/N]: " confirm
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        bash "$HUB_DIR/scripts/update-page.sh" "$electron_ver"
        cd "$HUB_DIR"
        git add -A
        git commit -m "Release $electron_ver - update page and metadata" || echo "Nothing to commit"
        git push || echo "Push failed"
    fi
    pause
}
