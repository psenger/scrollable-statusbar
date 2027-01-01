# Tasks

## 1. Geometry & Unit Tests

- [x] 1.1 Create `ScrollableStatusBar/HiddenBar/HiddenBarGeometry.swift` with pure frame calculation (`panelFrame(...)`) handling right-alignment, notch-safe vertical placement below `visibleFrame.maxY`, edge padding, width clamping, and multi-monitor non-zero origins
- [x] 1.2 Create `ScrollableStatusBarTests/HiddenBarGeometryTests.swift` covering right-edge clamping, narrow notched display width clamping, secondary display non-zero origins, minimum/maximum width bounds, and overflow chevron visibility detection

## 2. Floating Panel UI & Controller

- [x] 2.1 Create `ScrollableStatusBar/HiddenBar/HiddenBarView.swift` implementing the rounded translucent horizontal bar with `ScrollView(.horizontal)`, conditional left/right scroll chevrons when content overflows, placeholder item rendering from `MenuBarLayoutStore`, and an empty-state message
- [x] 2.2 Create `ScrollableStatusBar/HiddenBar/HiddenBarPanelController.swift` managing the borderless non-activating `NSPanel`, `NSHostingView`, target-display resolution from the clicked toggle button, global outside-click monitor, local `Escape` key monitor, and `onDismiss` / `onItemActivate` callbacks

## 3. Integration & Verification

- [x] 3.1 Update `ScrollableStatusBar/AppDelegate.swift` to wire `StatusBarController`'s toggle callback to `HiddenBarPanelController` and synchronize `setExpanded(false)` on auto-dismiss
- [x] 3.2 Register all new source and test files in `ScrollableStatusBar.xcodeproj/project.pbxproj`
- [x] 3.3 Run `make test` and `make build` and verify both succeed cleanly

## Workflow follow-up

- Interactively verify `make run`: confirm clicking the toggle opens/closes the floating panel below the button, clicking outside or pressing `Escape` dismisses it and resets the chevron, and moving the app to a secondary display anchors correctly.
- After verification, sync `openspec/specs/hidden-bar-panel/spec.md` and archive `scrollable-hidden-bar`, then proceed to Slice 5 (`icon-capture-and-click-forwarding`, explicitly filtering out macOS 27's `menu-bar-overflow-indicator`).
