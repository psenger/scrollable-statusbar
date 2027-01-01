# Tasks

## 1. Permission Checking & Onboarding State

- [x] 1.1 Create `ScrollableStatusBar/Permissions/PermissionService.swift` defining `PermissionKind` (with `settingsURL`), `PermissionSnapshot`, `PermissionChecking`, and `LivePermissionChecker` using `AXIsProcessTrusted()` and `CGPreflightScreenCaptureAccess()`
- [x] 1.2 Create `ScrollableStatusBar/Permissions/OnboardingState.swift` backed by injected `UserDefaults` with `hasCompletedOnboarding`, `markCompleted()`, and `shouldPresentOnLaunch(snapshot:)`
- [x] 1.3 Create `ScrollableStatusBarTests/PermissionsTests.swift` verifying `PermissionKind` deep-link URLs, `OnboardingState` persistence, and all `shouldPresentOnLaunch` combinations (first launch, completed+granted, completed+revoked, optional Screen Recording denied)

## 2. Setup Window & Menu Bar Integration

- [x] 2.1 Create `ScrollableStatusBar/Permissions/PermissionsView.swift` displaying live status badges for Accessibility (required) and Screen Recording (optional, noting app-icon fallback and possible relaunch), **Open Settings** buttons, **Refresh** button, and **Continue** button
- [x] 2.2 Create `ScrollableStatusBar/Permissions/PermissionsWindowController.swift` managing a single reusable `NSWindow`, refreshing permissions on open and `didBecomeActiveNotification`, and calling `onComplete` when continuing
- [x] 2.3 Update `ScrollableStatusBar/AppDelegate.swift` to add a **Permissions…** menu item and automatically present the setup window on launch when `onboardingState.shouldPresentOnLaunch(snapshot:)` is `true`
- [x] 2.4 Register all new source and test files in `ScrollableStatusBar.xcodeproj/project.pbxproj`

## 3. Verification

- [x] 3.1 Run `make test` and verify all existing and new unit tests pass
- [x] 3.2 Run `make build` and verify the Release app bundle compiles cleanly

## Workflow follow-up

- Interactively verify `make run` on macOS: confirm the setup window opens automatically without Accessibility, System Settings buttons open the right panes, and **Permissions…** reopens the window from the menu bar.
- Archive the change with `/openspec-archive-change` after review.
