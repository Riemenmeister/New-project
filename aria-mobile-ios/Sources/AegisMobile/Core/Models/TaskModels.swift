import Foundation

// MARK: - TaskItem

public struct TaskItem: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public var title: String
    public var description: String
    public var isCompleted: Bool
    public var priority: TaskPriority
    public var dueDate: Date?
    public var tags: [String]
    public var linkedModule: TaskLinkedModule?
    public var createdAt: Date
    public var completedAt: Date?

    public init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        isCompleted: Bool = false,
        priority: TaskPriority = .medium,
        dueDate: Date? = nil,
        tags: [String] = [],
        linkedModule: TaskLinkedModule? = nil,
        createdAt: Date = Date(),
        completedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.isCompleted = isCompleted
        self.priority = priority
        self.dueDate = dueDate
        self.tags = tags
        self.linkedModule = linkedModule
        self.createdAt = createdAt
        self.completedAt = completedAt
    }

    public var isOverdue: Bool {
        guard let dueDate, !isCompleted else { return false }
        return dueDate < Date()
    }

    public var isDueToday: Bool {
        guard let dueDate else { return false }
        return Calendar.current.isDateInToday(dueDate)
    }

    public var isDueSoon: Bool {
        guard let dueDate else { return false }
        let threeDays = Calendar.current.date(byAdding: .day, value: 3, to: Date()) ?? Date()
        return dueDate <= threeDays && dueDate >= Date()
    }
}

// MARK: - TaskPriority

public enum TaskPriority: String, CaseIterable, Codable, Sendable {
    case low
    case medium
    case high

    public var label: String {
        switch self {
        case .low: String(localized: "task.priority.low")
        case .medium: String(localized: "task.priority.medium")
        case .high: String(localized: "task.priority.high")
        }
    }

    public var systemImage: String {
        switch self {
        case .low: "arrow.down.circle"
        case .medium: "equal.circle"
        case .high: "exclamationmark.circle"
        }
    }

    public var sortWeight: Int {
        switch self {
        case .high: 0
        case .medium: 1
        case .low: 2
        }
    }
}

// MARK: - TaskLinkedModule

public enum TaskLinkedModule: String, CaseIterable, Codable, Sendable {
    case importData
    case chat
    case interfaces
    case core
    case training
    case search
    case backup
    case none

    public var label: String {
        switch self {
        case .importData: String(localized: "task.linked.import")
        case .chat: String(localized: "task.linked.chat")
        case .interfaces: String(localized: "task.linked.interfaces")
        case .core: String(localized: "task.linked.core")
        case .training: String(localized: "task.linked.training")
        case .search: String(localized: "task.linked.search")
        case .backup: String(localized: "task.linked.backup")
        case .none: String(localized: "task.linked.none")
        }
    }

    public var systemImage: String {
        switch self {
        case .importData: "tray.and.arrow.down"
        case .chat: "bubble.left.and.bubble.right"
        case .interfaces: "cable.connector"
        case .core: "brain.head.profile"
        case .training: "sparkles"
        case .search: "magnifyingglass"
        case .backup: "arrow.triangle.2.circlepath"
        case .none: "link"
        }
    }
}

// MARK: - TaskSortOption

public enum TaskSortOption: String, CaseIterable, Codable, Sendable {
    case created
    case dueDate
    case priority
    case title

    public var label: String {
        switch self {
        case .created: String(localized: "task.sort.created")
        case .dueDate: String(localized: "task.sort.duedate")
        case .priority: String(localized: "task.sort.priority")
        case .title: String(localized: "task.sort.title")
        }
    }
}

// MARK: - TaskStats

public struct TaskStats: Sendable {
    public let total: Int
    public let completed: Int
    public let pending: Int
    public let overdue: Int
    public let dueToday: Int
    public let completionRate: Double

    public init(total: Int, completed: Int, pending: Int, overdue: Int, dueToday: Int, completionRate: Double) {
        self.total = total
        self.completed = completed
        self.pending = pending
        self.overdue = overdue
        self.dueToday = dueToday
        self.completionRate = completionRate
    }
}
