import AppKit

@MainActor
final class StatusBarController: NSObject, NSMenuDelegate {
    static let toggleAutosaveName = "com.psenger.scrollable-statusbar.toggle"
    static let dividerAutosaveName = "com.psenger.scrollable-statusbar.divider"

    private let dividerItem: NSStatusItem
    private let toggleItem: NSStatusItem
    private let appMenu: NSMenu
    private let onToggle: (Bool) -> Void

    private(set) var isExpanded = false

    init(appMenu: NSMenu, onToggle: @escaping (Bool) -> Void) {
        self.appMenu = appMenu
        self.onToggle = onToggle

        // Create divider first so on first launch the toggle appears to its left.
        self.dividerItem = NSStatusBar.system.statusItem(withLength: 12)
        self.dividerItem.autosaveName = Self.dividerAutosaveName

        self.toggleItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        self.toggleItem.autosaveName = Self.toggleAutosaveName

        super.init()

        self.appMenu.delegate = self
        configureDivider()
        configureToggle()
    }

    func setExpanded(_ expanded: Bool) {
        isExpanded = expanded
        applyTogglePresentation()
    }

    var toggleButton: NSStatusBarButton? {
        toggleItem.button
    }

    private func configureDivider() {
        guard let button = dividerItem.button else { return }
        let image = NSImage(size: NSSize(width: 4, height: 18), flipped: false) { rect in
            NSColor.labelColor.withAlphaComponent(0.45).setFill()
            let barRect = NSRect(x: rect.midX - 0.75, y: 2, width: 1.5, height: rect.height - 4)
            NSBezierPath(roundedRect: barRect, xRadius: 0.75, yRadius: 0.75).fill()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "\(AppInfo.displayName) Divider"
        button.image = image
        button.toolTip = "Command-drag to separate Visible and Hidden icons"
        button.isEnabled = false
    }

    private func configureToggle() {
        guard let button = toggleItem.button else { return }
        button.target = self
        button.action = #selector(handleToggleClick)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        button.toolTip = "Click to toggle hidden icons • Right-click for menu"
        applyTogglePresentation()
    }

    private func applyTogglePresentation() {
        guard let button = toggleItem.button else { return }
        let presentation = TogglePresentation(isExpanded: isExpanded)
        let image = NSImage(
            systemSymbolName: presentation.symbolName,
            accessibilityDescription: presentation.accessibilityLabel
        )
        image?.isTemplate = true
        button.image = image
        button.setAccessibilityLabel(presentation.accessibilityLabel)
    }

    @objc private func handleToggleClick() {
        let event = NSApp.currentEvent
        let isRightClick = event?.type == .rightMouseUp
            || (event?.modifierFlags.contains(.control) == true)

        if isRightClick {
            presentAppMenu()
            return
        }

        setExpanded(!isExpanded)
        onToggle(isExpanded)
    }

    private func presentAppMenu() {
        toggleItem.menu = appMenu
        toggleItem.button?.performClick(nil)
    }

    func menuDidClose(_ menu: NSMenu) {
        if menu === appMenu {
            toggleItem.menu = nil
        }
    }
}
