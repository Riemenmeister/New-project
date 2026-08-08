import Foundation

// MARK: - UserProfile

public struct UserProfile: Codable, Sendable {
    public var level: Int
    public var xp: Int
    public var totalXP: Int
    public var joinDate: Date

    public init(level: Int = 1, xp: Int = 0, totalXP: Int = 0, joinDate: Date = Date()) {
        self.level = level
        self.xp = xp
        self.totalXP = totalXP
        self.joinDate = joinDate
    }
}

// MARK: - MilestoneCategory

public enum MilestoneCategory: String, CaseIterable, Codable, Sendable {
    case import_data
    case chat
    case export_data
    case streak
    case tags
    case level
    case security

    public var label: String {
        switch self {
        case .import_data: String(localized: "milestonecategory.import")
        case .chat: String(localized: "milestonecategory.chat")
        case .export_data: String(localized: "milestonecategory.export")
        case .streak: String(localized: "milestonecategory.streak")
        case .tags: String(localized: "milestonecategory.tags")
        case .level: String(localized: "milestonecategory.level")
        case .security: String(localized: "milestonecategory.security")
        }
    }
}

// MARK: - Milestone

public struct Milestone: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let description: String
    public let icon: String
    public let category: MilestoneCategory
    public let targetValue: Int
    public let currentValue: Int
    public let isCompleted: Bool
    public let completedAt: Date?

    public init(id: String, name: String, description: String, icon: String, category: MilestoneCategory, targetValue: Int, currentValue: Int, isCompleted: Bool, completedAt: Date? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.category = category
        self.targetValue = targetValue
        self.currentValue = currentValue
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }

    public var progress: Double {
        guard targetValue > 0 else { return 0 }
        return Double(currentValue) / Double(targetValue)
    }
}

// MARK: - BadgeColor

public enum BadgeColor: String, CaseIterable, Codable, Sendable {
    case red, orange, yellow, green, blue, purple, gray

    public var label: String {
        switch self {
        case .red: String(localized: "badgecolor.red")
        case .orange: String(localized: "badgecolor.orange")
        case .yellow: String(localized: "badgecolor.yellow")
        case .green: String(localized: "badgecolor.green")
        case .blue: String(localized: "badgecolor.blue")
        case .purple: String(localized: "badgecolor.purple")
        case .gray: String(localized: "badgecolor.gray")
        }
    }
}

// MARK: - BadgeRarity

public enum BadgeRarity: String, CaseIterable, Codable, Sendable {
    case common, uncommon, rare, epic, legendary

    public var label: String {
        switch self {
        case .common: String(localized: "badgerarity.common")
        case .uncommon: String(localized: "badgerarity.uncommon")
        case .rare: String(localized: "badgerarity.rare")
        case .epic: String(localized: "badgerarity.epic")
        case .legendary: String(localized: "badgerarity.legendary")
        }
    }

    public var xpReward: Int {
        switch self {
        case .common: 10
        case .uncommon: 25
        case .rare: 50
        case .epic: 100
        case .legendary: 250
        }
    }
}

// MARK: - Badge

public struct Badge: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let description: String
    public let icon: String
    public let color: BadgeColor
    public let rarity: BadgeRarity
    public let isUnlocked: Bool
    public let unlockedAt: Date?

    public init(id: String, name: String, description: String, icon: String, color: BadgeColor, rarity: BadgeRarity, isUnlocked: Bool, unlockedAt: Date? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.color = color
        self.rarity = rarity
        self.isUnlocked = isUnlocked
        self.unlockedAt = unlockedAt
    }
}

// MARK: - StreakType

public enum StreakType: String, CaseIterable, Codable, Sendable {
    case daily
    case weekly
    case monthly

    public var label: String {
        switch self {
        case .daily: String(localized: "streaktype.daily")
        case .weekly: String(localized: "streaktype.weekly")
        case .monthly: String(localized: "streaktype.monthly")
        }
    }
}

// MARK: - Streak

public struct Streak: Codable, Identifiable, Sendable {
    public let type: StreakType
    public let currentCount: Int
    public let bestCount: Int
    public let lastActiveDate: Date?

    public var id: String { type.rawValue }

    public init(type: StreakType, currentCount: Int, bestCount: Int, lastActiveDate: Date?) {
        self.type = type
        self.currentCount = currentCount
        self.bestCount = bestCount
        self.lastActiveDate = lastActiveDate
    }
}

// MARK: - Achievement

public struct Achievement: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let description: String
    public let icon: String
    public let unlockedAt: Date?

    public init(id: String, name: String, description: String, icon: String, unlockedAt: Date?) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.unlockedAt = unlockedAt
    }
}

// MARK: - GamificationActivityType

public enum GamificationActivityType: String, CaseIterable, Codable, Sendable {
    case xpGain
    case levelUp
    case badgeUnlocked
    case milestoneCompleted
    case streakUpdated

    public var label: String {
        switch self {
        case .xpGain: String(localized: "gamactivity.xp")
        case .levelUp: String(localized: "gamactivity.levelup")
        case .badgeUnlocked: String(localized: "gamactivity.badge")
        case .milestoneCompleted: String(localized: "gamactivity.milestone")
        case .streakUpdated: String(localized: "gamactivity.streak")
        }
    }

    public var icon: String {
        switch self {
        case .xpGain: "bolt.fill"
        case .levelUp: "arrow.up.circle.fill"
        case .badgeUnlocked: "award.fill"
        case .milestoneCompleted: "flag.fill"
        case .streakUpdated: "flame.fill"
        }
    }
}

// MARK: - GamificationActivity

public struct GamificationActivity: Codable, Identifiable, Sendable {
    public let id: String
    public let type: GamificationActivityType
    public let details: String
    public let timestamp: Date

    public init(id: String, type: GamificationActivityType, details: String, timestamp: Date) {
        self.id = id
        self.type = type
        self.details = details
        self.timestamp = timestamp
    }
}
