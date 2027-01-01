# Proposal

## Why

Users can now toggle a floating hidden bar populated via `AXUIElement` discovery, but they need a graphical Settings window to move icons between **Visible** and **Hidden** sections, reorder them, and opt in to launching Scrollable StatusBar at login via `SMAppService.mainApp`.

## What Changes

- Add `LaunchAtLoginService` wrapping `SMAppService.mainApp` behind a testable protocol.
- Add `SettingsView` with drag-and-drop **Visible** and **Hidden** icon lists backed by `MenuBarLayoutStore`, quick move buttons, a **Launch at Login** toggle, and a note explaining that keeping fewer items in **Visible** avoids macOS 27's native `MenuBarAgent` overflow chevron (`»`).
- Add `SettingsWindowController` hosting `SettingsView` in a standard AppKit `NSWindow`.
- Add a **Settings…** (`⌘,`) item to the status bar right-click menu in `AppDelegate`.
- Add unit tests covering launch-at-login state handling and section organization mutations.

## Capabilities

### New Capabilities
- `settings-and-login`: Settings window for organizing Visible/Hidden status bar items via drag-and-drop and toggling Launch at Login (`SMAppService.mainApp`).

### Modified Capabilities
<!-- None. -->

## Impact

- New files under `ScrollableStatusBar/Settings/` (`LaunchAtLoginService.swift`, `SettingsView.swift`, `SettingsWindowController.swift`).
- New unit tests `ScrollableStatusBarTests/SettingsTests.swift`.
- Updates to `ScrollableStatusBar/AppDelegate.swift` and `ScrollableStatusBar.xcodeproj/project.pbxproj`.
