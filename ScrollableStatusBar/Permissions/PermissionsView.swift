import Observation
import SwiftUI

@MainActor
@Observable
final class PermissionsViewModel {
    private let checker: any PermissionChecking
    private(set) var snapshot: PermissionSnapshot

    init(checker: any PermissionChecking) {
        self.checker = checker
        self.snapshot = checker.currentSnapshot()
    }

    func refresh() {
        snapshot = checker.currentSnapshot()
    }

    func openSettings(for kind: PermissionKind) {
        checker.openSettings(for: kind)
    }
}

struct PermissionsView: View {
    let viewModel: PermissionsViewModel
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Permissions Setup")
                    .font(.title2.weight(.semibold))
                Text("Grant macOS permissions so \(AppInfo.displayName) can reveal and click hidden menu bar icons.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {
                PermissionRow(
                    kind: .accessibility,
                    subtitle: "Required to list menu bar icons and forward left/right clicks.",
                    granted: viewModel.snapshot.accessibilityGranted,
                    onOpenSettings: { viewModel.openSettings(for: .accessibility) }
                )

                PermissionRow(
                    kind: .screenRecording,
                    subtitle: "Optional for live icon snapshots on demand. Without it, app icons are shown instead. macOS may require relaunching after granting.",
                    granted: viewModel.snapshot.screenRecordingGranted,
                    onOpenSettings: { viewModel.openSettings(for: .screenRecording) }
                )
            }

            HStack {
                Button("Refresh") {
                    viewModel.refresh()
                }

                Spacer()

                Button("Continue") {
                    onContinue()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.snapshot.accessibilityGranted)
            }
        }
        .padding(22)
        .frame(width: 470)
    }
}

private struct PermissionRow: View {
    let kind: PermissionKind
    let subtitle: String
    let granted: Bool
    let onOpenSettings: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: granted ? "checkmark.circle.fill" : (kind.isRequired ? "exclamationmark.triangle.fill" : "circle.dashed"))
                .font(.title3)
                .foregroundStyle(granted ? .green : (kind.isRequired ? .orange : .secondary))
                .frame(width: 24)
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(kind.title)
                        .font(.headline)
                    Text(kind.isRequired ? "Required" : "Optional")
                        .font(.caption.weight(.medium))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(.quaternary, in: Capsule())
                }
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            if granted {
                Text("Granted")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.green)
                    .padding(.top, 4)
            } else {
                Button("Open Settings", action: onOpenSettings)
                    .controlSize(.small)
                    .padding(.top, 2)
            }
        }
        .padding(12)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 10))
    }
}
