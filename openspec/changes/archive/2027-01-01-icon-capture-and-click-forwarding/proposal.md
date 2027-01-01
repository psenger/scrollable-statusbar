# Proposal

## Why

The floating hidden bar panel works, but it currently shows placeholder records instead of live status bar items. On macOS 26/27, the menu bar is unified by Window Server / `MenuBarAgent` rather than individual layer-25 windows, so Scrollable StatusBar needs `AXUIElement`-based item discovery (explicitly skipping Apple's `menu-bar-overflow-indicator`), on-demand `ScreenCaptureKit` snapshots with app-icon fallback, and Accessibility click forwarding.

## What Changes

- Add `MenuBarDiscoveryService` using `AXUIElement` (`kAXExtrasMenuBarAttribute`) to enumerate active status bar items, excluding our own app's items and macOS 27's native `menu-bar-overflow-indicator` / `menu-bar-overflow-indicator-expanded` buttons.
- Add pure `MenuBarDiscoveryFilter` helpers for inclusion filtering and stable item record ID generation, covered by unit tests.
- Add `StatusItemSnapshotService` using `ScreenCaptureKit` (`SCScreenshotManager.captureImage`) on demand when the hidden bar opens, falling back to the owning app's icon when Screen Recording permission is denied or capture fails.
- Add `MenuBarClickForwarder` dispatching `AXPress` (left-click) and `AXShowMenu` (right-click) with `CGEvent` click fallback when an item rejects the AX action.
- Wire discovery, snapshot capture, and click forwarding into `AppDelegate`.

## Capabilities

### New Capabilities
- `icon-capture-and-forwarding`: Discovers third-party menu bar items via Accessibility API (excluding macOS 27 overflow indicators), captures on-demand snapshots with app-icon fallback, and forwards left/right clicks.

### Modified Capabilities
<!-- None. -->

## Impact

- New files under `ScrollableStatusBar/StatusItems/` (`MenuBarDiscoveryService.swift`, `StatusItemSnapshotService.swift`, `MenuBarClickForwarder.swift`).
- New unit tests `ScrollableStatusBarTests/MenuBarDiscoveryTests.swift`.
- Updates to `ScrollableStatusBar/AppDelegate.swift` and `ScrollableStatusBar.xcodeproj/project.pbxproj`.
