#!/usr/bin/env bash
# Common helpers for FlipFlip build orchestrator - use absolute paths

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Get version from package.json
get_version_from_package() {
    local pkg="$1"
    if [ ! -f "$pkg" ]; then
        log_error "package.json not found: $pkg"
        return 1
    fi
    node -e "console.log(require('$pkg').version)" 2>/dev/null || {
        log_error "Failed to read version from $pkg"
        return 1
    }
}

# Validate versions match
validate_versions() {
    local electron_ver="$1"
    local capacitor_ver="$2"
    if [ "$electron_ver" != "$capacitor_ver" ]; then
        log_error "Version mismatch!"
        log_error "  Flip-Electron: $electron_ver"
        log_error "  flipflip-capacitor: $capacitor_ver"
        log_error "Both projects MUST share the same version."
        return 1
    fi
    log_success "Versions match: $electron_ver"
    return 0
}

# Check if required tools exist
check_tools() {
    local missing=()
    command -v node >/dev/null 2>&1 || missing+=("node")
    command -v npm >/dev/null 2>&1 || missing+=("npm")
    command -v git >/dev/null 2>&1 || missing+=("git")
    command -v shasum >/dev/null 2>&1 || missing+=("shasum")
    command -v gh >/dev/null 2>&1 || missing+=("gh")
    
    if [ ${#missing[@]} -gt 0 ]; then
        log_error "Missing required tools: ${missing[*]}"
        return 1
    fi
    return 0
}

# Check gh auth
check_gh_auth() {
    if ! gh auth status >/dev/null 2>&1; then
        log_error "GitHub CLI not authenticated. Run 'gh auth login' first."
        return 1
    fi
    return 0
}
