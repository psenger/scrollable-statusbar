import Foundation
import Testing
@testable import ScrollableStatusBar

struct MenuBarLayoutTests {
    private func makeDefaults() -> (UserDefaults, String) {
        let suiteName = "com.psenger.scrollable-statusbar.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        return (defaults, suiteName)
    }

    @Test func togglePresentationReflectsExpandedState() {
        let collapsed = TogglePresentation(isExpanded: false)
        #expect(collapsed.symbolName == "chevron.left")
        #expect(collapsed.isExpanded == false)

        let expanded = TogglePresentation(isExpanded: true)
        #expect(expanded.symbolName == "chevron.down")
        #expect(expanded.isExpanded == true)
    }

    @Test func storePersistsAndReloadsSectionAndOrder() {
        let (defaults, suiteName) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = MenuBarLayoutStore(userDefaults: defaults)
        store.upsert(MenuBarItemRecord(id: "wifi", bundleIdentifier: "com.apple.wifi", title: "Wi-Fi", section: .visible, order: 0))
        store.upsert(MenuBarItemRecord(id: "battery", bundleIdentifier: "com.apple.battery", title: "Battery", section: .visible, order: 1))
        store.upsert(MenuBarItemRecord(id: "vpn", bundleIdentifier: "io.tailscale", title: "VPN", section: .hidden, order: 0))

        store.moveItem(id: "battery", to: .hidden, at: 0)

        let reloaded = MenuBarLayoutStore(userDefaults: defaults)
        #expect(reloaded.items(in: .visible).map(\.id) == ["wifi"])
        #expect(reloaded.items(in: .hidden).map(\.id) == ["battery", "vpn"])
        #expect(reloaded.items(in: .hidden).map(\.order) == [0, 1])
    }

    @Test func upsertUpdatesExistingRecordWithoutDuplicates() {
        let (defaults, suiteName) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let store = MenuBarLayoutStore(userDefaults: defaults)
        store.upsert(MenuBarItemRecord(id: "stats", title: "Stats", section: .visible, order: 0))
        store.upsert(MenuBarItemRecord(id: "stats", title: "Stats Pro", section: .hidden, order: 2))

        let all = store.loadItems()
        #expect(all.count == 1)
        #expect(all[0].title == "Stats Pro")
        #expect(all[0].section == .hidden)
        #expect(all[0].order == 2)
    }

    @Test func storeRecoversSafelyFromCorruptPayload() {
        let (defaults, suiteName) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suiteName) }

        defaults.set(Data("not-json".utf8), forKey: MenuBarLayoutStore.storageKey)
        let store = MenuBarLayoutStore(userDefaults: defaults)
        #expect(store.loadItems().isEmpty)
    }
}
