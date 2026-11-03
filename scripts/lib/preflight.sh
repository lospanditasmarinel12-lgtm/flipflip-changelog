#!/usr/bin/env bash
# Pre-publish checker

HUB_DIR="/Users/alejandrovenegas/Desktop/Changelog FlipFlip+"
DESKTOP_DIR="/Users/alejandrovenegas/Desktop/Flip-Electron"
MOBILE_DIR="/Users/alejandrovenegas/Desktop/flipflip-capacitor"
RELEASE_REPO="lospanditasmarinel12-lgtm/flipflip-changelog"

run_preflight_check() {
    draw_header
    echo "PRE-PUBLISH CHECKER"
    echo "══════════════════════════════════════════════════════════════════════════"
    echo ""
    
    local all_pass=true
    local electron_ver=$(node -e "console.log(require('$DESKTOP_DIR/package.json').version)" 2>/dev/null || echo "N/A")
    local capacitor_ver=$(node -e "console.log(require('$MOBILE_DIR/package.json').version)" 2>/dev/null || echo "N/A")
    local version="$electron_ver"
    local stage_dir="$HUB_DIR/dist/releases/$version"
    
    echo "Checking version: $version"
    echo ""
    
    # 1. Versions match
    echo -n "[1/9] Version sync... "
    if [ "$electron_ver" = "$capacitor_ver" ] && [ "$electron_ver" != "N/A" ]; then
        echo "PASS"
    else
        echo "FAIL (Electron: $electron_ver, Capacitor: $capacitor_ver)"
        all_pass=false
    fi
    
    # 2. GitHub CLI
    echo -n "[2/9] GitHub CLI auth... "
    if gh auth status >/dev/null 2>&1; then
        echo "PASS"
    else
        echo "FAIL (run: gh auth login)"
        all_pass=false
    fi
    
    # 3. Staged directory
    echo -n "[3/9] Staged directory exists... "
    if [ -d "$stage_dir" ]; then
        echo "PASS ($stage_dir)"
    else
        echo "FAIL ($stage_dir not found)"
        all_pass=false
    fi
    
    # 4. Required files
    echo -n "[4/9] Expected files present... "
    if [ -d "$stage_dir" ]; then
        local missing=()
        for f in FlipFlip-macOS-arm64.zip FlipFlip-macOS-x64.zip FlipFlip-Windows-x64.zip FlipFlip-Audio-Setup-macOS.zip; do
            [ ! -f "$stage_dir/$f" ] && missing+=("$f")
        done
        # Mobile files are nice to have but not required for all builds
        if [ ${#missing[@]} -eq 0 ]; then
            echo "PASS (core desktop files)"
        else
            echo "WARN (missing: ${missing[*]})"
        fi
    else
        echo "SKIP"
    fi
    
    # 5. SHA256SUMS.txt
    echo -n "[5/9] Checksums file... "
    if [ -f "$stage_dir/SHA256SUMS.txt" ]; then
        echo "PASS"
    else
        echo "FAIL (run: ./scripts/gen-checksums.sh $version)"
        all_pass=false
    fi
    
    # 6. Verify checksums
    echo -n "[6/9] Verify checksums... "
    if [ -f "$stage_dir/SHA256SUMS.txt" ]; then
        cd "$stage_dir" && shasum -a 256 -c SHA256SUMS.txt >/dev/null 2>&1 && echo "PASS" || { echo "FAIL"; all_pass=false; }
    else
        echo "SKIP"
    fi
    
    # 7. Filenames match website
    echo -n "[7/9] Filenames match index.html... "
    if grep -q "FlipFlip-macOS-arm64.zip" "$HUB_DIR/index.html" && grep -q "FlipFlip-Android.apk" "$HUB_DIR/index.html"; then
        echo "PASS"
    else
        echo "WARN"
    fi
    
    # 8. Release status
    echo -n "[8/9] Release v$version status... "
    if gh release view "v$version" --repo "$RELEASE_REPO" >/dev/null 2>&1; then
        echo "EXISTS (will update)"
    else
        echo "NOT CREATED (will create new)"
    fi
    
    # 9. Tools
    echo -n "[9/9] Required tools... "
    local missing_tools=()
    for t in node npm git shasum gh; do
        command -v $t >/dev/null 2>&1 || missing_tools+=($t)
    done
    if [ ${#missing_tools[@]} -eq 0 ]; then
        echo "PASS"
    else
        echo "FAIL (missing: ${missing_tools[*]})"
        all_pass=false
    fi
    
    echo ""
    echo "══════════════════════════════════════════════════════════════════════════"
    if [ "$all_pass" = true ]; then
        echo "STATUS: READY TO PUBLISH ✓"
    else
        echo "STATUS: ISSUES FOUND - Fix before publishing ✗"
    fi
    echo "══════════════════════════════════════════════════════════════════════════"
    
    pause
}
