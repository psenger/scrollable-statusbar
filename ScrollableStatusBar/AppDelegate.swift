import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private let permissionChecker: any PermissionChecking = LivePermissionChecker()
    private let onboardingState = OnboardingState()
    private var permissionsWindowController: PermissionsWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        setupStatusItem()

        let snapshot = permissionChecker.currentSnapshot()
        if onboardingState.shouldPresentOnLaunch(snapshot: snapshot) {
            openPermissions()
        }
    }

    private func setupStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            button.image = NSImage(
                systemSymbolName: "chevron.left.circle",
                accessibilityDescription: AppInfo.displayName
            )
            button.image?.isTemplate = true
        }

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

        item.menu = menu
        statusItem = item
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
