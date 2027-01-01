import AppKit
import SwiftUI

@MainActor
final class HiddenBarPanelController {
    private var panel: NSPanel?
    nonisolated(unsafe) private var globalMouseMonitor: Any?
    nonisolated(unsafe) private var localKeyMonitor: Any?
    private var anchorRectInScreen: CGRect = .zero

    private let onDismiss: () -> Void
    private let onItemActivate: (HiddenBarItemViewModel, HiddenBarClickType) -> Void

    init(
        onDismiss: @escaping () -> Void,
        onItemActivate: @escaping (HiddenBarItemViewModel, HiddenBarClickType) -> Void
    ) {
        self.onDismiss = onDismiss
        self.onItemActivate = onItemActivate
    }

    deinit {
        if let monitor = globalMouseMonitor {
            NSEvent.removeMonitor(monitor)
        }
        if let monitor = localKeyMonitor {
            NSEvent.removeMonitor(monitor)
        }
    }

    var isVisible: Bool {
        panel?.isVisible ?? false
    }

    func show(anchoredTo button: NSStatusBarButton, items: [HiddenBarItemViewModel]) {
        let anchorRect = screenRect(for: button)
        anchorRectInScreen = anchorRect

        let targetScreen = screen(containing: anchorRect) ?? NSScreen.main
        let visibleFrame = targetScreen?.visibleFrame ?? CGRect(x: 0, y: 0, width: 1280, height: 800)

        let estimatedWidth = HiddenBarView.estimatedContentWidth(for: items.count)
        let layout = HiddenBarGeometry.panelLayout(
            anchorRect: anchorRect,
            visibleFrame: visibleFrame,
            contentWidth: estimatedWidth
        )

        let rootView = HiddenBarView(
            items: items,
            showsScrollChevrons: layout.showsScrollChevrons
        ) { [weak self] item, clickType in
            guard let self else { return }
            self.hide(notify: true)
            self.onItemActivate(item, clickType)
        }

        let targetPanel = panel ?? makePanel()
        targetPanel.contentView = NSHostingView(rootView: rootView)
        targetPanel.setFrame(layout.frame, display: true)
        targetPanel.orderFrontRegardless()
        panel = targetPanel

        installMonitors()
    }

    func hide(notify: Bool = false) {
        removeMonitors()
        let wasVisible = panel?.isVisible ?? false
        panel?.orderOut(nil)
        if notify && wasVisible {
            onDismiss()
        }
    }

    private func makePanel() -> NSPanel {
        let panel = NSPanel(
            contentRect: CGRect(x: 0, y: 0, width: HiddenBarGeometry.defaultMinWidth, height: HiddenBarGeometry.defaultHeight),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .statusBar
        panel.isFloatingPanel = true
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        return panel
    }

    private func screenRect(for button: NSStatusBarButton) -> CGRect {
        guard let window = button.window else {
            return CGRect(x: 0, y: 0, width: 24, height: 24)
        }
        return window.convertToScreen(button.convert(button.bounds, to: nil))
    }

    private func screen(containing rect: CGRect) -> NSScreen? {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        return NSScreen.screens.first { $0.frame.contains(center) }
            ?? NSScreen.screens.first { $0.frame.intersects(rect) }
    }

    private func installMonitors() {
        removeMonitors()

        globalMouseMonitor = NSEvent.addGlobalMonitorForEvents(
            matching: [.leftMouseDown, .rightMouseDown]
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, let panel = self.panel, panel.isVisible else { return }
                let mouseLocation = NSEvent.mouseLocation
                if !panel.frame.contains(mouseLocation) && !self.anchorRectInScreen.contains(mouseLocation) {
                    self.hide(notify: true)
                }
            }
        }

        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.keyCode == 53 { // Escape
                self?.hide(notify: true)
                return nil
            }
            return event
        }
    }

    private func removeMonitors() {
        if let monitor = globalMouseMonitor {
            NSEvent.removeMonitor(monitor)
            globalMouseMonitor = nil
        }
        if let monitor = localKeyMonitor {
            NSEvent.removeMonitor(monitor)
            localKeyMonitor = nil
        }
    }
}
