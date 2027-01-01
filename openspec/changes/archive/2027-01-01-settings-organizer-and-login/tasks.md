# Tasks

## 1. Launch at Login & View Model

- [x] 1.1 Create `ScrollableStatusBar/Settings/LaunchAtLoginService.swift` wrapping `SMAppService.mainApp` behind `LaunchAtLoginControlling`
- [x] 1.2 Create `ScrollableStatusBarTests/SettingsTests.swift` verifying Launch at Login toggle success/failure handling and `SettingsViewModel` section moves

## 2. Settings UI & Window Controller

- [x] 2.1 Create `ScrollableStatusBar/Settings/SettingsView.swift` with drag-and-drop **Visible**/**Hidden** sections, move buttons, Launch at Login toggle, macOS 27 overflow hint, and Permissions button
- [x] 2.2 Create `ScrollableStatusBar/Settings/SettingsWindowController.swift` managing the `NSWindow` hosting `SettingsView`

## 3. Integration & Verification

- [x] 3.1 Add **Settings…** (`⌘,`) to `ScrollableStatusBar/AppDelegate.swift` and wire `SettingsWindowController`
- [x] 3.2 Register all new files in `ScrollableStatusBar.xcodeproj/project.pbxproj`
- [x] 3.3 Run `make test` and `make build` and verify both succeed cleanly
