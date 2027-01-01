# settings-and-login Specification

## Purpose

Provides a Settings window to organize status bar items between Visible and Hidden sections using drag-and-drop persistence and to enable or disable Launch at Login via `SMAppService.mainApp`.

## Requirements

### Requirement: Drag-and-drop Visible and Hidden organizer
The Settings window SHALL display persisted **Visible** and **Hidden** sections backed by `MenuBarLayoutStore` and allow users to move items between sections and reorder them.

#### Scenario: Moving an item between Visible and Hidden
- **WHEN** the user drags an item or uses its move control to transfer it from **Visible** to **Hidden**
- **THEN** `MenuBarLayoutStore` persists the updated section and normalized order immediately

### Requirement: Launch at Login toggle
The Settings window SHALL expose a **Launch at Login** toggle backed by `SMAppService.mainApp` that reflects current registration status and reports errors gracefully if registration fails.

#### Scenario: Enabling Launch at Login
- **WHEN** the user toggles **Launch at Login** on
- **THEN** the service invokes `register()` on `SMAppService.mainApp` and updates the displayed state

#### Scenario: Disabling Launch at Login
- **WHEN** the user toggles **Launch at Login** off
- **THEN** the service invokes `unregister()` on `SMAppService.mainApp` and updates the displayed state

### Requirement: Settings menu entry
The status bar right-click menu SHALL include a **Settings…** (`⌘,`) item that opens and focuses the Settings window.

#### Scenario: Opening Settings from the status bar menu
- **WHEN** the user right-clicks the toggle button and chooses **Settings…**
- **THEN** the Settings window opens and comes to the front
