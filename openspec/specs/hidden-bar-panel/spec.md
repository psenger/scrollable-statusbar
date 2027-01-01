# hidden-bar-panel Specification

## Purpose

Provides the floating, notch-safe, horizontally scrollable hidden bar panel anchored below the menu bar toggle button on the active display, with auto-dismiss and keyboard/pointer scrolling.

## Requirements

### Requirement: Anchored floating panel presentation
The application SHALL show a borderless, floating, non-activating panel positioned immediately below the menu bar toggle button when the user expands the toggle, and hide it when collapsed.

#### Scenario: Expanding from the toggle button
- **WHEN** the user left-clicks the toggle button while collapsed
- **THEN** the floating hidden bar panel appears below the toggle button on the display containing that button

#### Scenario: Collapsing from the toggle button
- **WHEN** the user left-clicks the toggle button while the panel is open
- **THEN** the floating hidden bar panel closes and the toggle icon returns to its collapsed state

### Requirement: Notch-safe multi-monitor panel geometry
The panel frame SHALL be right-aligned to the toggle button anchor, placed cleanly below the display's menu bar area (clear of any MacBook camera notch), and clamped horizontally within the target display's visible bounds.

#### Scenario: Anchoring near the right edge of a display
- **WHEN** the toggle button sits near the right edge of a display
- **THEN** the panel's right edge stays within the display's visible frame with edge padding

#### Scenario: Clamping wide content on a narrow notched display
- **WHEN** the desired panel width exceeds the available width of the display
- **THEN** the panel width is clamped to the maximum available width and scrolls horizontally

#### Scenario: Opening on a secondary display
- **WHEN** the toggle button is clicked on a secondary display whose frame origin is non-zero
- **THEN** the panel is positioned within that secondary display's coordinate bounds rather than the primary display

### Requirement: Horizontal scrolling and overflow navigation
When hidden items exceed the panel's visible width, the panel SHALL support horizontal scrolling via trackpad/scroll wheel and provide left and right chevron buttons to step horizontally.

#### Scenario: Content fits without overflow
- **WHEN** the total width of hidden items fits inside the panel's maximum width
- **THEN** scroll chevron buttons are hidden and the panel shrinks to fit its content width

#### Scenario: Content overflows the panel width
- **WHEN** the total width of hidden items exceeds the panel's visible width
- **THEN** left and right scroll chevrons are available and scrolling shifts the visible item range horizontally

### Requirement: Auto-dismiss behavior
The floating panel SHALL dismiss automatically and synchronize the toggle button back to its collapsed state when the user clicks outside the panel, presses `Escape`, clicks the toggle again, or activates an item inside the panel.

#### Scenario: Clicking outside the panel
- **WHEN** the panel is open and the user clicks anywhere outside the panel and toggle button
- **THEN** the panel closes and `isExpanded` resets to `false`

#### Scenario: Pressing Escape
- **WHEN** the panel is open and the user presses the `Escape` key
- **THEN** the panel closes and `isExpanded` resets to `false`

#### Scenario: Activating a hidden bar item
- **WHEN** the panel is open and an item inside the panel signals activation
- **THEN** the panel closes and `isExpanded` resets to `false`
