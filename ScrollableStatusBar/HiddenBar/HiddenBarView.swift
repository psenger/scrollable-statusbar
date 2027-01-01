import AppKit
import SwiftUI

struct HiddenBarItemViewModel: Identifiable, Equatable {
    let id: String
    let title: String
    let subtitle: String?
    let image: NSImage?
    let isSnapshot: Bool

    init(
        id: String,
        title: String,
        subtitle: String? = nil,
        image: NSImage? = nil,
        isSnapshot: Bool = false
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.image = image
        self.isSnapshot = isSnapshot
    }
}

enum HiddenBarClickType: Equatable, Sendable {
    case left
    case right
}

struct HiddenBarView: View {
    let items: [HiddenBarItemViewModel]
    let showsScrollChevrons: Bool
    let onItemClick: (HiddenBarItemViewModel, HiddenBarClickType) -> Void

    @State private var scrollIndex = 0

    static let itemSlotWidth: CGFloat = 38
    static let itemSpacing: CGFloat = 6
    static let horizontalPadding: CGFloat = 10
    static let chevronWidth: CGFloat = 24

    static func estimatedContentWidth(for itemCount: Int) -> CGFloat {
        guard itemCount > 0 else { return 240 }
        let slots = CGFloat(itemCount) * itemSlotWidth
        let spacing = CGFloat(max(0, itemCount - 1)) * itemSpacing
        return slots + spacing + (horizontalPadding * 2)
    }

    var body: some View {
        HStack(spacing: 4) {
            if items.isEmpty {
                Label("No hidden icons yet", systemImage: "menubar.rectangle")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity, alignment: .center)
            } else {
                ScrollViewReader { proxy in
                    HStack(spacing: 4) {
                        if showsScrollChevrons {
                            Button {
                                scroll(by: -3, proxy: proxy)
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 11, weight: .semibold))
                                    .frame(width: Self.chevronWidth, height: 28)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Scroll hidden icons left")
                        }

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: Self.itemSpacing) {
                                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                                    HiddenBarItemButton(item: item) { clickType in
                                        onItemClick(item, clickType)
                                    }
                                    .id(index)
                                }
                            }
                            .padding(.horizontal, showsScrollChevrons ? 2 : Self.horizontalPadding)
                        }
                        .frame(maxWidth: .infinity)

                        if showsScrollChevrons {
                            Button {
                                scroll(by: 3, proxy: proxy)
                            } label: {
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .semibold))
                                    .frame(width: Self.chevronWidth, height: 28)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Scroll hidden icons right")
                        }
                    }
                }
            }
        }
        .padding(.horizontal, showsScrollChevrons ? 4 : 0)
        .frame(height: HiddenBarGeometry.defaultHeight)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.12), lineWidth: 1)
        )
    }

    private func scroll(by delta: Int, proxy: ScrollViewProxy) {
        guard !items.isEmpty else { return }
        let target = min(max(scrollIndex + delta, 0), items.count - 1)
        scrollIndex = target
        withAnimation(.easeInOut(duration: 0.18)) {
            proxy.scrollTo(target, anchor: delta < 0 ? .leading : .trailing)
        }
    }
}

private struct HiddenBarItemButton: View {
    let item: HiddenBarItemViewModel
    let onClick: (HiddenBarClickType) -> Void

    @State private var isHovering = false

    var body: some View {
        Group {
            if let image = item.image {
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: item.isSnapshot ? 24 : 20, height: item.isSnapshot ? 20 : 20)
            } else {
                Image(systemName: "app.dashed")
                    .font(.system(size: 16))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: HiddenBarView.itemSlotWidth, height: 30)
        .background(
            RoundedRectangle(cornerRadius: 7, style: .continuous)
                .fill(isHovering ? Color.primary.opacity(0.10) : Color.clear)
        )
        .contentShape(Rectangle())
        .help(item.subtitle.map { "\(item.title) — \($0)" } ?? item.title)
        .accessibilityLabel(item.title)
        .onHover { hovering in
            isHovering = hovering
        }
        .onTapGesture {
            onClick(.left)
        }
        .contextMenu {
            Button("Open Menu") {
                onClick(.right)
            }
            Button("Activate") {
                onClick(.left)
            }
        }
    }
}
