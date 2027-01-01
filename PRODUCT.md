# Product Specification: Scrollable StatusBar

## 1. Overview

**Scrollable StatusBar** is a native macOS menu bar utility that prevents status bar icons from disappearing behind the MacBook camera notch or running out of horizontal space on small screens.

It places a **toggle button** to the left of the menu bar icons in the upper right of the screen. When the user clicks the toggle button, a **floating, horizontally scrollable hidden bar** opens directly below the menu bar and displays hidden status bar icons so the user can view and click them.

- **Display Name:** Scrollable StatusBar
- **Bundle Identifier:** `com.psenger.scrollable-statusbar`
- **Platform:** macOS 26+ (Tahoe), Apple Silicon (`arm64`)
- **Distribution:** Non-sandboxed macOS app (personal use / direct distribution / GitHub release; not Mac App Store)
- **App Type:** Menu-bar-only agent (`LSUIElement = true`, no Dock icon)
- **Project Format:** Xcode project (`.xcodeproj`) using an AppKit shell (`NSStatusItem`, `NSPanel`, Accessibility, ScreenCaptureKit) and SwiftUI views (Settings, setup window, and hidden bar UI)

---

## 2. Problem Statement

On MacBook displays with a camera notch and narrow menu bars, macOS hides or clips excess third-party status bar icons. Users lose quick access to background utilities, VPN toggles, system monitors, and app menus.

Existing tools require either constant background screen recording or inline menu bar expansion that still runs out of space near the notch.

---

## 3. Product Goals

1. **Notch-Safe Access:** Keep every hidden status bar icon reachable inside a floating, horizontally scrollable bar below the menu bar.
2. **Simple Organization:** Group icons into two clear sections (**Visible** and **Hidden**).
3. **Low Overhead & Privacy:** Capture icon images only on demand when the hidden bar opens. Fall back to each app's main icon when Screen Recording permission is disabled.
4. **Native Behavior:** Support both left-click and right-click on hidden icons by forwarding Accessibility actions first.
5. **Minimal Setup:** Guide users through Accessibility (required) and Screen Recording (optional) permissions on first launch.

---

## 4. MVP Scope (v1)

### 4.1 Menu Bar Toggle Button & Divider
- Display a single **toggle button** in the menu bar with an SF Symbol arrow (for example `chevron.left`).
- Rotate or highlight the arrow when the **hidden bar** is open.
- Provide a menu bar divider so users can move icons with `Command + drag`.

### 4.2 Two-Group Icon Organization
- Support two groups: **Visible** and **Hidden**.
- Allow users to move icons between groups in two ways:
  1. `Command + drag` icons across the divider in the menu bar.
  2. Drag and drop items between **Visible** and **Hidden** lists inside the **Settings window**.
- Persist item order and group assignments across restarts and reboots.

### 4.3 Floating Scrollable Hidden Bar
- Open directly beneath the menu bar, right-aligned to the **toggle button** and clamped inside the screen edges.
- Support smooth horizontal scrolling with:
  - Trackpad two-finger swipe
  - Mouse wheel
  - Left/right arrow buttons when items overflow the bar width
- Dismiss automatically when the user:
  - Clicks outside the bar
  - Presses `Esc`
  - Clicks the **toggle button** again
  - Clicks an icon inside the bar

### 4.4 MacBook Notch & Multi-Monitor Support
- Open the **hidden bar** on the exact monitor where the user clicked the **toggle button**.
- Use `NSScreen` safe area geometry (`auxiliaryTopLeftArea` and `auxiliaryTopRightArea`) to detect icons blocked by the camera notch or pushed off-screen.

### 4.5 Icon Capture & Privacy Fallback
- **With Screen Recording permission:** Capture live icon snapshots **on demand** when the user opens the **hidden bar**, avoiding continuous background capture to save battery and minimize macOS's purple recording indicator dot.
- **Without Screen Recording permission:** Fall back cleanly to displaying each owning app's standard icon.

### 4.6 Clicking Hidden Icons
- Support both **left-click** and **right-click** inside the **hidden bar**.
- Use macOS Accessibility APIs (`AXPress` / `AXShowMenu`) first to open the owning app's real menu or trigger its action.
- Provide a documented fallback click strategy for third-party apps that ignore standard Accessibility actions.

### 4.7 First-Launch Setup & Settings Window
- Show a compact **setup window** on first launch (or when required permissions are missing) with live status indicators and direct System Settings links for:
  - **Accessibility** (required to list and click icons)
  - **Screen Recording** (optional for live icon snapshots)
- Provide a **Settings window** with:
  - Visible vs. Hidden icon management (drag-and-drop)
  - Start at Login toggle using `SMAppService.mainApp`
  - Permission status overview
- Persist all settings and icon ordering in `UserDefaults` using JSON-encoded `Codable` structs.

---

## 5. Future Roadmap (v2+)

Inspired by macOS menu bar managers (including Bartender 5 & 6), these features are intentionally deferred until after the MVP is complete:

- **Global Hotkeys** — keyboard shortcuts to toggle the hidden bar
- **Auto-Hide Timer** — automatically close the bar after inactivity
- **Quick Reveal Gestures** — reveal on hover, scroll, or swipe over the menu bar
- **Quick Search / Command Bar** — keyboard popup to search and trigger any menu bar item
- **Item Groups** — bundle multiple icons under one dropdown icon
- **Triggers & Presets** — auto-show items based on battery state, Wi-Fi network, VPN, or active microphone
- **Menu Bar Styling / Liquid Glass** — tints, borders, rounded pills, custom spacing, and macOS 26 Liquid Glass styling

### Out of Scope
- Custom programmable menu bar widgets
- Multi-language localization
- Clipboard history integration
- Mac App Store sandboxed distribution

---

## 6. Architecture & Technical Decisions

| Area | Decision |
|---|---|
| UI & Shell | AppKit (`NSStatusItem`, `NSPanel`) + SwiftUI (Settings, setup window, hidden bar content) |
| Item Inspection & Clicks | Accessibility API (`AXPress`, `AXShowMenu`) with fallback click handling |
| Icon Snapshots | ScreenCaptureKit (on demand when bar opens) + app icon fallback |
| Notch & Screen Math | `NSScreen` safe area (`auxiliaryTopLeftArea`, `auxiliaryTopRightArea`) |
| Persistence | `UserDefaults` with JSON-encoded `Codable` structs |
| Start at Login | `SMAppService.mainApp` |
| Minimum OS | macOS 26+ (Tahoe) |
| Workflow | AI-SDLC with OpenSpec 2.5.0 (`spec-driven` schema) |

---

## 7. Testing & Verification Strategy

- **Automated Unit Tests (`XCTest` / Swift Testing):**
  - Icon ordering, section classification (`Visible` vs. `Hidden`), and duplicate/missing app handling
  - `Codable` persistence round-trips via `UserDefaults`
  - Notch/safe-area overflow calculation and horizontal scroll bounds math
  - Bar frame anchoring and screen-edge clamping across single and multi-monitor rectangles
- **Manual Verification Checklist:**
  - First-launch permission setup flow (Accessibility & Screen Recording prompts and System Settings links)
  - `Command + drag` divider placement in the menu bar
  - Left-click and right-click forwarding to real third-party status bar apps
  - On-demand capture behavior and app-icon fallback when Screen Recording is disabled
  - Opening and dismissing the hidden bar on both a notched MacBook display and an external monitor
  - Start at Login registration and persistence across logout/reboot

---

## 8. Development Workflow (OpenSpec 2.5.0)

This repository uses **OpenSpec 2.5.0** with the `spec-driven` workflow (`proposal → specs → design → tasks`).

- All OpenSpec configuration and skills live inside this repository (`--scope project --tools antigravity-cli --profile core`).
- `PRODUCT.md` is the high-level product source of truth.
- New capabilities and MVP implementation slices are proposed, specified, designed, implemented, and archived through OpenSpec changes.
