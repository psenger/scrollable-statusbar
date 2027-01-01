# Tasks

## 1. Discovery & Unit Tests

- [x] 1.1 Create `ScrollableStatusBar/StatusItems/MenuBarDiscoveryService.swift` with pure `MenuBarDiscoveryFilter` (excluding macOS 27 `menu-bar-overflow-indicator` / `-expanded` and self) and live `AXUIElement` extras menu bar discovery
- [x] 1.2 Create `ScrollableStatusBarTests/MenuBarDiscoveryTests.swift` testing overflow indicator filtering, self-exclusion, and stable ID generation

## 2. Snapshots & Click Forwarding

- [x] 2.1 Create `ScrollableStatusBar/StatusItems/StatusItemSnapshotService.swift` with on-demand `ScreenCaptureKit` capture and owning app-icon fallback
- [x] 2.2 Create `ScrollableStatusBar/StatusItems/MenuBarClickForwarder.swift` with `AXPress` / `AXShowMenu` forwarding and `CGEvent` midpoint fallback

## 3. Integration & Verification

- [x] 3.1 Wire discovery, snapshots, and click forwarding into `ScrollableStatusBar/AppDelegate.swift`
- [x] 3.2 Register all new files in `ScrollableStatusBar.xcodeproj/project.pbxproj`
- [x] 3.3 Run `make test` and `make build` and verify both succeed cleanly
