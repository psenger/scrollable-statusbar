import AppKit
import SwiftUI

@MainActor
final class SettingsWindowController: NSWindowController {
    private let viewModel: SettingsViewModel

    init(
        layoutStore: MenuBarLayoutStore,
        loginService: any LaunchAtLoginControlling = SMAppLaunchAtLoginService(),
        onOpenPermissions: @escaping () -> Void,
        onRefreshDiscovery: @escaping () -> Void
    ) {
        let model = SettingsViewModel(layoutStore: layoutStore, loginService: loginService)
        self.viewModel = model

        let rootView = SettingsView(
            viewModel: model,
            onOpenPermissions: onOpenPermissions,
            onRefreshDiscovery: onRefreshDiscovery
        )

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 640, height: 460),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "\(AppInfo.displayName) Settings"
        window.center()
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: rootView)

        super.init(window: window)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func presentWindow(refresh: () -> Void) {
        refresh()
        viewModel.reloadItems()
        window?.center()
        showWindow(nil)
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}
