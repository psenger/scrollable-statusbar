# Proposal

## Why

Scrollable StatusBar needs macOS **Accessibility** permission to inspect and click other apps' status bar items, and optional **Screen Recording** permission to capture live icon snapshots when the hidden bar opens. Without a guided setup window and live permission checker, users on first launch have no clear path to grant permissions or understand why app icons fall back when Screen Recording is off.

## What Changes

- Add a protocol-backed `PermissionService` (with a live macOS implementation using `AXIsProcessTrusted` / `CGPreflightScreenCaptureAccess` and a deterministic mockable interface for unit tests) that reports `Accessibility` and `Screen Recording` status and exposes System Settings deep-link URLs.
- Add an `OnboardingState` model backed by `UserDefaults` (`hasCompletedOnboarding`) that decides whether the setup window opens automatically on launch (first launch or missing required Accessibility permission).
- Add a compact SwiftUI **Setup & Permissions** window (`PermissionsView`) hosted in an `NSWindowController` with live status badges, **Open Settings** buttons for Accessibility and Screen Recording, a **Refresh** action, and a **Continue** button (enabled once Accessibility is granted, or dismissible to skip for now).
- Add a **Permissions…** item to the existing status bar menu in `AppDelegate` so users can reopen the setup window anytime.
- Add unit tests covering `PermissionSnapshot`, `OnboardingState` persistence, deep-link URLs, and auto-show logic.

## Capabilities

### New Capabilities

- `permissions-onboarding`: Live Accessibility (required) and Screen Recording (optional) permission inspection, System Settings deep links, first-launch / missing-permission setup window presentation, and menu access to reopen the setup window.

### Modified Capabilities

*(None — `app-shell` requirements remain unchanged.)*

## Impact

- **New files:** `ScrollableStatusBar/Permissions/` (`PermissionService.swift`, `OnboardingState.swift`, `PermissionsView.swift`, `PermissionsWindowController.swift`), `ScrollableStatusBarTests/PermissionsTests.swift`.
- **Modified files:** `ScrollableStatusBar/AppDelegate.swift` (auto-present setup window when required, add **Permissions…** menu item), `ScrollableStatusBar.xcodeproj/project.pbxproj` (register new source and test files).
- **Frameworks:** Apple system frameworks only (`ApplicationServices`, `CoreGraphics`, `AppKit`, `SwiftUI`, `Foundation`).
- **Out of scope:** `⌘ + drag` divider, floating scrollable panel, actual ScreenCaptureKit capture, Accessibility menu-item clicking, and Settings drag-and-drop organizer.
