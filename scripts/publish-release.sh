#!/usr/bin/env bash
# Publish release to GitHub Releases on changelog repo ONLY

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/config.sh"
source "$SCRIPT_DIR/lib/common.sh"

VERSION="$1"
if [ -z "$VERSION" ]; then
    log_error "Usage: $0 <version>"
    exit 1
fi

STAGE_PATH="$STAGE_DIR/$VERSION"
if [ ! -d "$STAGE_PATH" ]; then
    log_error "Stage directory not found: $STAGE_PATH"
    exit 1
fi

check_gh_auth || exit 1

TAG="v$VERSION"
log_info "Publishing release $TAG to $RELEASE_REPO"

cd "$STAGE_PATH" || exit 1

# Check if release exists
if gh release view "$TAG" --repo "$RELEASE_REPO" >/dev/null 2>&1; then
    log_warn "Release $TAG already exists. Uploading assets..."
    # Upload all files
    for f in *; do
        [ -f "$f" ] && gh release upload "$TAG" "$f" --repo "$RELEASE_REPO" --clobber || true
    done
else
    log_info "Creating new release $TAG..."
    # Create release with all files
    gh release create "$TAG" * --repo "$RELEASE_REPO" --title "FlipFlip $VERSION" --notes "FlipFlip $VERSION release. See changelog for details." || exit 1
fi

log_success "Release published: https://github.com/$RELEASE_REPO/releases/tag/$TAG"
