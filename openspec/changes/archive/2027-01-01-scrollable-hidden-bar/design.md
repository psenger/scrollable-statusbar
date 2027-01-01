# Design

## Context

Slices 1–3 established the non-sandboxed `LSUIElement` macOS app shell, permissions onboarding, and `StatusBarController` with a toggle button (`chevron.left` / `chevron.down`), a `⌘ + drag` divider, and `MenuBarLayoutStore`. On macOS 27.3.1 (`26C91`), `MenuBarAgent` renders the menu bar as a unified surface and displays a native overflow chevron (`»`, `menu-bar-overflow-indicator`) whenever items exceed horizontal space. Keeping our app to its existing two status items and revealing hidden icons inside a floating panel avoids competing with the notch or native overflow.

## Goals / Non-Goals

**Goals:**
- Compute panel frames deterministically via a pure `HiddenBarGeometry` type with unit tests covering right-edge clamping, notch-safe vertical placement, narrow displays, and multi-monitor non-zero origins.
- Present a sleek, translucent (`NSVisualEffectView` / SwiftUI material), borderless, non-activating `NSPanel` anchored below the clicked `NSStatusBarButton`.
- Support horizontal scrolling via `ScrollView(.horizontal)` plus left/right chevron step buttons when content overflows.
- Dismiss reliably on outside click, `Escape`, toggle re-click, or item activation callback, keeping `StatusBarController.isExpanded` in sync.

**Non-Goals:**
- Live `AXUIElement` item discovery (excluding `menu-bar-overflow-indicator`), `ScreenCaptureKit` snapshots, and click forwarding belong to Slice 5 (`icon-capture-and-click-forwarding`).
- Settings drag-and-drop organization and Launch at Login belong to Slice 6 (`settings-organizer-and-login`).
- Adding any new `NSStatusItem`s to the menu bar.

## Decisions

### 1. Non-activating borderless `NSPanel` with `NSHostingView`
Use an `NSPanel` configured with `[.borderless, .nonactivatingPanel]`, `level = .statusBar`, `collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]`, `isOpaque = false`, and `backgroundColor = .clear`. Hosting `HiddenBarView` inside an `NSHostingView` gives crisp rounded corners and native macOS material styling without stealing focus from the user's active app.

### 2. Pure `HiddenBarGeometry` calculator
Extract frame math into `HiddenBarGeometry.panelFrame(anchorRect:screenFrame:visibleFrame:contentWidth:height:edgePadding:verticalGap:) -> CGRect`:
- Vertical anchor: `y = min(anchorRect.minY, visibleFrame.maxY) - verticalGap - height` (always below the menu bar and camera notch on the target display, clamped above `visibleFrame.minY`).
- Width: `min(max(contentWidth, minWidth), maxAllowedWidth)` where `maxAllowedWidth = max(minWidth, visibleFrame.width - edgePadding * 2)`.
- Horizontal alignment: right-aligned to `anchorRect.maxX`, clamped to `[visibleFrame.minX + edgePadding, visibleFrame.maxX - edgePadding - width]`.
- Multi-monitor: derives `screenFrame` and `visibleFrame` from the `NSScreen` containing the clicked `NSStatusBarButton`'s window frame (falling back to `NSScreen.main`).

### 3. Horizontal scrolling + chevron buttons
Use `ScrollViewReader` + `ScrollView(.horizontal, showsIndicators: false)` in `HiddenBarView` with a lightweight list of `HiddenBarItemViewModel` entries (populated from `MenuBarLayoutStore.items(in: .hidden)` as placeholders in Slice 4, with an empty-state message when none are stored). Track content width vs. viewport width so left/right scroll chevrons only appear when overflowing, and add a local scroll-wheel bridge if vertical wheel scrolling needs to pan horizontally.

### 4. Auto-dismiss monitors and state sync
When the panel opens:
- Install a global `.leftMouseDown` / `.rightMouseDown` monitor to dismiss on clicks outside both the panel frame and the toggle button frame.
- Install a local `.keyDown` monitor for `Escape` (`keyCode == 53`) to dismiss.
- Remove both monitors in `hide()` and `deinit`.
- Invoke `onDismiss` so `AppDelegate` calls `statusBarController?.setExpanded(false)`.

### 5. macOS 27 `MenuBarAgent` consideration
Slice 4 adds zero new `NSStatusItem`s. `HiddenBarItemViewModel` keeps an `id` field matching `MenuBarLayoutStore` so Slice 5 can drop in `AXUIElement` records while filtering out `AXIdentifier == "menu-bar-overflow-indicator"`.

## Risks / Trade-offs

- **Local vs. global event monitors:** Global mouse monitors require no Accessibility permission for click detection, and ignoring the toggle button's screen rect prevents double-toggling on click.
- **Notch height differences across displays:** Anchoring relative to `visibleFrame.maxY` naturally clears the MacBook notch on built-in displays and the standard menu bar height on external displays.
- **Placeholder content in Slice 4:** Until Slice 5 ships, users see any persisted `hidden` records from `MenuBarLayoutStore` (or a clean empty state hint). This keeps Slice 4 focused, fast, and independently testable.
