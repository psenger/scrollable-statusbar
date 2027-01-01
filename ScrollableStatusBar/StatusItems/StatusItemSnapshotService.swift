import AppKit
import ScreenCaptureKit

@MainActor
final class StatusItemSnapshotService {
    private let permissionChecker: any PermissionChecking

    init(permissionChecker: any PermissionChecking) {
        self.permissionChecker = permissionChecker
    }

    func fallbackIcon(for item: DiscoveredMenuBarItem) -> NSImage? {
        if let app = NSRunningApplication(processIdentifier: item.ownerPID) {
            return app.icon
        }
        if let bundleID = item.bundleIdentifier,
           let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
            return NSWorkspace.shared.icon(forFile: url.path)
        }
        return nil
    }

    func captureSnapshots(for items: [DiscoveredMenuBarItem]) async -> [String: (image: NSImage, isSnapshot: Bool)] {
        var results: [String: (image: NSImage, isSnapshot: Bool)] = [:]
        let canCapture = permissionChecker.currentSnapshot().screenRecordingGranted

        guard canCapture, !items.isEmpty else {
            for item in items {
                if let icon = fallbackIcon(for: item) {
                    results[item.id] = (icon, false)
                }
            }
            return results
        }

        let content: SCShareableContent?
        do {
            content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        } catch {
            content = nil
        }

        guard let display = content?.displays.first else {
            for item in items {
                if let icon = fallbackIcon(for: item) {
                    results[item.id] = (icon, false)
                }
            }
            return results
        }

        let filter = SCContentFilter(display: display, excludingWindows: [])
        for item in items {
            if item.frame.width > 1, item.frame.height > 1 {
                let config = SCStreamConfiguration()
                config.sourceRect = item.frame
                config.width = max(1, Int(item.frame.width * 2))
                config.height = max(1, Int(item.frame.height * 2))
                config.showsCursor = false

                if let cgImage = try? await SCScreenshotManager.captureImage(
                    contentFilter: filter,
                    configuration: config
                ) {
                    let nsImage = NSImage(cgImage: cgImage, size: item.frame.size)
                    results[item.id] = (nsImage, true)
                    continue
                }
            }

            if let icon = fallbackIcon(for: item) {
                results[item.id] = (icon, false)
            }
        }

        return results
    }
}
