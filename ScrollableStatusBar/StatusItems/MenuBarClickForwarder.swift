import ApplicationServices
import CoreGraphics

@MainActor
final class MenuBarClickForwarder {
    func forward(_ clickType: HiddenBarClickType, to item: DiscoveredMenuBarItem) {
        switch clickType {
        case .left:
            let result = AXUIElementPerformAction(item.element, kAXPressAction as CFString)
            if result != .success {
                postMouseClick(at: item.frame.centerPoint, rightClick: false)
            }
        case .right:
            let showMenu = AXUIElementPerformAction(item.element, "AXShowMenu" as CFString)
            if showMenu != .success {
                let press = AXUIElementPerformAction(item.element, kAXPressAction as CFString)
                if press != .success {
                    postMouseClick(at: item.frame.centerPoint, rightClick: true)
                }
            }
        }
    }

    private func postMouseClick(at point: CGPoint, rightClick: Bool) {
        guard point != .zero, let source = CGEventSource(stateID: .hidSystemState) else { return }
        let downType: CGEventType = rightClick ? .rightMouseDown : .leftMouseDown
        let upType: CGEventType = rightClick ? .rightMouseUp : .leftMouseUp
        let button: CGMouseButton = rightClick ? .right : .left

        let down = CGEvent(mouseEventSource: source, mouseType: downType, mouseCursorPosition: point, mouseButton: button)
        let up = CGEvent(mouseEventSource: source, mouseType: upType, mouseCursorPosition: point, mouseButton: button)
        down?.post(tap: .cghidEventTap)
        up?.post(tap: .cghidEventTap)
    }
}

private extension CGRect {
    var centerPoint: CGPoint {
        guard width > 0, height > 0 else { return .zero }
        return CGPoint(x: midX, y: midY)
    }
}
