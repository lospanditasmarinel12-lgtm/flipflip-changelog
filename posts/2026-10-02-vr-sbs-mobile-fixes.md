---
title: FlipFlip+ Mobile — VR/SBS & Tutorial/Caption Fixes (10/02/2026)
date: 2026-10-02
description: SBS/side-by-side VR mode with canvas compositor, mobile tutorial fixes, caption script loading fixes, and native SBS markers.
---

# FlipFlip+ Mobile — VR/SBS & Tutorial/Caption Fixes (10/02/2026)

*Applies to **flipflip-capacitor** (iOS / Android) — v6.1.1.*

## 1. VR/SBS Mode (Side-by-Side)
- **SBS detection**: Files with `sbs` in the filename are detected automatically (also tolerant of optimized outputs). Native transcoder now adds `__sbs` markers for optimized SBS media.
- **Canvas compositor**: New `StereoView` renders SBS media as two eye viewports with a shared `requestAnimationFrame` loop. 2D media is duplicated to both eyes.
- **VR UI**: Transient per-scene VR toggle in player controls. Landscape lock on enter, restored on exit.
- **Mirrored overlays**: Captions, overlays, and watermark are duplicated to both eyes via shared-target mirroring (single timer/audio pipeline).
- **No lens distortion**: Clean split-screen view as designed.

## 2. Mobile Tutorial Fixes
- **Controls no longer block tutorials**: Player controls are non-interactive during tutorials while keeping media tappable.
- **Drawer behavior fixed**: Sidebar tutorial step now properly elevates the drawer.
- **Responsive dialogs**: Tutorial dialogs clamp to viewport width on phones.
- **Platform-aware copy**: Touch-appropriate instructions for source avatars, tagging, and grid mirror.
- **Route handling**: Added support for `libraryplay`/`gridplay` tutorial routes.

## 3. Caption Script Loading (Mobile)
- **Local scripts work**: Library/imported caption scripts now load correctly on mobile via filesystem API.
- **Better error handling**: Added proper error catching and reporting.
- **File picker**: Added support for text/plain MIME types.
- **Empty URL guard**: Prevents fetching invalid placeholder URLs.

## 4. Native Changes (Out of scope for web build)
- Android and iOS transcoder plugins updated to add `__sbs` markers for optimized SBS outputs.
- These require a native rebuild to take effect.
