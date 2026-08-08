import Foundation

// MARK: - App Shortcut

public struct AppShortcut: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let description: String
    public let icon: String
    public let category: ShortcutCategory
    public let parameters: [ShortcutParameter]
    public let isEnabled: Bool

    public init(id: String, name: String, description: String, icon: String, category: ShortcutCategory, parameters: [ShortcutParameter], isEnabled: Bool) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.category = category
        self.parameters = parameters
        self.isEnabled = isEnabled
    }
}

// MARK: - Shortcut Category

public enum ShortcutCategory: String, CaseIterable, Sendable {
    case navigation
    case action
    case information

    public var label: String {
        switch self {
        case .navigation: String(localized: "shortcut.category.navigation")
        case .action: String(localized: "shortcut.category.action")
        case .information: String(localized: "shortcut.category.information")
        }
    }

    public var icon: String {
        switch self {
        case .navigation: "arrow.right.circle"
        case .action: "bolt"
        case .information: "info.circle"
        }
    }
}

// MARK: - Shortcut Parameter

public struct ShortcutParameter: Identifiable, Sendable {
    public let id = UUID()
    public let name: String
    public let type: ShortcutParameterType
    public let options: [String]

    public init(name: String, type: ShortcutParameterType, options: [String]) {
        self.name = name
        self.type = type
        self.options = options
    }
}

public enum ShortcutParameterType: String, CaseIterable, Sendable {
    case string
    case number
    case boolean

    public var label: String {
        switch self {
        case .string: String(localized: "shortcut.paramtype.string")
        case .number: String(localized: "shortcut.paramtype.number")
        case .boolean: String(localized: "shortcut.paramtype.boolean")
        }
    }
}

// MARK: - Quick Action

public struct QuickAction: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let icon: String
    public let shortcutId: String
    public let parameters: [String: String]

    public init(id: String, name: String, icon: String, shortcutId: String, parameters: [String: String]) {
        self.id = id
        self.name = name
        self.icon = icon
        self.shortcutId = shortcutId
        self.parameters = parameters
    }
}

// MARK: - Shortcut Result

public enum ShortcutResult: Sendable {
    case navigateTo(ShortcutDestination)
    case performAction(ShortcutAction)
    case failure(String)

    public enum ShortcutDestination: String, Sendable {
        case dashboard
        case imports
        case core
        case chat
        case privacy
        case analytics
    }

    public enum ShortcutAction: Sendable {
        case export(format: String)
        case search(query: String)
    }
}

// MARK: - Shortcut History Entry

public struct ShortcutHistoryEntry: Codable, Identifiable, Sendable {
    public let id: UUID
    public let shortcutId: String
    public let shortcutName: String
    public let parameters: [String: String]
    public let executedAt: Date

    public init(shortcutId: String, shortcutName: String, parameters: [String: String], executedAt: Date) {
        self.id = UUID()
        self.shortcutId = shortcutId
        self.shortcutName = shortcutName
        self.parameters = parameters
        self.executedAt = executedAt
    }
}
