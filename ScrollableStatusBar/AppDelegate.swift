import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusBarController: StatusBarController?
    private let layoutStore = MenuBarLayoutStore()
    private let permissionChecker: any PermissionChecking = LivePermissionChecker()
    private let onboardingState = OnboardingState()
    private var permissionsWindowController: PermissionsWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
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

        statusBarController = StatusBarController(appMenu: menu) { _ in
            // Slice 4 connects this callback to the floating scrollable hidden bar.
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
