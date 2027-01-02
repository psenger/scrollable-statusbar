<div align="center">

![Scrollable StatusBar banner](./docs/assets/scrollable-statusbar-banner.svg)

# Scrollable StatusBar

**A macOS menu bar utility that reveals hidden status bar icons in a scrollable floating bar below the notch.**

![Platform](https://img.shields.io/badge/platform-macOS%2026%2B%20(arm64)-000000?style=flat-square)
![Swift](https://img.shields.io/badge/Swift-6-F05138?style=flat-square)
![OpenSpec](https://img.shields.io/badge/OpenSpec-2.5.0-blue?style=flat-square)
![Status](https://img.shields.io/badge/status-on%20hold%20(WIP)-orange?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-green?style=flat-square)

[Features](#features-mvp) • [Requirements](#requirements) • [Development workflow](#development-workflow) • [Project layout](#project-layout) • [Roadmap](#roadmap)

</div>

---

> [!WARNING]
> **On hold / Work in progress — not ready for use.** This repository is an early, unfinished prototype and development is currently paused. It is not recommended for daily use and is not actively maintained right now.

On MacBook displays with a camera notch, macOS clips or hides excess status bar icons. Scrollable StatusBar places a toggle button in the upper-right menu bar that opens a floating, horizontally scrollable bar directly beneath it—keeping every hidden icon visible and clickable without relying on constant background screen recording.

## Status

**On hold (early prototype / not ready for use).** The macOS Xcode project (`ScrollableStatusBar.xcodeproj`) is an incomplete work-in-progress menu-bar-only Swift 6 agent (`LSUIElement = true`). Development is paused and the app is not recommended for everyday use. See [PRODUCT.md](./PRODUCT.md) for the original MVP scope and [openspec/changes/](./openspec/changes/) for OpenSpec changes.

## Features (MVP)

![Components showcase](./docs/assets/components-showcase.svg)

- **Toggle button and divider** — sit in the upper-right menu bar; the arrow flips when the hidden bar is open.
- **Two icon groups** — organize icons into **Visible** and **Hidden** via `Command + drag` in the menu bar or drag-and-drop inside Settings.
- **Floating scrollable bar** — opens below the toggle button, aligns to the right edge, and scrolls horizontally via trackpad swipe, mouse wheel, or arrow buttons.
- **Notch and multi-monitor support** — opens on the display where you clicked the toggle button and reads `NSScreen` safe area geometry.
- **On-demand icon capture** — captures live icon snapshots only when you open the hidden bar; falls back to each app's main icon when Screen Recording permission is disabled.
- **Left-click and right-click forwarding** — triggers the owning app's menu or action through macOS Accessibility APIs (`AXPress`, `AXShowMenu`), with a backup click path for apps that ignore them.
- **Guided setup and persistence** — checks Accessibility and Screen Recording permissions on first launch, saves icon order in `UserDefaults`, and supports Launch at Login via `SMAppService`.

See [PRODUCT.md](./PRODUCT.md) for the full specification and testing plan.

## Requirements

- **OS:** macOS 26+ (Tahoe; tested on macOS 27.3.1 `26C91`)
- **Architecture:** Apple Silicon (`arm64`)
- **Distribution:** Non-sandboxed macOS app (direct distribution, not Mac App Store)
- **Permissions:**
  - **Accessibility** (required) — list and click other apps' status bar items
  - **Screen Recording** (optional) — capture live icon images when the hidden bar opens

## Known Platform Constraint: macOS 27 Overflow Chevron (`»`)

On macOS 27 (`26C91`), the unified menu bar is rendered by `com.apple.MenuBarAgent`, which automatically shows a native double-chevron overflow button (`»`, `AXIdentifier: menu-bar-overflow-indicator`) when status bar items run out of horizontal space.

- **No supported off-switch exists:** `MenuBarAgent` exposes no `defaults` key to hide `menu-bar-overflow-indicator` independently, and disabling `MenuBarAgent` / `MenuBarQFA` breaks the menu bar.
- **Workaround:** Keep the number and width of visible menu bar items small enough that they fit without overflowing. Scrollable StatusBar uses only its toggle and divider items in the menu bar and moves hidden items into a floating, scrollable panel.
- **Full investigation & decision:** See [ADR-0001: Handling the macOS 27 `MenuBarAgent` Native Overflow Chevron](./docs/adr/0001-macos-27-menubar-agent-overflow.md).

## Development workflow

This project uses [OpenSpec 2.5.0](https://github.com/Fission-AI/OpenSpec) with the `spec-driven` workflow (`proposal → specs → design → tasks`).

```bash
# Verify the OpenSpec project setup
openspec doctor

# List active specs and changes
openspec list
```

Create a new change proposal in your agent session with `/openspec-propose`. Project-local OpenSpec configuration lives in [openspec/config.yaml](./openspec/config.yaml).

## Project layout

```text
.
├── PRODUCT.md           # Product specification, MVP scope, and v2 roadmap
├── README.md            # Project overview and workflow guide
├── docs/adr/            # Architecture Decision Records (incl. ADR-0001)
├── openspec/            # OpenSpec 2.5.0 configuration, specs, and changes
│   └── config.yaml
├── .agents/             # Project-local OpenSpec skills for Antigravity CLI
└── .gitignore           # macOS and Xcode ignore rules
```

## Roadmap

Planned v2+ capabilities include global hotkeys, auto-hide timers, hover/scroll reveal gestures, quick search, item groups, context triggers, and macOS 26 Liquid Glass styling. Details are tracked in [PRODUCT.md](./PRODUCT.md#5-future-roadmap-v2).

## License

MIT — see [LICENSE](./LICENSE).

---

<div align="center">

**Keep every MacBook menu bar icon one click away.**

[Product Specification](./PRODUCT.md) • [OpenSpec Config](./openspec/config.yaml)

</div>
