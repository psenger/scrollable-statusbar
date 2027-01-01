# menu-bar-controls Specification

## Purpose

Provides the menu bar toggle button (with expanded/collapsed state and right-click app menu), the `⌘ + drag` divider separating Visible and Hidden sections, and persistent `Visible`/`Hidden` layout storage.

## Requirements

### Requirement: Toggle button left-click and right-click behavior
The application SHALL provide a menu bar toggle button where left-click toggles between collapsed and expanded states and right-click opens the application menu (**Permissions…** and **Quit**).

#### Scenario: Toggling between collapsed and expanded
- **WHEN** the user left-clicks the toggle button while collapsed
- **THEN** the toggle state becomes expanded and the icon changes to indicate the open state

#### Scenario: Opening the app menu
- **WHEN** the user right-clicks (or control-clicks) the toggle button
- **THEN** the application menu opens with **Permissions…** and **Quit Scrollable StatusBar**

### Requirement: Persistent menu bar item placement
Both the toggle button and the divider item SHALL expose stable `autosaveName` identifiers so macOS preserves their user-dragged positions across relaunches.

#### Scenario: Assigning autosave names
- **WHEN** the status bar items are initialized
- **THEN** the toggle item uses `com.psenger.scrollable-statusbar.toggle` and the divider item uses `com.psenger.scrollable-statusbar.divider`

### Requirement: Menu bar divider for section grouping
The application SHALL display a subtle vertical divider item in the menu bar that users can reposition with `⌘ + drag` to mark the boundary between Visible and Hidden icons.

#### Scenario: Rendering the divider item
- **WHEN** the app launches
- **THEN** a narrow template divider icon is shown in the menu bar alongside the toggle button

### Requirement: Persistent Visible and Hidden layout storage
The application SHALL persist menu bar item section assignments (`visible` vs. `hidden`) and sort order as JSON-encoded `Codable` records in `UserDefaults`.

#### Scenario: Saving and reloading layout state
- **WHEN** an item is moved from `visible` to `hidden` and reordered, then a new store reads from the same `UserDefaults`
- **THEN** the reloaded store returns the exact same section and order for every item

#### Scenario: Handling unknown or duplicate records
- **WHEN** the store updates or inserts an item with an existing identifier
- **THEN** it updates the record in place without creating duplicates
