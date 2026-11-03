#!/usr/bin/env bash
# FlipFlip Build Manager CLI

HUB_DIR="/Users/alejandrovenegas/Desktop/Changelog FlipFlip+"
cd "$HUB_DIR" || exit 1

# Source libraries
source "$HUB_DIR/scripts/lib/menu-ui.sh"
source "$HUB_DIR/scripts/lib/preflight.sh"
source "$HUB_DIR/scripts/lib/menu-core.sh"

# Main menu
while true; do
    draw_header
    show_status
    echo "MAIN MENU"
    echo "══════════════════════════════════════════════════════════════════════════"
    echo ""
    echo "[1] BUILD ALL  (Desktop + Mobile APK/IPA)"
    echo "[2] BUILD BY PROJECT"
    echo "[3] BUILD BY PLATFORM"
    echo "[4] STAGE EXISTING BUILDS"
    echo "[5] REGENERATE CHECKSUMS"
    echo "[6] VIEW STAGED ARTIFACTS"
    echo "[7] PRE-PUBLISH CHECKER"
    echo "[8] PUBLISH TO GITHUB RELEASES (Changelog Repo ONLY)"
    echo "[9] UPDATE PAGE + COMMIT/PUSH (optional)"
    echo "[0] EXIT"
    echo ""
    read -p "Select option: " choice
    case $choice in
        1) action_build_all ;;
        2) action_build_project ;;
        3) action_build_platform ;;
        4) action_stage_existing ;;
        5) action_regen_checksums ;;
        6) action_view_staged ;;
        7) run_preflight_check ;;
        8) action_publish ;;
        9) action_update_page ;;
        0) echo "Goodbye!"; exit 0 ;;
        *) echo "Invalid option"; sleep 1 ;;
    esac
done
