import AppKit
import SwiftUI

@MainActor
final class PermissionsWindowController: NSWindowController {
    private let viewModel: PermissionsViewModel
    private let onComplete: () -> Void
    nonisolated(unsafe) private var activationObserver: NSObjectProtocol?

    init(checker: any PermissionChecking, onComplete: @escaping () -> Void) {
        self.viewModel = PermissionsViewModel(checker: checker)
        self.onComplete = onComplete

        let hostingController = NSHostingController(
            rootView: PermissionsView(
                viewModel: viewModel,
                onContinue: {
                    onComplete()
                }
            )
        )

        let window = NSWindow(contentViewController: hostingController)
        window.title = "\(AppInfo.displayName) Setup"
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()

        super.init(window: window)

        activationObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.window?.isVisible == true else { return }
                self.viewModel.refresh()
            }
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        if let activationObserver {
            NotificationCenter.default.removeObserver(activationObserver)
        }
    }

    func presentWindow() {
        viewModel.refresh()
        window?.center()
        showWindow(nil)
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    func closeWindow() {
        window?.close()
    }
}
