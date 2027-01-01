import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?
    private var hiddenBarController: HiddenBarPanelController?
    private let layoutStore = MenuBarLayoutStore()
    private let permissionChecker: any PermissionChecking = LivePermissionChecker()
    private let onboardingState = OnboardingState()
    private var permissionsWindowController: PermissionsWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        hiddenBarController = HiddenBarPanelController(
            onDismiss: { [weak self] in
                self?.statusBarController?.setExpanded(false)
            },
            onItemActivate: { _, _ in
                // Slice 5 forwards left/right clicks via AXUIElement.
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
                let items = self.layoutStore.items(in: .hidden).map { record in
                    HiddenBarItemViewModel(
                        id: record.id,
                        title: record.title,
                        subtitle: record.bundleIdentifier
                    )
                }
                self.hiddenBarController?.show(anchoredTo: button, items: items)
            } else {
                self.hiddenBarController?.hide(notify: false)
            }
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
