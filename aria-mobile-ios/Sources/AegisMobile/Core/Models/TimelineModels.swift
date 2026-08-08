import Foundation

// MARK: - TimelineEvent

public struct TimelineEvent: Identifiable, Sendable {
    public let id: UUID
    public let timestamp: Date
    public let type: TimelineEventType
    public let title: String
    public let detail: String
    public let icon: String
    public let color: String
    public let module: TimelineModule

    public init(id: UUID = UUID(), timestamp: Date, type: TimelineEventType, title: String, detail: String, icon: String, color: String, module: TimelineModule) {
        self.id = id
        self.timestamp = timestamp
        self.type = type
        self.title = title
        self.detail = detail
        self.icon = icon
        self.color = color
        self.module = module
    }

    public var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }

    public var dayKey: String {
        timestamp.formatted(.dateTime.year().month().day())
    }
}

// MARK: - TimelineEventType

public enum TimelineEventType: String, CaseIterable, Codable, Sendable {
    case importAction
    case chat
    case taskCreated
    case taskCompleted
    case gamification
    case badge
    case milestone
    case tagCreated
    case appLaunch
    case featureUsed

    public var label: String {
        switch self {
        case .importAction: String(localized: "timeline.type.import")
        case .chat: String(localized: "timeline.type.chat")
        case .taskCreated: String(localized: "timeline.type.taskcreated")
        case .taskCompleted: String(localized: "timeline.type.taskcompleted")
        case .gamification: String(localized: "timeline.type.gamification")
        case .badge: String(localized: "timeline.type.badge")
        case .milestone: String(localized: "timeline.type.milestone")
        case .tagCreated: String(localized: "timeline.type.tagcreated")
        case .appLaunch: String(localized: "timeline.type.applaunch")
        case .featureUsed: String(localized: "timeline.type.featureused")
        }
    }
}

// MARK: - TimelineModule

public enum TimelineModule: String, CaseIterable, Codable, Sendable {
    case importData
    case chat
    case tasks
    case gamification
    case tags
    case system
    case analytics

    public var label: String {
        switch self {
        case .importData: String(localized: "timeline.module.import")
        case .chat: String(localized: "timeline.module.chat")
        case .tasks: String(localized: "timeline.module.tasks")
        case .gamification: String(localized: "timeline.module.gamification")
        case .tags: String(localized: "timeline.module.tags")
        case .system: String(localized: "timeline.module.system")
        case .analytics: String(localized: "timeline.module.analytics")
        }
    }

    public var icon: String {
        switch self {
        case .importData: "tray.and.arrow.down"
        case .chat: "bubble.left.and.bubble.right"
        case .tasks: "checklist"
        case .gamification: "star.fill"
        case .tags: "tag.fill"
        case .system: "gear"
        case .analytics: "chart.bar.doc.horizontal"
        }
    }
}

// MARK: - TimelineFilter

public struct TimelineFilter: Codable, Sendable {
    public var modules: Set<TimelineModule>?
    public var types: Set<TimelineEventType>?
    public var searchText: String?

    public init(modules: Set<TimelineModule>? = nil, types: Set<TimelineEventType>? = nil, searchText: String? = nil) {
        self.modules = modules
        self.types = types
        self.searchText = searchText
    }

    public var isActive: Bool {
        (modules != nil && !(modules?.isEmpty ?? true)) ||
        (types != nil && !(types?.isEmpty ?? true)) ||
        (searchText != nil && !(searchText?.isEmpty ?? true))
    }
}

// MARK: - TimelineGroup

public struct TimelineGroup: Identifiable, Sendable {
    public let id = UUID()
    public let date: Date
    public let dateLabel: String
    public let events: [TimelineEvent]

    public init(date: Date, dateLabel: String, events: [TimelineEvent]) {
        self.date = date
        self.dateLabel = dateLabel
        self.events = events
    }
}

// MARK: - TimelineStats

public struct TimelineStats: Sendable {
    public let totalEvents: Int
    public let eventsToday: Int
    public let eventsThisWeek: Int
    public let mostActiveModule: TimelineModule?
    public let uniqueDays: Int

    public init(totalEvents: Int, eventsToday: Int, eventsThisWeek: Int, mostActiveModule: TimelineModule?, uniqueDays: Int) {
        self.totalEvents = totalEvents
        self.eventsToday = eventsToday
        self.eventsThisWeek = eventsThisWeek
        self.mostActiveModule = mostActiveModule
        self.uniqueDays = uniqueDays
    }
}
