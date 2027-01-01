# Design

## Context

macOS 26/27 unifies the menu bar into a single Window Server surface managed by `com.apple.MenuBarAgent`. Individual status items are no longer layer-25 windows in `CGWindowListCopyWindowInfo`. Per ADR-0001, `MenuBarAgent` also exposes `menu-bar-overflow-indicator` inside the Accessibility hierarchy.

## Decisions

### 1. Pure `MenuBarDiscoveryFilter`
Isolate exclusion rules (`menu-bar-overflow-indicator`, `menu-bar-overflow-indicator-expanded`, own bundle ID, own PID) and stable ID generation (`"\(bundleID)::\(identifierOrTitle)"`) inside a pure `Sendable` enum so unit tests verify macOS 27 filtering cleanly without live AX permissions.

### 2. Multi-process `AXUIElement` traversal
`MenuBarDiscoveryService` queries `NSWorkspace.shared.runningApplications` (plus `com.apple.MenuBarAgent` / `com.apple.controlcenter` when present) for `kAXExtrasMenuBarAttribute` children, extracting `AXIdentifier`, `AXTitle`/`AXDescription`, `AXPosition`, `AXSize`, and `AXUIElement`. Items passing `MenuBarDiscoveryFilter` are upserted into `MenuBarLayoutStore` while preserving existing `visible`/`hidden` assignments.

### 3. On-demand `ScreenCaptureKit` snapshot with app-icon fallback
`StatusItemSnapshotService` checks `permissionChecker.currentSnapshot().screenRecording`. When denied or if `SCScreenshotManager.captureImage` throws, it returns `NSRunningApplication(processIdentifier:)?.icon` (or a generic system symbol). No timer or background stream is created.

### 4. Accessibility-first click forwarding
`MenuBarClickForwarder` tries `AXUIElementPerformAction(element, kAXPressAction)` for left-click and `kAXShowMenuAction` for right-click. If the action returns anything other than `.success`, it falls back to `AXPress` (for right-click) or a `CGEvent` click at the item's midpoint.
