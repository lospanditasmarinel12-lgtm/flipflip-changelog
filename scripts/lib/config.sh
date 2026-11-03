#!/usr/bin/env bash
# Config for FlipFlip build orchestrator
# Use different variable names to avoid conflicts

FLIPFLOP_HUB_DIR="/Users/alejandrovenegas/Desktop/Changelog FlipFlip+"
FLIPFLOP_DESKTOP_DIR="/Users/alejandrovenegas/Desktop/Flip-Electron"
FLIPFLOP_MOBILE_DIR="/Users/alejandrovenegas/Desktop/flipflip-capacitor"
FLIPFLOP_SCRIPTS_DIR="$FLIPFLOP_HUB_DIR/scripts"

FLIPFLOP_ELECTRON_PKG="$FLIPFLOP_DESKTOP_DIR/package.json"
FLIPFLOP_CAPACITOR_PKG="$FLIPFLOP_MOBILE_DIR/package.json"

# GitHub repo for releases (changelog repo)
FLIPFLOP_RELEASE_REPO="lospanditasmarinel12-lgtm/flipflip-changelog"

# Staging directory
FLIPFLOP_STAGE_DIR="$FLIPFLOP_HUB_DIR/dist/releases"
