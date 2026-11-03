#!/usr/bin/env bash
# Menu UI helpers

HUB_DIR="/Users/alejandrovenegas/Desktop/Changelog FlipFlip+"
DESKTOP_DIR="/Users/alejandrovenegas/Desktop/Flip-Electron"
MOBILE_DIR="/Users/alejandrovenegas/Desktop/flipflip-capacitor"

draw_header() {
    clear
    echo "╔══════════════════════════════════════════════════════════════════════════╗"
    echo "║                        FLIPFLIP BUILD MANAGER                             ║"
    echo "╚══════════════════════════════════════════════════════════════════════════╝"
    echo ""
}

show_status() {
    local electron_ver=$(node -e "console.log(require('$DESKTOP_DIR/package.json').version)" 2>/dev/null || echo "N/A")
    local capacitor_ver=$(node -e "console.log(require('$MOBILE_DIR/package.json').version)" 2>/dev/null || echo "N/A")
    local match="✗"
    [ "$electron_ver" = "$capacitor_ver" ] && match="✓"
    
    echo "HUB: $(basename $HUB_DIR) | Repo: lospanditasmarinel12-lgtm/flipflip-changelog"
    echo "Version: $electron_ver | Electron: $electron_ver | Capacitor: $capacitor_ver | MATCH: $match"
    
    # Check staged
    if [ -d "$HUB_DIR/dist/releases/$electron_ver" ]; then
        local count=$(ls -1 "$HUB_DIR/dist/releases/$electron_ver" 2>/dev/null | wc -l | tr -d ' ')
        echo "Staged: dist/releases/$electron_ver/ ($count files)"
    else
        echo "Staged: None"
    fi
    
    # Check gh auth
    if gh auth status >/dev/null 2>&1; then
        echo "gh auth: OK"
    else
        echo "gh auth: NOT AUTHENTICATED"
    fi
    echo ""
}

pause() {
    echo ""
    read -rp "Press ENTER to continue..." _
}
