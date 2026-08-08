import Foundation

// MARK: - Insight

public struct Insight: Identifiable, Sendable {
    public let id: UUID
    public let category: InsightCategory
    public let title: String
    public let message: String
    public let severity: InsightSeverity
    public let icon: String
    public let createdAt: Date

    public init(id: UUID = UUID(), category: InsightCategory, title: String, message: String, severity: InsightSeverity, icon: String, createdAt: Date = Date()) {
        self.id = id
        self.category = category
        self.title = title
        self.message = message
        self.severity = severity
        self.icon = icon
        self.createdAt = createdAt
    }
}

// MARK: - InsightCategory

public enum InsightCategory: String, CaseIterable, Codable, Sendable {
    case usage
    case task
    case chat
    case training
    case streak
    case storage

    public var label: String {
        switch self {
        case .usage: String(localized: "insight.category.usage")
        case .task: String(localized: "insight.category.task")
        case .chat: String(localized: "insight.category.chat")
        case .training: String(localized: "insight.category.training")
        case .streak: String(localized: "insight.category.streak")
        case .storage: String(localized: "insight.category.storage")
        }
    }

    public var icon: String {
        switch self {
        case .usage: "chart.line.uptrend.xyaxis"
        case .task: "checklist"
        case .chat: "bubble.left.and.bubble.right"
        case .training: "sparkles"
        case .streak: "flame"
        case .storage: "internaldrive"
        }
    }
}

// MARK: - InsightSeverity

public enum InsightSeverity: String, CaseIterable, Codable, Sendable {
    case positive
    case neutral
    case warning
    case critical

    public var label: String {
        switch self {
        case .positive: String(localized: "insight.severity.positive")
        case .neutral: String(localized: "insight.severity.neutral")
        case .warning: String(localized: "insight.severity.warning")
        case .critical: String(localized: "insight.severity.critical")
        }
    }

    public var color: String {
        switch self {
        case .positive: "green"
        case .neutral: "blue"
        case .warning: "orange"
        case .critical: "red"
        }
    }
}

// MARK: - ActivityHeatmapDay

public struct ActivityHeatmapDay: Identifiable, Sendable {
    public let id = UUID()
    public let date: Date
    public let dayOfWeek: Int
    public let weekOfMonth: Int
    public let totalActions: Int
    public let intensity: HeatmapIntensity

    public init(date: Date, dayOfWeek: Int, weekOfMonth: Int, totalActions: Int, intensity: HeatmapIntensity) {
        self.date = date
        self.dayOfWeek = dayOfWeek
        self.weekOfMonth = weekOfMonth
        self.totalActions = totalActions
        self.intensity = intensity
    }
}

// MARK: - HeatmapIntensity

public enum HeatmapIntensity: Int, CaseIterable, Codable, Sendable {
    case none = 0
    case low = 1
    case medium = 2
    case high = 3
    case veryHigh = 4

    public var label: String {
        switch self {
        case .none: String(localized: "heatmap.intensity.none")
        case .low: String(localized: "heatmap.intensity.low")
        case .medium: String(localized: "heatmap.intensity.medium")
        case .high: String(localized: "heatmap.intensity.high")
        case .veryHigh: String(localized: "heatmap.intensity.veryhigh")
        }
    }
}

// MARK: - TrendData

public struct TrendData: Sendable {
    public let label: String
    public let values: [Double]
    public let direction: TrendDirection

    public init(label: String, values: [Double], direction: TrendDirection) {
        self.label = label
        self.values = values
        self.direction = direction
    }

    public var average: Double {
        values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count)
    }

    public var latest: Double {
        values.last ?? 0
    }
}

// MARK: - TrendDirection

public enum TrendDirection: String, CaseIterable, Codable, Sendable {
    case rising
    case falling
    case stable

    public var label: String {
        switch self {
        case .rising: String(localized: "trend.rising")
        case .falling: String(localized: "trend.falling")
        case .stable: String(localized: "trend.stable")
        }
    }

    public var icon: String {
        switch self {
        case .rising: "arrow.up.right"
        case .falling: "arrow.down.right"
        case .stable: "minus"
        }
    }

    public var color: String {
        switch self {
        case .rising: "green"
        case .falling: "red"
        case .stable: "gray"
        }
    }
}

// MARK: - TaskAnalytics

public struct TaskAnalytics: Sendable {
    public let avgTimeToComplete: TimeInterval?
    public let completionByPriority: [String: Double]
    public let overdueRate: Double
    public let productivityScore: Double

    public init(avgTimeToComplete: TimeInterval? = nil, completionByPriority: [String: Double] = [:], overdueRate: Double = 0, productivityScore: Double = 0) {
        self.avgTimeToComplete = avgTimeToComplete
        self.completionByPriority = completionByPriority
        self.overdueRate = overdueRate
        self.productivityScore = productivityScore
    }
}

// MARK: - UsagePattern

public struct UsagePattern: Sendable {
    public let peakHour: Int
    public let peakDay: String
    public let avgDailyActions: Double
    public let activeDays: Int
    public let totalDays: Int

    public init(peakHour: Int = 0, peakDay: String = "", avgDailyActions: Double = 0, activeDays: Int = 0, totalDays: Int = 0) {
        self.peakHour = peakHour
        self.peakDay = peakDay
        self.avgDailyActions = avgDailyActions
        self.activeDays = activeDays
        self.totalDays = totalDays
    }

    public var activityRate: Double {
        totalDays > 0 ? Double(activeDays) / Double(totalDays) : 0
    }
}

// MARK: - OverallScore

public struct OverallScore: Sendable {
    public let score: Int
    public let label: String
    public let breakdown: [String: Int]

    public init(score: Int, label: String, breakdown: [String: Int] = [:]) {
        self.score = score
        self.label = label
        self.breakdown = breakdown
    }
}
