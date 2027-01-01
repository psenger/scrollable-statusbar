# Design

## Context

See [proposal.md](./proposal.md) for motivation. The app currently has `app-shell` and `permissions-onboarding` archived and synced. `AppDelegate` creates a single `NSStatusItem` with an always-attached `menu` (which intercepts left-clicks).

## Goals / Non-Goals

**Goals:**
- Decouple left-click (toggle hidden bar) from right-click (app menu) on the toggle `NSStatusItem`.
- Give both `NSStatusItem`s explicit `autosaveName` strings so macOS persists `⌘ + drag` positions.
- Provide a pure-Swift `MenuBarLayoutStore` backed by injected `UserDefaults` so Slice 4 (hidden bar), Slice 5 (item discovery), and Slice 6 (Settings organizer) share one persistence layer.

**Non-Goals:**
- Building the floating `NSPanel` (Slice 4) or querying other apps' `AXUIElement`s (Slice 5).
- Rendering a live item list inside the Settings window (Slice 6).

## Decisions

- **Handling left-click vs. right-click without permanently attaching `item.menu`:**
  - *Decision:* Keep `item.menu = nil` normally, call `button.sendAction(on: [.leftMouseUp, .rightMouseUp])`, and check `NSApp.currentEvent?.type` (or Control modifier) in the action handler. On right-click, temporarily set `item.menu = appMenu`, call `button.performClick(nil)`, then clear `item.menu = nil` after tracking finishes.
  - *Alternative considered:* Using `NSMenu` exclusively. Rejected because `NSMenu` swallows left-clicks and prevents toggling the hidden bar in Slice 4.
- **Toggle visual state helper (`TogglePresentation`):**
  - *Decision:* Define a small value type mapping `isExpanded: Bool` to SF Symbol name (`chevron.down` when expanded, `chevron.left` when collapsed) and accessibility label so state transitions are unit-testable without `NSStatusBar`.
- **Single JSON key in `UserDefaults`:**
  - *Decision:* Encode `[MenuBarItemRecord]` as JSON under key `"menuBarLayoutItems"` in injected `UserDefaults`. Corrupt or missing payloads decode safely to `[]`.

## Risks / Trade-offs

- **Divider visibility on macOS 26 menu bars:** A very faint divider can be hard to spot when dragging with `⌘`. → *Mitigation:* Use a crisp template vertical bar image/symbol (`line.diagonal` / vertical stroke) with fixed narrow width (`12 pt`) and an accessibility label (`"Scrollable StatusBar Divider"`).
- **Menu bar ordering on first launch:** macOS places new items to the left of existing ones. → *Mitigation:* Create the divider first, then the toggle item so on first launch the toggle starts directly to the left of the divider, and both persist via `autosaveName` once dragged.
