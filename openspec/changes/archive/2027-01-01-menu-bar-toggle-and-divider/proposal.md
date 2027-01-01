# Proposal

## Why

The app currently has only a single status bar item that opens a dropdown menu (`Permissions…` and `Quit`). To support the core Scrollable StatusBar workflow, we need a dedicated **toggle button** (left-click toggles expanded/collapsed state with a rotating/swapping SF Symbol, right-click opens the app menu), a `⌘ + drag` **divider** item with persistent `autosaveName` placement, and a `Codable` **item layout store** in `UserDefaults` for **Visible** vs. **Hidden** icon grouping.

## What Changes

- Add a `StatusItemSection` enum (`visible`, `hidden`), `MenuBarItemRecord` (`id`, `bundleIdentifier`, `title`, `section`, `order`), and `MenuBarLayoutStore` backed by JSON-encoded `Codable` data in injected `UserDefaults`.
- Add a `StatusBarController` managing two `NSStatusItem` instances with persistent `autosaveName` values:
  - **Toggle item** (`com.psenger.scrollable-statusbar.toggle`): SF Symbol arrow swaps between collapsed (`chevron.left`) and expanded (`chevron.down`) state. Left-click toggles the expanded state and fires an `onToggle` callback (ready for Slice 4's floating panel); right-click shows the existing app menu (**Permissions…**, **Quit**).
  - **Divider item** (`com.psenger.scrollable-statusbar.divider`): subtle vertical bar (`|` / `line.vertical`) users can `⌘ + drag` to mark the boundary between **Visible** and **Hidden** icons.
- Wire `AppDelegate` to use `StatusBarController` and `MenuBarLayoutStore`, keeping the app menu accessible via right-click on the toggle button (and `⌘`-draggable positions remembered by macOS).
- Add unit tests covering `MenuBarLayoutStore` `Codable` persistence, section moves, deterministic ordering, and `TogglePresentation` state transitions.

## Capabilities

### New Capabilities

- `menu-bar-controls`: Menu bar toggle button (collapsed/expanded visual state, left-click toggle, right-click app menu), `⌘ + drag` divider with persistent `autosaveName`, and `Visible`/`Hidden` layout persistence in `UserDefaults`.

### Modified Capabilities

*(None — `app-shell` and `permissions-onboarding` requirements remain unchanged.)*

## Impact

- **New files:** `ScrollableStatusBar/MenuBar/` (`MenuBarLayoutStore.swift`, `StatusBarController.swift`), `ScrollableStatusBarTests/MenuBarLayoutTests.swift`.
- **Modified files:** `ScrollableStatusBar/AppDelegate.swift`, `ScrollableStatusBar.xcodeproj/project.pbxproj`.
- **Frameworks:** Apple system frameworks only (`AppKit`, `Foundation`).
- **Out of scope:** Floating scrollable `NSPanel` (Slice 4), ScreenCaptureKit snapshots / Accessibility click forwarding (Slice 5), and Settings drag-and-drop UI (Slice 6).
