# ADR-0001: Handling the macOS 27 `MenuBarAgent` Native Overflow Chevron (`»`)

- **Status:** Accepted
- **Date:** 2027-01-01
- **Environment Verified:** macOS 27.3.1 (Build `26C91`), Apple Silicon (`arm64`), SIP enabled

## Context

During Slice 3 testing on macOS 27.3.1 (`26C91`), a double right-facing chevron (`»`) appeared at the right-hand end of the menu bar. Initial assumptions pointed to a third-party menu bar app (CMUX), but rebooting and inspecting system binaries confirmed it is a native macOS 27 system control.

Scrollable StatusBar must coexist with this native behavior without disabling system services, weakening SIP, or relying on undocumented flags.

## Verified Findings

1. **Owner:** The `»` overflow chevron is owned by `com.apple.MenuBarAgent` (`/System/Library/CoreServices/MenuBarAgent.app`, `CFBundleVersion` `97.2.11`), **not** CMUX.
   - Inspecting `/Applications/cmux.app/Contents/MacOS/cmux` shows only `So12NSStatusItemC`; it has no `menu-bar-overflow-indicator`, `chevron.forward.2`, or `MenuBarAgent` references.
2. **Implementation details** (from the `MenuBarAgent` binary):
   - Core component: `_TtC11MenuBarCore24MenuBarOverflowComponent`
   - Layout passes: `ResolveOverflowGroupsPass`, `AssignCollapsedOverflowFramesPass`, `allowsOverflow`, `minimumItemsForOverflow`
   - Accessibility identifiers: `menu-bar-overflow-indicator` / `menu-bar-overflow-indicator-expanded`
   - Accessibility labels: `"Show Hidden Menu Bar Items"` / `"Hide Menu Bar Items"`
   - SF Symbols: `chevron.forward.2` and `chevron.backward.2`
   - Telemetry keys: `com.apple.ec.MenuBar.overflow.indicatorShown`, `com.apple.ec.MenuBar.overflow.expanded`
   - Status bar hosting: registers `com.apple.appkit.status-items` and `com.apple.MenuBarAgent.MenuBarItemServer` (unified menu bar surface).
3. **Configuration & preferences:**
   - Embedded `MenuBarCore.DefaultsKVO` keys are limited to `TrailingItemPreferredPositions`, `ShowSoftwareNotch`, `EnableStatusItemEventForwarding`, `EmulateCenterHUD`, and `DisableCenterHUD`.
   - There is **no** supported `defaults` key or user preference to independently disable `menu-bar-overflow-indicator`.
4. **Feature flags:**
   - `/System/Library/LaunchAgents/com.apple.MenuBarAgent.plist` is gated by `#IfFeatureFlagDisabled` → `MenuBar/MenuBarQFA`. Disabling `MenuBarQFA` disables `MenuBarAgent` itself and breaks the menu bar.
   - `/System/Library/FeatureFlags/Domain/MenuBar.plist` defines three `FeatureComplete` flags: `LiveActivitiesQFA`, `MenuBarQFA`, and `Overflow`.
   - `/Library/Preferences/FeatureFlags/Domain/` does not exist by default. Overriding `MenuBar/Overflow` is **untested and speculative** (may be ignored, clip icons behind the notch, or break on OS updates).

## Decision

1. **Do not attempt to disable `MenuBarAgent`, SIP, or undocumented feature flags.**
2. **Keep the native overflow chevron hidden by keeping the visible menu bar footprint lean** — limiting the number and width of visible status bar items so they do not overflow the available horizontal space.
3. **Add zero extra `NSStatusItem`s** beyond Slice 3's toggle button and divider; render hidden icons inside our floating, scrollable panel (`Slice 4`).
4. **Use `AXUIElement` instead of `CGWindowList` layer 25** for item discovery (`Slice 5`), and **explicitly filter out `AXIdentifier == "menu-bar-overflow-indicator"`** so Apple's overflow button is never treated as a third-party app icon.

## Alternatives Rejected

- **Disabling `com.apple.MenuBarAgent` or `MenuBar/MenuBarQFA`:** Breaks system and third-party menu bar rendering, accessibility, and event handling; blocked by SIP.
- **Overriding `MenuBar/Overflow` in `/Library/Preferences/FeatureFlags/Domain/MenuBar.plist`:** Undocumented, unverified on `26C91`, risks silent clipping behind the MacBook notch, and is not guaranteed to survive macOS updates.
- **Modifying system bundles or disabling SIP:** Unsafe, unsupported, and reverted by OS updates.

## Consequences

- **Positive:** Fully supported, survives reboots and macOS updates, preserves normal menu bar functionality, and prevents Scrollable StatusBar from fighting macOS 27's unified menu bar.
- **Negative / Trade-off:** Users who still want the `»` chevron gone must move or remove enough visible menu bar items so the remaining items fit without overflowing.
- **Follow-up:** Enforce the `menu-bar-overflow-indicator` exclusion filter in Slice 5 (`icon-capture-and-click-forwarding`).
