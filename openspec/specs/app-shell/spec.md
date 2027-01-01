# app-shell Specification

## Purpose

Defines the baseline menu-bar-only macOS agent application shell, bundle metadata, embedded icon, and automated unit test harness for Scrollable StatusBar.

## Requirements

### Requirement: Menu-bar-only agent execution
The application SHALL run as a macOS menu-bar-only agent without displaying a Dock icon or appearing in the Command-Tab application switcher.

#### Scenario: Launching the app
- **WHEN** the user opens Scrollable StatusBar
- **THEN** the app does not show a Dock icon and displays a status bar item in the upper-right macOS menu bar

#### Scenario: Quitting the app
- **WHEN** the user opens the status bar item menu and selects Quit
- **THEN** the app terminates cleanly with exit code 0

### Requirement: Bundle identity and platform contract
The built application bundle SHALL declare display name `Scrollable StatusBar`, bundle identifier `com.psenger.scrollable-statusbar`, minimum OS version `26.0`, non-sandboxed execution, and Apple Silicon (`arm64`) architecture.

#### Scenario: Inspecting built bundle metadata
- **WHEN** the app bundle is built via `make build`
- **THEN** `Contents/Info.plist` contains `CFBundleDisplayName` = `Scrollable StatusBar`, `CFBundleIdentifier` = `com.psenger.scrollable-statusbar`, `LSMinimumSystemVersion` = `26.0`, and `LSUIElement` = `true`

#### Scenario: Verifying app architecture
- **WHEN** the built executable is inspected with `lipo`
- **THEN** the binary includes the `arm64` slice

### Requirement: Embedded application icon
The built application bundle SHALL include `Resources/AppIcon/AppIcon.icns` inside `Contents/Resources/` so Finder, Spotlight, and DMG windows render the app icon.

#### Scenario: Checking bundled icon resource
- **WHEN** the app bundle is built via `make build`
- **THEN** `Contents/Resources/AppIcon.icns` exists and matches the repository icon asset

### Requirement: Automated unit test target
The Xcode project SHALL expose a shared scheme that runs an automated unit test target via `make test`.

#### Scenario: Running unit tests from the command line
- **WHEN** a developer runs `make test`
- **THEN** `xcodebuild test` builds and executes `ScrollableStatusBarTests` and exits with status 0
