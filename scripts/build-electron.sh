#!/usr/bin/env bash
# Build Flip-Electron wrapper

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/config.sh"
source "$SCRIPT_DIR/lib/common.sh"

PLATFORM="$1"  # all, macos, windows, linux, or specific
SUBPLATFORM="$2"  # arm64, x64, etc.

log_info "Building Flip-Electron..."

cd "$DESKTOP_DIR" || exit 1

# Make sure dependencies are installed
if [ ! -d "node_modules" ]; then
    log_info "Installing dependencies..."
    npm ci || exit 1
fi

# Build based on platform
case "$PLATFORM" in
    all)
        log_info "Building all desktop platforms..."
        if [ -f "scripts/build-desktop.sh" ]; then
            bash scripts/build-desktop.sh --all || exit 1
        else
            # Fallback to make
            make app || exit 1
        fi
        ;;
    macos|mac)
        log_info "Building macOS..."
        if [ -f "scripts/build-desktop.sh" ]; then
            bash scripts/build-desktop.sh --macos "$SUBPLATFORM" || exit 1
        elif [ -f "scripts/build-mac.sh" ]; then
            bash scripts/build-mac.sh || exit 1
        else
            make app || exit 1
        fi
        ;;
    windows|win)
        log_info "Building Windows..."
        if [ -f "scripts/build-desktop.sh" ]; then
            bash scripts/build-desktop.sh --windows "$SUBPLATFORM" || exit 1
        else
            log_warn "Windows build may need to be run on Windows or with appropriate setup"
            make app || exit 1
        fi
        ;;
    linux)
        log_info "Building Linux..."
        if [ -f "scripts/build-desktop.sh" ]; then
            bash scripts/build-desktop.sh --linux "$SUBPLATFORM" || exit 1
        else
            make app || exit 1
        fi
        ;;
    *)
        log_info "Building with default (make app)..."
        make app || exit 1
        ;;
esac

log_success "Flip-Electron build complete"
