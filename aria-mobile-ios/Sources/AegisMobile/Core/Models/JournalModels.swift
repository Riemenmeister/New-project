import Foundation

// MARK: - JournalEntry

public struct JournalEntry: Codable, Identifiable, Hashable, Sendable {
    public let id: UUID
    public var date: Date
    public var title: String
    public var content: String
    public var mood: Mood
    public var tags: [String]
    public var linkedModule: JournalLinkedModule?
    public var isFavorite: Bool
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        title: String = "",
        content: String = "",
        mood: Mood = .neutral,
        tags: [String] = [],
        linkedModule: JournalLinkedModule? = nil,
        isFavorite: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.title = title
        self.content = content
        self.mood = mood
        self.tags = tags
        self.linkedModule = linkedModule
        self.isFavorite = isFavorite
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    public var wordCount: Int {
        content.split(separator: " ").count
    }

    public var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }

    public var isYesterday: Bool {
        Calendar.current.isDateInYesterday(date)
    }

    public var dateKey: String {
        date.formatted(.dateTime.year().month().day())
    }
}

// MARK: - Mood

public enum Mood: String, CaseIterable, Codable, Sendable {
    case great
    case good
    case neutral
    case bad
    case terrible

    public var label: String {
        switch self {
        case .great: String(localized: "journal.mood.great")
        case .good: String(localized: "journal.mood.good")
        case .neutral: String(localized: "journal.mood.neutral")
        case .bad: String(localized: "journal.mood.bad")
        case .terrible: String(localized: "journal.mood.terrible")
        }
    }

    public var emoji: String {
        switch self {
        case .great: "😄"
        case .good: "🙂"
        case .neutral: "😐"
        case .bad: "😔"
        case .terrible: "😢"
        }
    }

    public var color: String {
        switch self {
        case .great: "green"
        case .good: "blue"
        case .neutral: "gray"
        case .bad: "orange"
        case .terrible: "red"
        }
    }

    public var sortWeight: Int {
        switch self {
        case .great: 0
        case .good: 1
        case .neutral: 2
        case .bad: 3
        case .terrible: 4
        }
    }
}

// MARK: - JournalLinkedModule

public enum JournalLinkedModule: String, CaseIterable, Codable, Sendable {
    case chat
    case core
    case training
    case tasks
    case none

    public var label: String {
        switch self {
        case .chat: String(localized: "journal.linked.chat")
        case .core: String(localized: "journal.linked.core")
        case .training: String(localized: "journal.linked.training")
        case .tasks: String(localized: "journal.linked.tasks")
        case .none: String(localized: "journal.linked.none")
        }
    }

    public var systemImage: String {
        switch self {
        case .chat: "bubble.left.and.bubble.right"
        case .core: "brain.head.profile"
        case .training: "sparkles"
        case .tasks: "checklist"
        case .none: "link"
        }
    }
}

// MARK: - JournalPrompt

public struct JournalPrompt: Identifiable, Sendable {
    public let id = UUID()
    public let text: String
    public let category: PromptCategory

    public init(text: String, category: PromptCategory) {
        self.text = text
        self.category = category
    }
}

// MARK: - PromptCategory

public enum PromptCategory: String, CaseIterable, Codable, Sendable {
    case reflection
    case aria
    case gratitude
    case goal
    case creative

    public var label: String {
        switch self {
        case .reflection: String(localized: "journal.prompt.reflection")
        case .aria: String(localized: "journal.prompt.aria")
        case .gratitude: String(localized: "journal.prompt.gratitude")
        case .goal: String(localized: "journal.prompt.goal")
        case .creative: String(localized: "journal.prompt.creative")
        }
    }
}

// MARK: - JournalSortOption

public enum JournalSortOption: String, CaseIterable, Codable, Sendable {
    case dateNewest
    case dateOldest
    case mood
    case title

    public var label: String {
        switch self {
        case .dateNewest: String(localized: "journal.sort.newest")
        case .dateOldest: String(localized: "journal.sort.oldest")
        case .mood: String(localized: "journal.sort.mood")
        case .title: String(localized: "journal.sort.title")
        }
    }
}

// MARK: - JournalStats

public struct JournalStats: Sendable {
    public let totalEntries: Int
    public let entriesThisWeek: Int
    public let entriesThisMonth: Int
    public let avgWordsPerEntry: Double
    public let favoriteCount: Int
    public let streakDays: Int

    public init(totalEntries: Int, entriesThisWeek: Int, entriesThisMonth: Int, avgWordsPerEntry: Double, favoriteCount: Int, streakDays: Int) {
        self.totalEntries = totalEntries
        self.entriesThisWeek = entriesThisWeek
        self.entriesThisMonth = entriesThisMonth
        self.avgWordsPerEntry = avgWordsPerEntry
        self.favoriteCount = favoriteCount
        self.streakDays = streakDays
    }
}
