# Design

## Context

See [proposal.md](./proposal.md) for motivation. The app currently ships the `app-shell` baseline (`ScrollableStatusBarApp`, `AppDelegate`, `AppInfo`, `ScrollableStatusBarTests`). All macOS privacy permissions require interactive GUI testing for real OS prompts, so logic must be cleanly separated behind protocols for fast headless unit tests.

## Goals / Non-Goals

**Goals:**
- Provide a pure, testable permission snapshot and onboarding policy (`shouldPresentOnLaunch`).
- Avoid triggering the macOS Screen Recording prompt automatically on launch; use `CGPreflightScreenCaptureAccess()` for non-intrusive status checks and only open System Settings (or call request API) when the user explicitly clicks a button.
- Reuse a single `NSWindowController` instance so reopening **Permissions…** focuses the existing window rather than spawning duplicates.

**Non-Goals:**
- Starting any ScreenCaptureKit stream or Accessibility observer loop.
- Showing a full multi-page onboarding carousel (keep it to one compact, scannable window).

## Decisions

- **Protocol-backed `PermissionChecking`:**
  - *Decision:* Define `struct PermissionSnapshot: Equatable, Sendable` (`accessibilityGranted: Bool`, `screenRecordingGranted: Bool`) and `protocol PermissionChecking: Sendable` with a `LivePermissionChecker` using `AXIsProcessTrusted()` and `CGPreflightScreenCaptureAccess()`.
  - *Alternative considered:* Calling global C APIs directly inside SwiftUI views. Rejected because it blocks unit testing.
- **Explicit System Settings URLs:**
  - *Decision:* Centralize `PermissionKind.settingsURL` using standard macOS `x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility` and `Privacy_ScreenCapture` URLs so both UI and unit tests reference one source of truth.
- **Auto-refresh on activation & timer while window is visible:**
  - *Decision:* Refresh when the window opens, when the app becomes active (`NSApplication.didBecomeActiveNotification`), and via a user-facing **Refresh** button — zero background polling when the window is closed.
- **`OnboardingState` in `UserDefaults`:**
  - *Decision:* Store `hasCompletedOnboarding` in an injected `UserDefaults` instance (default `.standard`) with `shouldPresentOnLaunch(snapshot:) -> Bool` returning `!hasCompletedOnboarding || !snapshot.accessibilityGranted`.

## Risks / Trade-offs

- **Screen Recording grant requires app relaunch on macOS:** macOS often requires restarting an app after toggling Screen Recording. → *Mitigation:* Display a concise note under Screen Recording explaining that macOS may require quitting and reopening the app for live snapshots to activate.
- **System Settings URL scheme stability:** Apple could rename deep-link anchors in future OS releases. → *Mitigation:* Guard `NSWorkspace.shared.open(url)` safely and keep the URLs centralized in `PermissionKind`.
