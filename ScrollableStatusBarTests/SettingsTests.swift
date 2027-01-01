import XCTest
@testable import ScrollableStatusBar

@MainActor
private final class MockLaunchAtLoginService: LaunchAtLoginControlling {
    var isEnabled: Bool
    var shouldThrow = false

    init(isEnabled: Bool = false) {
        self.isEnabled = isEnabled
    }

    func setEnabled(_ enabled: Bool) throws {
        if shouldThrow {
            throw NSError(domain: "SettingsTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "Mock failure"])
        }
        isEnabled = enabled
    }
}

final class SettingsTests: XCTestCase {
    @MainActor
    func testMoveItemPersistsAcrossReload() {
        let suiteName = "com.psenger.scrollable-statusbar.settings-tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = MenuBarLayoutStore(userDefaults: defaults)
        store.upsert(MenuBarItemRecord(id: "app.one::icon", bundleIdentifier: "app.one", title: "One", section: .visible, order: 0))
        store.upsert(MenuBarItemRecord(id: "app.two::icon", bundleIdentifier: "app.two", title: "Two", section: .hidden, order: 0))

        let login = MockLaunchAtLoginService(isEnabled: false)
        let model = SettingsViewModel(layoutStore: store, loginService: login)

        XCTAssertEqual(model.visibleItems.map(\.id), ["app.one::icon"])
        XCTAssertEqual(model.hiddenItems.map(\.id), ["app.two::icon"])

        model.moveItem(id: "app.one::icon", to: .hidden)
        XCTAssertEqual(model.visibleItems, [])
        XCTAssertEqual(model.hiddenItems.map(\.id), ["app.two::icon", "app.one::icon"])
    }

    @MainActor
    func testLaunchAtLoginToggleAndFailureHandling() {
        let suiteName = "com.psenger.scrollable-statusbar.login-tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = MenuBarLayoutStore(userDefaults: defaults)
        let login = MockLaunchAtLoginService(isEnabled: false)
        let model = SettingsViewModel(layoutStore: store, loginService: login)

        model.setLaunchAtLogin(true)
        XCTAssertTrue(model.launchAtLogin)
        XCTAssertNil(model.statusMessage)

        login.shouldThrow = true
        model.setLaunchAtLogin(false)
        XCTAssertTrue(model.launchAtLogin)
        XCTAssertNotNil(model.statusMessage)
    }
}
