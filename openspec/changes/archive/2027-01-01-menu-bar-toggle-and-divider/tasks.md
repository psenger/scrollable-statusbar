# Tasks

## 1. Layout Persistence & Toggle State

- [x] 1.1 Create `ScrollableStatusBar/MenuBar/MenuBarLayoutStore.swift` defining `StatusItemSection` (`visible`, `hidden`), `MenuBarItemRecord` (`Codable`, `Equatable`, `Identifiable`), `TogglePresentation`, and `MenuBarLayoutStore` backed by JSON-encoded `Codable` data in injected `UserDefaults`
- [x] 1.2 Create `ScrollableStatusBarTests/MenuBarLayoutTests.swift` covering `Codable` persistence round-trip, section moves, reordering, duplicate-ID upsert behavior, corrupt-data recovery, and `TogglePresentation` states

## 2. Menu Bar Controls & Integration

- [x] 2.1 Create `ScrollableStatusBar/MenuBar/StatusBarController.swift` managing the divider (`com.psenger.scrollable-statusbar.divider`) and toggle (`com.psenger.scrollable-statusbar.toggle`) `NSStatusItem`s with left-click toggle, right-click/control-click app menu, `isExpanded` visual updates, and `autosaveName` persistence
- [x] 2.2 Update `ScrollableStatusBar/AppDelegate.swift` to delegate status bar items to `StatusBarController` while preserving **Permissions…** and **Quit Scrollable StatusBar**
- [x] 2.3 Register all new source and test files in `ScrollableStatusBar.xcodeproj/project.pbxproj`

## 3. Verification

- [x] 3.1 Run `make test` and verify all unit tests pass
- [x] 3.2 Run `make build` and verify the Release app bundle compiles cleanly

## Workflow follow-up

- Interactively verify `make run`: confirm left-click flips the arrow between `chevron.left` and `chevron.down`, right-click opens the app menu, and `⌘ + drag` repositions both icons cleanly.
- Archive the change with `/openspec-archive-change` after review.
