# icon-capture-and-forwarding Specification

## Purpose

Discovers third-party status bar items via macOS Accessibility APIs (ignoring macOS 27 native overflow buttons), captures on-demand icon snapshots with app-icon fallback, and forwards left and right clicks to owning apps.

## Requirements

### Requirement: Accessibility-based status bar item discovery
The application SHALL discover status bar items using `AXUIElement` extras menu bars (not `CGWindowListCopyWindowInfo` layer 25), and SHALL exclude its own status items and macOS 27's native overflow indicators (`menu-bar-overflow-indicator`, `menu-bar-overflow-indicator-expanded`).

#### Scenario: Filtering out macOS 27 overflow indicator
- **WHEN** an `AXUIElement` item has `AXIdentifier` equal to `menu-bar-overflow-indicator` or `menu-bar-overflow-indicator-expanded`
- **THEN** the discovery filter excludes it from the item list

#### Scenario: Filtering out Scrollable StatusBar items
- **WHEN** an item belongs to `com.psenger.scrollable-statusbar` or the current process ID
- **THEN** the discovery filter excludes it from the item list

#### Scenario: Generating stable item identifiers
- **WHEN** an item is discovered twice with the same bundle identifier, title, and AX identifier
- **THEN** it produces the same stable record ID so user section assignments persist across launches

### Requirement: On-demand snapshots with app-icon fallback
The application SHALL capture live icon snapshots via `ScreenCaptureKit` only when the hidden bar panel opens, and SHALL fall back to the owning application's icon when Screen Recording permission is denied or capture fails.

#### Scenario: Screen Recording permission denied
- **WHEN** the user opens the hidden bar while Screen Recording permission is not granted
- **THEN** each item renders using the owning app's icon without triggering continuous background capture

#### Scenario: Screen Recording permission granted
- **WHEN** the user opens the hidden bar while Screen Recording permission is granted and an item has a valid on-screen frame
- **THEN** the snapshot service attempts a single on-demand capture and falls back to the owning app's icon if capture fails

### Requirement: Left-click and right-click forwarding
The application SHALL forward left-clicks via `AXPress` and right-clicks via `AXShowMenu`, falling back to a synthesized pointer click at the item's screen center if the Accessibility action fails.

#### Scenario: Forwarding a left-click
- **WHEN** the user left-clicks an item in the hidden bar
- **THEN** the forwarder performs `AXPress` on the item's `AXUIElement` (or posts a left mouse click at its center if `AXPress` fails)

#### Scenario: Forwarding a right-click
- **WHEN** the user right-clicks an item in the hidden bar
- **THEN** the forwarder performs `AXShowMenu` on the item's `AXUIElement` (falling back to `AXPress` or a right mouse click if unsupported)
