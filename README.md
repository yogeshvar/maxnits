<p align="center"><img src="docs/assets/icon.png" width="128" alt="MaxNits icon"></p>

# MaxNits

**Free, open-source menu bar app that unlocks the full brightness of your MacBook Pro's XDR display**: up to ~1000 nits for everyday (SDR) use instead of Apple's default 600-nit cap. Battery Guard keeps it from eating your battery, and a `maxnits` command controls it from the terminal.

No purchases, no subscriptions, no telemetry. MIT licensed. Website: **[maxnits.vercel.app](https://maxnits.vercel.app)**

```sh
brew install --cask yogeshvar/tap/maxnits
```

## Features

- **☀️ Menu bar control**: a sun icon with a Boost toggle (⌘B) and a slider with a live percentage.
- **🔋 Battery Guard** (on by default): caps the boost on battery (50% by default), pauses it when the battery drops below 20% or Low Power Mode is on, and brings your level back when you plug in. All adjustable from the menu.
- **✨ Center-screen HUD**: a native-feeling bezel shows the level when it changes (can be turned off).
- **⌨️ `maxnits` CLI**: `maxnits on`, `maxnits set 70`, `maxnits status`… talks to the running app, so the menu and the terminal always agree.
- **🚀 Launch at Login**, and settings that persist across restarts.
- Universal app (Apple Silicon and Intel), macOS 13 Ventura or later.

## How it works

MaxNits uses only public macOS APIs — no gamma-table hacks, which modern macOS silently clamps to normal SDR range anyway.

1. **EDR activation** — a 1×1 pixel invisible overlay window renders a pixel brighter than SDR white using Metal (`CAMetalLayer` with `wantsExtendedDynamicRangeContent`). This makes macOS switch the display into Extended Dynamic Range mode, unlocking brightness headroom above the SDR ceiling.
2. **Multiply-compositing boost** — a second, fullscreen, click-through overlay window renders a constant color above 1.0 with its layer's `compositingFilter` set to `"multiply"`. The WindowServer scales everything beneath it by that value before it reaches the (now EDR-enabled) display, up to the panel's real headroom.

Both overlays are just windows owned by a small background daemon process — quitting it (`maxnits quit`) or a crash instantly removes them and returns the display to normal.

## Requirements

- Best on a Liquid Retina XDR display: MacBook Pro 14"/16" (M1 Pro/Max or later), Pro Display XDR, or other EDR-capable displays.
- Works with reduced effect on some non-XDR Macs too (recent MacBook Airs report ~2× EDR headroom).
- macOS 13 Ventura or later.

## Install

### Homebrew (recommended)

```sh
brew install --cask yogeshvar/tap/maxnits
```

This installs `MaxNits.app` into `/Applications` and the `maxnits` command. Upgrading from the old `maxnits` formula: `brew uninstall maxnits`, then run the command above.

### Download

Get `MaxNits-<version>.zip` from the [latest release](https://github.com/yogeshvar/maxnits/releases/latest), unzip it and move `MaxNits.app` to Applications.

**First launch:** MaxNits is ad-hoc signed and not notarized by Apple (there's no paid developer account behind it), so macOS blocks the first launch. On macOS 15 and later, try to open it once, then go to System Settings → Privacy & Security and click **Open Anyway**. On macOS 13–14, right-click MaxNits.app and choose **Open**. Or run:

```sh
xattr -dr com.apple.quarantine /Applications/MaxNits.app
```

### From source

Requires the Xcode Command Line Tools:

```sh
git clone https://github.com/yogeshvar/maxnits.git
cd maxnits
make run        # builds dist/MaxNits.app and opens it
make install    # also symlinks `maxnits` into $HOME/.local/bin (PREFIX=/usr/local for system-wide)
```

## Usage

Open MaxNits and click the sun in the menu bar. Everything is in that menu: the Boost toggle and slider, Battery Guard and its limits, Launch at Login, the HUD and hiding the icon.

The `maxnits` command controls the same app, starting it if it isn't running:

```sh
maxnits on               # turn the boost on
maxnits off              # turn the boost off
maxnits set 70           # set the boost level (0-100)
maxnits up [amount]      # increase the boost (default 10%), turning it on if it was off
maxnits down [amount]    # decrease the boost (default 10%)
maxnits status           # level, display headroom and Battery Guard state
maxnits guard on|off     # Battery Guard
maxnits icon show|hide   # show or hide the menu bar icon
maxnits quit             # quit MaxNits
maxnits enable-login     # start MaxNits automatically at login
maxnits disable-login
```

Diagnostics, no running app needed:

```sh
maxnits --status   # print raw EDR headroom per display
maxnits --test     # 6-second boost self-test
```

Hid the menu bar icon? Open MaxNits again (Spotlight, Launchpad) or run `maxnits icon show`.

## Caveats

- **Battery & heat**: 1000 nits draws significantly more power than 600. Battery Guard limits this on battery; turn it off with `maxnits guard off` if you'd rather not.
- **Auto-brightness**: macOS may still dim the display based on ambient light or thermal pressure; MaxNits works on top of whatever the OS allows at that moment.
- **HDR content**: while boosted, true HDR content has less headroom left to stand out.
- After `maxnits quit` or `maxnits off`, the reported EDR headroom (`maxnits --status`) takes a few seconds to visibly decay back to baseline — that's normal WindowServer behavior, not a leak.

## Credits

The EDR + multiply-overlay technique was pioneered by apps like [BrightIntosh](https://github.com/niklasr22/BrightIntosh) (GPL) and used in [FullBright](https://fullbright.app) and [BetterDisplay](https://github.com/waydabber/BetterDisplay)'s "Software Metal Upscaling" mode. MaxNits is an independent, from-scratch MIT-licensed implementation of the same idea.

## License

[MIT](LICENSE)
