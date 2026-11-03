#!/usr/bin/env bash
# Update github page if needed to ensure links don't break

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/config.sh"
source "$SCRIPT_DIR/lib/common.sh"

VERSION="$1"
if [ -z "$VERSION" ]; then
    log_error "Usage: $0 <version>"
    exit 1
fi

log_info "Checking if page updates needed..."

cd "$HUB_DIR" || exit 1

# Check that filenames in index.html match expected
# The downloadBase points to releases/latest/download/ which is correct
# Just verify the PLATFORMS array has expected filenames

if grep -q "FlipFlip-macOS-arm64.zip" index.html && \
   grep -q "FlipFlip-Android.apk" index.html && \
   grep -q "FlipFlip-iOS.ipa" index.html; then
    log_success "Page filenames look correct"
else
    log_warn "Some expected filenames not found in index.html"
fi

# Regenerate manifest if needed
if [ -f "make-manifest.mjs" ]; then
    log_info "Regenerating manifest..."
    node make-manifest.mjs || log_warn "Failed to regenerate manifest"
fi

log_success "Page check complete"
