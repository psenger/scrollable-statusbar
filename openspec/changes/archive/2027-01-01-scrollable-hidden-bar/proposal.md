# Proposal

## Why

The menu bar toggle button and divider are in place, but clicking the toggle does not yet reveal a floating bar. Because MacBook notches and macOS 27's unified `MenuBarAgent` overflow (`»`) limit horizontal menu bar space, users need a floating, notch-safe, horizontally scrollable panel anchored below the toggle button to display hidden status bar items without adding extra icons to the menu bar.

## What Changes

- Add a floating, non-activating `NSPanel` controller (`HiddenBarPanelController`) anchored just below the clicked toggle button on the active display.
- Add a pure, unit-testable geometry calculator (`HiddenBarGeometry`) that computes right-aligned, notch-safe panel frames clamped to the target screen's visible bounds.
- Add a SwiftUI `HiddenBarView` supporting horizontal scrolling (trackpad, scroll wheel, and left/right scroll chevrons when items overflow) and an empty-state placeholder until Slice 5 wires live `AXUIElement` / `ScreenCaptureKit` item discovery.
- Add auto-dismiss behavior on outside clicks, `Escape` key press, re-clicking the toggle button, or item activation callbacks.
- Wire `AppDelegate`'s `StatusBarController` toggle callback to open/close the panel and keep `StatusBarController.isExpanded` synchronized when the panel auto-dismisses.
- Keep zero additional `NSStatusItem`s in the menu bar so the app does not contribute to macOS 27's `MenuBarAgent` overflow chevron (`»`).

## Capabilities

### New Capabilities
- `hidden-bar-panel`: Floating, notch-safe, horizontally scrollable panel anchored below the menu bar toggle button with multi-monitor positioning and auto-dismiss behavior.

### Modified Capabilities
<!-- None: existing app-shell, permissions-onboarding, and menu-bar-controls requirements remain unchanged. -->

## Impact

- New files under `ScrollableStatusBar/HiddenBar/` (`HiddenBarGeometry.swift`, `HiddenBarView.swift`, `HiddenBarPanelController.swift`).
- New unit tests `ScrollableStatusBarTests/HiddenBarGeometryTests.swift`.
- Updates to `ScrollableStatusBar/AppDelegate.swift` and `ScrollableStatusBar.xcodeproj/project.pbxproj`.
- No new dependencies, entitlements, or permissions required; ready for Slice 5 (`icon-capture-and-click-forwarding`) to populate live items via `AXUIElement` (explicitly excluding `menu-bar-overflow-indicator`) and `ScreenCaptureKit`.
