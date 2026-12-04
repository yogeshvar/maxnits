# Product

<!-- impeccable:product-schema 1 -->

## Platform

web (the marketing site in `docs/`); the product itself is a native macOS menu bar app.

## Stack

Static HTML/CSS/JS in `docs/`, no build step, deployed on Vercel (Root Directory `docs`), the same setup as the sibling Pullshelf site.

## Users

MacBook Pro owners with a Liquid Retina XDR display, most of them not technical, who find the screen too dim in bright rooms, by a window or outdoors and want it brighter. Developers who live in the terminal are a secondary audience, served by Homebrew and the `maxnits` command.

## Product Purpose

MaxNits unlocks the brightness headroom XDR displays already have: up to ~1000 nits for everyday (SDR) use instead of macOS's 600-nit cap. Success: a visitor understands what it does in seconds, trusts that it is safe, and installs it with one command or a download.

## Positioning

Free, open source (MIT), no telemetry, no account, no purchase. It uses public macOS APIs only (EDR activation plus a multiply-composited overlay); quitting it returns the display to normal instantly. Battery Guard is on by default: the boost is capped on battery and paused when the battery is low or in Low Power Mode. Competitors are not named; the technique's origin (BrightIntosh) is credited.

## Operating Context

Lives in the menu bar (sun icon: toggle, slider with live percentage, Battery Guard, Launch at Login, HUD, hide icon). A center-screen HUD shows level changes. The `maxnits` command controls the running app (`on`, `off`, `set 70`, `up`, `down`, `status`, `guard on|off`, `icon show|hide`, `quit`, `enable-login`). Installed with `brew install --cask yogeshvar/tap/maxnits` or a zip from GitHub Releases.

## Capabilities and Constraints

- macOS 13 Ventura or later, universal (Apple Silicon and Intel). Best on MacBook Pro 14"/16" (M1 Pro/Max or later) and Pro Display XDR; reduced effect on some other EDR displays (recent MacBook Airs report ~2x headroom).
- Ad-hoc signed, not notarized: the first launch needs "Open Anyway" (macOS 15+), right-click → Open (13–14), or `xattr -dr com.apple.quarantine`.
- Caveats to state honestly: more brightness means more battery use and heat; macOS auto-brightness and thermal limits still apply; HDR content has less headroom while boosted.
- Versions: 0.1.0 (CLI daemon, July 2026), 0.2.0 (menu bar app, Battery Guard, icon, cask, December 2026).

## Brand Commitments

Name "MaxNits". App icon: a warm sun on a dark rounded square (`Resources/AppIcon.icns`, source `scripts/make-icon.swift`). Plain, friendly, honest voice; no hype numbers beyond the real ~1000 nits / 600 nits.

## Evidence on Hand

README, source, the app icon. No screenshots or videos of the running app yet, no testimonials, no download counts, no press: do not fabricate any.

## Product Principles

1. Honest about what it does and costs (battery, heat, unsigned app).
2. Safe by construction: public APIs, instant revert, Battery Guard on by default.
3. One click for most people, one command for the rest.
4. Free means free: no upsell, no tracking.
