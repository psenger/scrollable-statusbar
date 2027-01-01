import AppKit
import ApplicationServices

public enum MenuBarDiscoveryFilter {
    public static let excludedAXIdentifiers: Set<String> = [
        "menu-bar-overflow-indicator",
        "menu-bar-overflow-indicator-expanded",
    ]

    public static func shouldInclude(
        axIdentifier: String?,
        ownerBundleIdentifier: String?,
        ownerPID: pid_t,
        selfBundleIdentifier: String = AppInfo.bundleIdentifier,
        selfPID: pid_t = ProcessInfo.processInfo.processIdentifier
    ) -> Bool {
        if ownerPID == selfPID {
            return false
        }
        if ownerBundleIdentifier == selfBundleIdentifier {
            return false
        }
        if let axIdentifier, excludedAXIdentifiers.contains(axIdentifier) {
            return false
        }
        return true
    }

    public static func stableRecordID(
        ownerBundleIdentifier: String?,
        axIdentifier: String?,
        title: String
    ) -> String {
        let owner = (ownerBundleIdentifier?.isEmpty == false ? ownerBundleIdentifier! : "unknown")
        let suffixSource: String
        if let axIdentifier, !axIdentifier.isEmpty {
            suffixSource = axIdentifier
        } else if !title.isEmpty {
            suffixSource = title
        } else {
            suffixSource = "status-item"
        }
        let normalizedSuffix = suffixSource
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "-")
        return "\(owner)::\(normalizedSuffix)"
    }
}

struct DiscoveredMenuBarItem {
    let id: String
    let title: String
    let bundleIdentifier: String?
    let ownerPID: pid_t
    let axIdentifier: String?
    let frame: CGRect
    let element: AXUIElement
}

@MainActor
final class MenuBarDiscoveryService {
    func discoverItems() -> [DiscoveredMenuBarItem] {
        guard AXIsProcessTrusted() else { return [] }

        var results: [DiscoveredMenuBarItem] = []
        var seenIDs: Set<String> = []
        let selfPID = ProcessInfo.processInfo.processIdentifier

        for app in NSWorkspace.shared.runningApplications where app.activationPolicy != .prohibited {
            let pid = app.processIdentifier
            let bundleID = app.bundleIdentifier
            if !MenuBarDiscoveryFilter.shouldInclude(
                axIdentifier: nil,
                ownerBundleIdentifier: bundleID,
                ownerPID: pid,
                selfPID: selfPID
            ) {
                continue
            }

            let appElement = AXUIElementCreateApplication(pid)
            var extrasBarRef: CFTypeRef?
            let err = AXUIElementCopyAttributeValue(
                appElement,
                "AXExtrasMenuBar" as CFString,
                &extrasBarRef
            )
            guard err == .success, let extrasBar = extrasBarRef else { continue }
            guard CFGetTypeID(extrasBar) == AXUIElementGetTypeID() else { continue }
            let barElement = unsafeBitCast(extrasBar, to: AXUIElement.self)

            var childrenRef: CFTypeRef?
            guard AXUIElementCopyAttributeValue(
                barElement,
                kAXChildrenAttribute as CFString,
                &childrenRef
            ) == .success,
            let children = childrenRef as? [AXUIElement] else {
                continue
            }

            for child in children {
                collectItems(
                    from: child,
                    app: app,
                    into: &results,
                    seenIDs: &seenIDs
                )
            }
        }

        return results.sorted { $0.frame.minX < $1.frame.minX }
    }

    private func collectItems(
        from element: AXUIElement,
        app: NSRunningApplication,
        into results: inout [DiscoveredMenuBarItem],
        seenIDs: inout Set<String>
    ) {
        let axIdentifier = copyStringAttribute(element, name: "AXIdentifier")
        let bundleID = app.bundleIdentifier
        let pid = app.processIdentifier

        guard MenuBarDiscoveryFilter.shouldInclude(
            axIdentifier: axIdentifier,
            ownerBundleIdentifier: bundleID,
            ownerPID: pid
        ) else {
            return
        }

        let role = copyStringAttribute(element, name: kAXRoleAttribute)
        if role == (kAXGroupRole as String) {
            var nestedRef: CFTypeRef?
            if AXUIElementCopyAttributeValue(
                element,
                kAXChildrenAttribute as CFString,
                &nestedRef
            ) == .success,
            let nested = nestedRef as? [AXUIElement] {
                for child in nested {
                    collectItems(from: child, app: app, into: &results, seenIDs: &seenIDs)
                }
            }
            return
        }

        let rawTitle = copyStringAttribute(element, name: kAXTitleAttribute)
            ?? copyStringAttribute(element, name: kAXDescriptionAttribute)
            ?? app.localizedName
            ?? "Item"
        let title = rawTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayTitle = title.isEmpty ? (app.localizedName ?? "Item") : title

        let id = MenuBarDiscoveryFilter.stableRecordID(
            ownerBundleIdentifier: bundleID,
            axIdentifier: axIdentifier,
            title: displayTitle
        )
        guard seenIDs.insert(id).inserted else { return }

        let frame = copyFrame(element)
        results.append(
            DiscoveredMenuBarItem(
                id: id,
                title: displayTitle,
                bundleIdentifier: bundleID,
                ownerPID: pid,
                axIdentifier: axIdentifier,
                frame: frame,
                element: element
            )
        )
    }

    private func copyStringAttribute(_ element: AXUIElement, name: String) -> String? {
        var value: CFTypeRef?
        let status = AXUIElementCopyAttributeValue(element, name as CFString, &value)
        guard status == .success, let string = value as? String else { return nil }
        return string
    }

    private func copyFrame(_ element: AXUIElement) -> CGRect {
        var positionValue: CFTypeRef?
        var sizeValue: CFTypeRef?
        var position = CGPoint.zero
        var size = CGSize.zero

        if AXUIElementCopyAttributeValue(element, kAXPositionAttribute as CFString, &positionValue) == .success,
           let axPos = positionValue,
           CFGetTypeID(axPos) == AXValueGetTypeID() {
            let typed = unsafeBitCast(axPos, to: AXValue.self)
            AXValueGetValue(typed, .cgPoint, &position)
        }

        if AXUIElementCopyAttributeValue(element, kAXSizeAttribute as CFString, &sizeValue) == .success,
           let axSize = sizeValue,
           CFGetTypeID(axSize) == AXValueGetTypeID() {
            let typed = unsafeBitCast(axSize, to: AXValue.self)
            AXValueGetValue(typed, .cgSize, &size)
        }

        return CGRect(origin: position, size: size)
    }
}
