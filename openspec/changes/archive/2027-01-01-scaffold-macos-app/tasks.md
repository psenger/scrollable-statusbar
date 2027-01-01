# Tasks

## 1. App Source & Metadata

- [x] 1.1 Create `ScrollableStatusBar/Info.plist` with `LSUIElement = true`, `CFBundleDisplayName = Scrollable StatusBar`, `CFBundleIdentifier = com.psenger.scrollable-statusbar`, and `LSMinimumSystemVersion = 26.0`, and verify with `plutil -lint ScrollableStatusBar/Info.plist`
- [x] 1.2 Create `ScrollableStatusBar/AppInfo.swift` defining `displayName`, `bundleIdentifier`, and `minimumOSVersion`, plus `ScrollableStatusBar/AppDelegate.swift` displaying a menu bar `NSStatusItem` with an SF Symbol icon and a **Quit** menu item, and `ScrollableStatusBar/ScrollableStatusBarApp.swift` using `@main` + `@NSApplicationDelegateAdaptor(AppDelegate.self)`
- [x] 1.3 Create `ScrollableStatusBarTests/AppInfoTests.swift` testing `AppInfo` constants against the bundle identity contract

## 2. Xcode Project & Shared Scheme

- [x] 2.1 Create `ScrollableStatusBar.xcodeproj` (macOS 26.0, `arm64`, Swift 6, `ENABLE_APP_SANDBOX = NO`) with `ScrollableStatusBar` app target, `ScrollableStatusBarTests` unit test target, embedded `Resources/AppIcon/AppIcon.icns`, and shared scheme `ScrollableStatusBar.xcodeproj/xcshareddata/xcschemes/ScrollableStatusBar.xcscheme`
- [x] 2.2 Verify project structure and schemes with `xcodebuild -list -project ScrollableStatusBar.xcodeproj`

## 3. Build, Test, Package & Documentation Verification

- [x] 3.1 Run `make test` and verify `ScrollableStatusBarTests` builds and exits 0
- [x] 3.2 Run `make build` and verify `build/Scrollable StatusBar.app/Contents/Info.plist`, `Contents/Resources/AppIcon.icns`, and `arm64` slice via `lipo -verify_arch arm64`
- [x] 3.3 Run `make dmg` and verify `build/ScrollableStatusBar-0.1.0.dmg` is created
- [x] 3.4 Update `README.md` status section and badge to reflect that the scaffolded macOS app builds and tests locally, and verify all relative links remain valid

## Workflow follow-up

- Test launching the built app interactively via `make run` to confirm no Dock icon appears and Quit exits cleanly.
- Archive the change with `/openspec-archive-change` once review is complete.
