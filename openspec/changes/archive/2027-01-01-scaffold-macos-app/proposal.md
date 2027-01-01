# Proposal

## Why

The repository has product specifications, OpenSpec 2.5.0 tooling, visual assets, and release scripts, but no buildable macOS Xcode project yet. We need a minimal, runnable menu-bar-only Swift application scaffold (`ScrollableStatusBar.xcodeproj`) with unit test wiring so every subsequent MVP feature can be built, tested, and launched through `make test`, `make build`, and `make run`.

## What Changes

- Add `ScrollableStatusBar.xcodeproj` targeting macOS 26.0+ (`arm64`), non-sandboxed (`ENABLE_APP_SANDBOX = NO`), Swift 6, with display name **Scrollable StatusBar** and bundle identifier `com.psenger.scrollable-statusbar`.
- Add the **AppKit + SwiftUI** app target (`ScrollableStatusBar`) configured as a menu-bar-only agent (`LSUIElement = true`, no Dock icon) that embeds `Resources/AppIcon/AppIcon.icns`, displays a minimal status bar item with a **Quit** menu action (and placeholder **Settings…** hook), and runs cleanly with zero extra permissions required yet.
- Add an automated unit test target (`ScrollableStatusBarTests`) wired into the shared `ScrollableStatusBar` Xcode scheme with an initial smoke test verifying app metadata/configuration.
- Keep `scripts/bundle-app.sh` and `Makefile` aligned with the actual Xcode project layout and product name so `make test`, `make debug`, `make build`, `make run`, and `make dmg` work end-to-end.
- Update `README.md` status section once applied (tracked in tasks).

## Capabilities

### New Capabilities

- `app-shell`: Menu-bar-only macOS agent application lifecycle, bundle metadata (`LSUIElement = true`, macOS 26+, `arm64`, non-sandboxed), status bar presence with graceful Quit action, and embedded application icon.

### Modified Capabilities

*(None — no existing specs exist under `openspec/specs/`.)*

## Impact

- **New files:** `ScrollableStatusBar.xcodeproj/`, `ScrollableStatusBar/` (app entry point, `AppDelegate`, `Info.plist`, entitlements/config), `ScrollableStatusBarTests/` (unit test suite).
- **Existing tooling exercised:** `Makefile` (`test`, `debug`, `build`, `run`, `dmg`), `scripts/bundle-app.sh`, `Resources/AppIcon/AppIcon.icns`, `VERSION`.
- **Dependencies:** Apple system frameworks only (AppKit, SwiftUI, XCTest/Testing). Zero third-party packages.
- **Out of scope for this change:** Permissions onboarding, `⌘ + drag` divider, floating scrollable panel, ScreenCaptureKit capture, Accessibility click forwarding, and Settings drag-and-drop UI (each is its own follow-up OpenSpec change).
