# Design

## Context

See [proposal.md](./proposal.md) for motivation. The repository currently contains `PRODUCT.md`, `Makefile`, `VERSION` (`0.1.0`), `CHANGELOG.md`, `scripts/bundle-app.sh`, `scripts/release-mac.sh`, `scripts/prepare-release.sh`, `scripts/build-icon.sh`, and `Resources/AppIcon/AppIcon.icns`, with no `.xcodeproj` yet. The local environment is macOS 26.6.2 (`arm64`), Xcode 27.3, and Swift 6.4.4.

## Goals / Non-Goals

**Goals:**
- Create a clean, maintainable Xcode project (`ScrollableStatusBar.xcodeproj`) matching `Makefile` and `scripts/bundle-app.sh` conventions.
- Use an AppKit shell (`@NSApplicationMain` / `AppDelegate` with `NSStatusItem`) ready for SwiftUI windows/panels in subsequent MVP changes.
- Wire a Swift Testing / XCTest unit test target (`ScrollableStatusBarTests`) into the shared `ScrollableStatusBar` scheme.
- Verify `make test`, `make debug`, `make build`, `make run`, and `make dmg` end-to-end.

**Non-Goals:**
- Implementing permissions UI, `⌘ + drag` divider, floating scrollable panel, ScreenCaptureKit capture, Accessibility click forwarding, or Settings drag-and-drop UI.
- Adding third-party dependencies or SwiftPM packages.

## Decisions

- **Pure AppKit entry point (`AppDelegate` + `NSApplication.shared`) vs. SwiftUI `@main App`:**
  - *Decision:* Use a SwiftUI `@main App` with `@NSApplicationDelegateAdaptor(AppDelegate.self)` and an empty `Settings` scene (no main window on launch), so we get native SwiftUI `Settings` support for free while keeping full AppKit control over `NSStatusItem` and `NSPanel`.
  - *Alternative considered:* Pure `AppDelegate` main.swift. Rejected because later MVP changes use SwiftUI for the Settings window and setup window.
- **Minimal metadata struct (`AppInfo`):**
  - *Decision:* Place a small pure-Swift `AppInfo` struct (`displayName`, `bundleIdentifier`, `minimumOSVersion`) inside the app target so `ScrollableStatusBarTests` has meaningful, zero-permission unit tests from day one.
- **Non-sandboxed entitlements (`ENABLE_APP_SANDBOX = NO`):**
  - *Decision:* Explicitly disable App Sandbox in project build settings so later Accessibility and window-capture APIs work during development and direct `.dmg` distribution.
- **Shared Xcode scheme (`ScrollableStatusBar.xcscheme`):**
  - *Decision:* Check in the shared scheme under `ScrollableStatusBar.xcodeproj/xcshareddata/xcschemes/` so `xcodebuild test` and `scripts/bundle-app.sh` work reproducibly in CLI and future CI runs.

## Risks / Trade-offs

- **Hand-generating `.xcodeproj/project.pbxproj`:** `pbxproj` syntax is fragile. → *Mitigation:* Generate cleanly (or verify with `xcodebuild -list` and `xcodebuild test` immediately during apply) and keep the initial file count minimal.
- **Code signing during local builds:** `scripts/bundle-app.sh` passes `CODE_SIGNING_ALLOWED=NO` to `xcodebuild` and signs afterward with ad-hoc (`-`) or Developer ID identity. → *Mitigation:* Ensure the built app runs locally after ad-hoc signing and `LSUIElement = true` is preserved in `Info.plist`.
