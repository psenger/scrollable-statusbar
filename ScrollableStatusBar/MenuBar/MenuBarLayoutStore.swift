import Foundation

public enum StatusItemSection: String, Codable, CaseIterable, Sendable {
    case visible
    case hidden
}

public struct MenuBarItemRecord: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public var bundleIdentifier: String?
    public var title: String
    public var section: StatusItemSection
    public var order: Int

    public init(
        id: String,
        bundleIdentifier: String? = nil,
        title: String,
        section: StatusItemSection,
        order: Int
    ) {
        self.id = id
        self.bundleIdentifier = bundleIdentifier
        self.title = title
        self.section = section
        self.order = order
    }
}

public struct TogglePresentation: Equatable, Sendable {
    public let isExpanded: Bool
    public let symbolName: String
    public let accessibilityLabel: String

    public init(isExpanded: Bool) {
        self.isExpanded = isExpanded
        if isExpanded {
            self.symbolName = "chevron.down"
            self.accessibilityLabel = "Hide hidden status bar items"
        } else {
            self.symbolName = "chevron.left"
            self.accessibilityLabel = "Show hidden status bar items"
        }
    }
}

public final class MenuBarLayoutStore {
    public static let storageKey = "menuBarLayoutItems"

    private let userDefaults: UserDefaults
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    public func loadItems() -> [MenuBarItemRecord] {
        guard let data = userDefaults.data(forKey: Self.storageKey),
              let decoded = try? decoder.decode([MenuBarItemRecord].self, from: data) else {
            return []
        }
        return decoded.sorted { lhs, rhs in
            if lhs.section != rhs.section {
                return lhs.section == .visible
            }
            if lhs.order != rhs.order {
                return lhs.order < rhs.order
            }
            return lhs.id < rhs.id
        }
    }

    public func saveItems(_ items: [MenuBarItemRecord]) {
        guard let data = try? encoder.encode(items) else {
            return
        }
        userDefaults.set(data, forKey: Self.storageKey)
    }

    public func items(in section: StatusItemSection) -> [MenuBarItemRecord] {
        loadItems()
            .filter { $0.section == section }
            .sorted { $0.order < $1.order }
    }

    public func upsert(_ record: MenuBarItemRecord) {
        var current = loadItems()
        if let index = current.firstIndex(where: { $0.id == record.id }) {
            current[index] = record
        } else {
            current.append(record)
        }
        saveItems(current)
    }

    public func moveItem(id: String, to section: StatusItemSection, at destinationIndex: Int? = nil) {
        var current = loadItems()
        guard let existingIndex = current.firstIndex(where: { $0.id == id }) else {
            return
        }

        var item = current.remove(at: existingIndex)
        let sourceSection = item.section
        item.section = section

        var destinationItems = current.filter { $0.section == section }.sorted { $0.order < $1.order }
        let clampedIndex = min(max(destinationIndex ?? destinationItems.count, 0), destinationItems.count)
        destinationItems.insert(item, at: clampedIndex)

        var updated: [MenuBarItemRecord] = []
        for candidateSection in StatusItemSection.allCases {
            let sectionItems: [MenuBarItemRecord]
            if candidateSection == section {
                sectionItems = destinationItems
            } else if candidateSection == sourceSection {
                sectionItems = current.filter { $0.section == sourceSection }.sorted { $0.order < $1.order }
            } else {
                sectionItems = current.filter { $0.section == candidateSection }.sorted { $0.order < $1.order }
            }
            for (index, var entry) in sectionItems.enumerated() {
                entry.order = index
                updated.append(entry)
            }
        }

        saveItems(updated)
    }
}
