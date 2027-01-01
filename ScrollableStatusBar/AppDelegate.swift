import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?
    private var hiddenBarController: HiddenBarPanelController?
    private let layoutStore = MenuBarLayoutStore()
    private let permissionChecker: any PermissionChecking = LivePermissionChecker()
    private let onboardingState = OnboardingState()
    private let discoveryService = MenuBarDiscoveryService()
    private let clickForwarder = MenuBarClickForwarder()
    private var snapshotService: StatusItemSnapshotService?
    private var discoveredByID: [String: DiscoveredMenuBarItem] = [:]
    private var permissionsWindowController: PermissionsWindowController?
    private var settingsWindowController: SettingsWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        snapshotService = StatusItemSnapshotService(permissionChecker: permissionChecker)
        hiddenBarController = HiddenBarPanelController(
            onDismiss: { [weak self] in
                self?.statusBarController?.setExpanded(false)
            },
            onItemActivate: { [weak self] item, clickType in
                guard let self, let discovered = self.discoveredByID[item.id] else { return }
                self.clickForwarder.forward(clickType, to: discovered)
            }
        )
        setupStatusBar()

        let snapshot = permissionChecker.currentSnapshot()
        if onboardingState.shouldPresentOnLaunch(snapshot: snapshot) {
            openPermissions()
        }
    }

    private func setupStatusBar() {
        let menu = NSMenu()
        menu.addItem(
            withTitle: AppInfo.displayName,
            action: nil,
            keyEquivalent: ""
        ).isEnabled = false
        menu.addItem(.separator())

        let settingsItem = NSMenuItem(
            title: "Settings…",
            action: #selector(openSettings),
            keyEquivalent: ","
        )
        settingsItem.target = self
        menu.addItem(settingsItem)

        let permissionsItem = NSMenuItem(
            title: "Permissions…",
            action: #selector(openPermissions),
            keyEquivalent: ""
        )
        permissionsItem.target = self
        menu.addItem(permissionsItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(
            title: "Quit \(AppInfo.displayName)",
            action: #selector(quitApp),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)

        statusBarController = StatusBarController(appMenu: menu) { [weak self] isExpanded in
            guard let self else { return }
            if isExpanded, let button = self.statusBarController?.toggleButton {
                self.openHiddenBar(anchoredTo: button)
            } else {
                self.hiddenBarController?.hide(notify: false)
            }
        }
    }

    private func syncDiscoveredItems() {
        let discovered = discoveryService.discoverItems()
        discoveredByID = Dictionary(uniqueKeysWithValues: discovered.map { ($0.id, $0) })

        let existingRecords = Dictionary(uniqueKeysWithValues: layoutStore.loadItems().map { ($0.id, $0) })
        var nextHiddenOrder = (layoutStore.items(in: .hidden).map(\.order).max() ?? -1) + 1
        for item in discovered where existingRecords[item.id] == nil {
            layoutStore.upsert(
                MenuBarItemRecord(
                    id: item.id,
                    bundleIdentifier: item.bundleIdentifier,
                    title: item.title,
                    section: .hidden,
                    order: nextHiddenOrder
                )
            )
            nextHiddenOrder += 1
        }
    }

    private func openHiddenBar(anchoredTo button: NSStatusBarButton) {
        syncDiscoveredItems()

        let hiddenRecords = layoutStore.items(in: .hidden)
        let activeHidden = hiddenRecords.compactMap { discoveredByID[$0.id] }
        let placeholderModels = hiddenRecords.map { record in
            HiddenBarItemViewModel(
                id: record.id,
                title: record.title,
                subtitle: record.bundleIdentifier,
                image: discoveredByID[record.id].flatMap { snapshotService?.fallbackIcon(for: $0) },
                isSnapshot: false
            )
        }

        hiddenBarController?.show(anchoredTo: button, items: placeholderModels)

        guard let snapshotService, !activeHidden.isEmpty else { return }
        Task { @MainActor [weak self] in
            let images = await snapshotService.captureSnapshots(for: activeHidden)
            guard let self, self.hiddenBarController?.isVisible == true else { return }
            let updatedModels = hiddenRecords.map { record in
                let captured = images[record.id]
                return HiddenBarItemViewModel(
                    id: record.id,
                    title: record.title,
                    subtitle: record.bundleIdentifier,
                    image: captured?.image,
                    isSnapshot: captured?.isSnapshot ?? false
                )
            }
            self.hiddenBarController?.show(anchoredTo: button, items: updatedModels)
        }
    }

    @objc private func openSettings() {
        if settingsWindowController == nil {
            settingsWindowController = SettingsWindowController(
                layoutStore: layoutStore,
                onOpenPermissions: { [weak self] in
                    self?.openPermissions()
                },
                onRefreshDiscovery: { [weak self] in
                    self?.syncDiscoveredItems()
                }
            )
        }
        settingsWindowController?.presentWindow { [weak self] in
            self?.syncDiscoveredItems()
        }
    }

    @objc private func openPermissions() {
        if permissionsWindowController == nil {
            permissionsWindowController = PermissionsWindowController(
                checker: permissionChecker,
                onComplete: { [weak self] in
                    guard let self else { return }
                    self.onboardingState.markCompleted()
                    self.permissionsWindowController?.closeWindow()
                }
            )
        }
        permissionsWindowController?.presentWindow()
    }

    @objc private func quitApp() {
        NSApp.terminate(nil)
    }
}
