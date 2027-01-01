import Combine
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published private(set) var visibleItems: [MenuBarItemRecord] = []
    @Published private(set) var hiddenItems: [MenuBarItemRecord] = []
    @Published var launchAtLogin: Bool
    @Published var statusMessage: String?

    private let layoutStore: MenuBarLayoutStore
    private let loginService: any LaunchAtLoginControlling

    init(
        layoutStore: MenuBarLayoutStore,
        loginService: any LaunchAtLoginControlling = SMAppLaunchAtLoginService()
    ) {
        self.layoutStore = layoutStore
        self.loginService = loginService
        self.launchAtLogin = loginService.isEnabled
        reloadItems()
    }

    func reloadItems() {
        visibleItems = layoutStore.items(in: .visible)
        hiddenItems = layoutStore.items(in: .hidden)
    }

    func moveItem(id: String, to section: StatusItemSection, at index: Int? = nil) {
        layoutStore.moveItem(id: id, to: section, at: index)
        reloadItems()
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            try loginService.setEnabled(enabled)
            launchAtLogin = loginService.isEnabled
            statusMessage = nil
        } catch {
            launchAtLogin = loginService.isEnabled
            statusMessage = "Could not update Launch at Login: \(error.localizedDescription)"
        }
    }
}

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    let onOpenPermissions: () -> Void
    let onRefreshDiscovery: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(AppInfo.displayName) Settings")
                        .font(.title2.weight(.semibold))
                    Text("Keep fewer items in Visible to avoid macOS 27's native overflow chevron (»).")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button("Refresh Icons") {
                    onRefreshDiscovery()
                    viewModel.reloadItems()
                }
            }

            HStack(spacing: 14) {
                sectionColumn(
                    title: "Visible",
                    subtitle: "Stay in the menu bar",
                    items: viewModel.visibleItems,
                    section: .visible
                )
                sectionColumn(
                    title: "Hidden",
                    subtitle: "Shown in the floating bar",
                    items: viewModel.hiddenItems,
                    section: .hidden
                )
            }
            .frame(maxHeight: .infinity)

            Divider()

            HStack {
                Toggle(
                    "Launch at Login",
                    isOn: Binding(
                        get: { viewModel.launchAtLogin },
                        set: { viewModel.setLaunchAtLogin($0) }
                    )
                )
                .toggleStyle(.switch)

                Spacer()

                Button("Permissions…", action: onOpenPermissions)
            }

            if let message = viewModel.statusMessage {
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding(20)
        .frame(minWidth: 600, minHeight: 420)
        .onAppear {
            viewModel.reloadItems()
        }
    }

    private func sectionColumn(
        title: String,
        subtitle: String,
        items: [MenuBarItemRecord],
        section: StatusItemSection
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text("\(title) (\(items.count))")
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ScrollView {
                LazyVStack(spacing: 6) {
                    if items.isEmpty {
                        Text("Drop items here")
                            .font(.callout)
                            .foregroundStyle(.tertiary)
                            .frame(maxWidth: .infinity, minHeight: 60)
                    } else {
                        ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                            SettingsItemRow(
                                item: item,
                                currentSection: section,
                                onMove: {
                                    let destination: StatusItemSection = section == .visible ? .hidden : .visible
                                    viewModel.moveItem(id: item.id, to: destination)
                                }
                            )
                            .onDrag {
                                NSItemProvider(object: item.id as NSString)
                            }
                            .onDrop(of: [UTType.plainText], isTargeted: nil) { providers in
                                handleDrop(providers: providers, to: section, at: index)
                            }
                        }
                    }
                }
                .padding(8)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(nsColor: .controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.10), lineWidth: 1)
            )
            .onDrop(of: [UTType.plainText], isTargeted: nil) { providers in
                handleDrop(providers: providers, to: section, at: nil)
            }
        }
    }

    private func handleDrop(
        providers: [NSItemProvider],
        to section: StatusItemSection,
        at index: Int?
    ) -> Bool {
        guard let provider = providers.first(where: { $0.canLoadObject(ofClass: NSString.self) }) else {
            return false
        }
        provider.loadObject(ofClass: NSString.self) { object, _ in
            guard let id = object as? String else { return }
            Task { @MainActor in
                viewModel.moveItem(id: id, to: section, at: index)
            }
        }
        return true
    }
}

private struct SettingsItemRow: View {
    let item: MenuBarItemRecord
    let currentSection: StatusItemSection
    let onMove: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "line.3.horizontal")
                .font(.caption)
                .foregroundStyle(.tertiary)

            VStack(alignment: .leading, spacing: 1) {
                Text(item.title)
                    .font(.body)
                    .lineLimit(1)
                if let bundleID = item.bundleIdentifier, !bundleID.isEmpty {
                    Text(bundleID)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Button {
                onMove()
            } label: {
                Image(systemName: currentSection == .visible ? "arrow.right.circle" : "arrow.left.circle")
                    .font(.body)
            }
            .buttonStyle(.plain)
            .help(currentSection == .visible ? "Move to Hidden" : "Move to Visible")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(Color.primary.opacity(0.05))
        )
    }
}
