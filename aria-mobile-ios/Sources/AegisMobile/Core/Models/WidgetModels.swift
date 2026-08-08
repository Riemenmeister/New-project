import Foundation

// MARK: - Widget Family

public enum WidgetFamily: String, CaseIterable, Codable, Sendable {
    case systemSmall
    case systemMedium
    case systemLarge

    public var label: String {
        switch self {
        case .systemSmall: String(localized: "widgetfamily.small")
        case .systemMedium: String(localized: "widgetfamily.medium")
        case .systemLarge: String(localized: "widgetfamily.large")
        }
    }
}

// MARK: - Widget Config

public struct WidgetConfig: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let description: String
    public let icon: String
    public let family: WidgetFamily
    public var isEnabled: Bool

    public init(id: String, name: String, description: String, icon: String, family: WidgetFamily, isEnabled: Bool) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.family = family
        self.isEnabled = isEnabled
    }
}

// MARK: - Widget Action Result

public enum WidgetActionResult: Sendable {
    case navigateTo(WidgetActionResult.WidgetDestination)
    case failure(String)

    public enum WidgetDestination: String, Codable, Sendable {
        case dashboard
        case imports
        case core
        case chat
        case privacy
        case analytics
        case search
    }
}

// MARK: - Widget Action

public struct WidgetAction: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let icon: String
    public let destination: WidgetActionResult.WidgetDestination?
    public let shortcutId: String

    public init(id: String, name: String, icon: String, destination: WidgetActionResult.WidgetDestination?, shortcutId: String) {
        self.id = id
        self.name = name
        self.icon = icon
        self.destination = destination
        self.shortcutId = shortcutId
    }
}

// MARK: - Widget Interaction Entry

public struct WidgetInteractionEntry: Codable, Identifiable, Sendable {
    public let id: String
    public let actionId: String
    public let actionName: String
    public let executedAt: Date

    public init(id: String, actionId: String, actionName: String, executedAt: Date) {
        self.id = id
        self.actionId = actionId
        self.actionName = actionName
        self.executedAt = executedAt
    }
}

// MARK: - Live Activity Type

public enum LiveActivityType: String, CaseIterable, Codable, Sendable {
    case export
    case import_data
    case training
    case analysis

    public var label: String {
        switch self {
        case .export: String(localized: "liveactivity.export")
        case .import_data: String(localized: "liveactivity.import")
        case .training: String(localized: "liveactivity.training")
        case .analysis: String(localized: "liveactivity.analysis")
        }
    }

    public var icon: String {
        switch self {
        case .export: "square.and.arrow.up"
        case .import_data: "tray.and.arrow.down"
        case .training: "sparkles"
        case .analysis: "chart.line.uptrend.xyaxis"
        }
    }
}

// MARK: - Live Activity

public struct LiveActivity: Codable, Identifiable, Sendable {
    public let id: String
    public let type: LiveActivityType
    public let title: String
    public let subtitle: String
    public let startDate: Date
    public let isActive: Bool

    public init(id: String, type: LiveActivityType, title: String, subtitle: String, startDate: Date, isActive: Bool) {
        self.id = id
        self.type = type
        self.title = title
        self.subtitle = subtitle
        self.startDate = startDate
        self.isActive = isActive
    }
}
