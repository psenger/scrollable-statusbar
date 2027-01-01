import XCTest
@testable import ScrollableStatusBar

final class MenuBarDiscoveryTests: XCTestCase {
    func testExcludesMacOS27OverflowIndicatorIdentifiers() {
        XCTAssertFalse(
            MenuBarDiscoveryFilter.shouldInclude(
                axIdentifier: "menu-bar-overflow-indicator",
                ownerBundleIdentifier: "com.apple.MenuBarAgent",
                ownerPID: 99999
            )
        )
        XCTAssertFalse(
            MenuBarDiscoveryFilter.shouldInclude(
                axIdentifier: "menu-bar-overflow-indicator-expanded",
                ownerBundleIdentifier: "com.apple.MenuBarAgent",
                ownerPID: 99999
            )
        )
    }

    func testExcludesOwnAppByBundleIDAndPID() {
        XCTAssertFalse(
            MenuBarDiscoveryFilter.shouldInclude(
                axIdentifier: "some-item",
                ownerBundleIdentifier: AppInfo.bundleIdentifier,
                ownerPID: 99999
            )
        )
        XCTAssertFalse(
            MenuBarDiscoveryFilter.shouldInclude(
                axIdentifier: "some-item",
                ownerBundleIdentifier: "com.example.other",
                ownerPID: ProcessInfo.processInfo.processIdentifier
            )
        )
    }

    func testIncludesThirdPartyStatusItem() {
        XCTAssertTrue(
            MenuBarDiscoveryFilter.shouldInclude(
                axIdentifier: "com.example.app.status",
                ownerBundleIdentifier: "com.example.app",
                ownerPID: 99999
            )
        )
    }

    func testStableRecordIDIsDeterministic() {
        let first = MenuBarDiscoveryFilter.stableRecordID(
            ownerBundleIdentifier: "com.example.app",
            axIdentifier: nil,
            title: "My Status Icon"
        )
        let second = MenuBarDiscoveryFilter.stableRecordID(
            ownerBundleIdentifier: "com.example.app",
            axIdentifier: nil,
            title: "My Status Icon"
        )
        XCTAssertEqual(first, second)
        XCTAssertEqual(first, "com.example.app::My-Status-Icon")
    }
}
