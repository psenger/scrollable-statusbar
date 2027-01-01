# Design

## Decisions

### 1. Protocol-backed `LaunchAtLoginService`
Define `LaunchAtLoginControlling` (`isEnabled: Bool`, `setEnabled(_ enabled: Bool) throws`) with `SMAppLaunchAtLoginService` using `SMAppService.mainApp` (`status == .enabled`, `register()`, `unregister()`). Injecting the protocol into `SettingsViewModel` keeps Launch at Login testable without modifying host login items.

### 2. Dual interaction organizer in `SettingsView`
Each row in **Visible** and **Hidden** supports:
- SwiftUI `.onDrag` / `.onDrop` with `UTType.plainText` carrying the item's `MenuBarItemRecord.id`.
- A compact move button (`arrow.right` / `arrow.left`) for reliable single-click/keyboard transfers.

### 3. Standard AppKit `SettingsWindowController`
Matches `PermissionsWindowController`'s lifecycle pattern (`NSWindow` + `NSHostingView`, `isReleasedWhenClosed = false`, `NSApp.activate(ignoringOtherApps: true)`) for predictable activation inside an `LSUIElement` agent app.
