import Foundation
import Observation

@MainActor
@Observable
public final class AnalyticsManager {
    public private(set) var sessionStart: Date
    public private(set) var totalSessions: Int
    public private(set) var lastLaunchDate: Date?
    public private(set) var appLaunchCount: Int
    public private(set) var featureUsage: [FeatureUsageEntry]
    public private(set) var dailyActivity: [DailyActivityEntry]

    private let sessionKey = "aegis_analytics_session_v1"
    private let featureUsageKey = "aegis_analytics_feature_usage_v1"
    private let dailyActivityKey = "aegis_analytics_daily_activity_v1"
    private let maxDailyEntries = 30

    public init() {
        self.sessionStart = Date()
        self.totalSessions = PersistenceHelper.integer(forKey: "\(sessionKey)_total")
        self.lastLaunchDate = PersistenceHelper.object(forKey: "\(sessionKey)_last_launch")
        self.appLaunchCount = PersistenceHelper.integer(forKey: "\(sessionKey)_launch_count")
        self.featureUsage = PersistenceHelper.loadOrDefault([FeatureUsageEntry].self, forKey: featureUsageKey, defaultValue: [])
        self.dailyActivity = PersistenceHelper.loadOrDefault([DailyActivityEntry].self, forKey: dailyActivityKey, defaultValue: [])

        recordLaunch()
    }

    // MARK: - Session Tracking

    private func recordLaunch() {
        totalSessions += 1
        appLaunchCount += 1
        lastLaunchDate = Date()
        PersistenceHelper.set(totalSessions, forKey: "\(sessionKey)_total")
        PersistenceHelper.set(appLaunchCount, forKey: "\(sessionKey)_launch_count")
        PersistenceHelper.set(lastLaunchDate, forKey: "\(sessionKey)_last_launch")
        recordActivity(.appLaunch)
    }

    // MARK: - Feature Usage

    public func recordFeatureUse(_ feature: AppFeature) {
        if let index = featureUsage.firstIndex(where: { $0.feature == feature }) {
            featureUsage[index] = FeatureUsageEntry(
                feature: feature,
                count: featureUsage[index].count + 1,
                lastUsed: Date()
            )
        } else {
            featureUsage.append(FeatureUsageEntry(feature: feature, count: 1, lastUsed: Date()))
        }
        PersistenceHelper.save(featureUsage, forKey: featureUsageKey)
    }

    public func recordActivity(_ activity: ActivityType) {
        let today = Calendar.current.startOfDay(for: Date())
        if let index = dailyActivity.firstIndex(where: { Calendar.current.isDate($0.date, inSameDayAs: today) }) {
            dailyActivity[index] = DailyActivityEntry(
                date: dailyActivity[index].date,
                launches: dailyActivity[index].launches + (activity == .appLaunch ? 1 : 0),
                searches: dailyActivity[index].searches + (activity == .search ? 1 : 0),
                exports: dailyActivity[index].exports + (activity == .export ? 1 : 0),
                imports: dailyActivity[index].imports + (activity == .importAction ? 1 : 0),
                trainings: dailyActivity[index].trainings + (activity == .training ? 1 : 0),
                chats: dailyActivity[index].chats + (activity == .chat ? 1 : 0)
            )
        } else {
            dailyActivity.append(DailyActivityEntry(
                date: today,
                launches: activity == .appLaunch ? 1 : 0,
                searches: activity == .search ? 1 : 0,
                exports: activity == .export ? 1 : 0,
                imports: activity == .importAction ? 1 : 0,
                trainings: activity == .training ? 1 : 0,
                chats: activity == .chat ? 1 : 0
            ))
        }
        if dailyActivity.count > maxDailyEntries {
            dailyActivity = Array(dailyActivity.suffix(maxDailyEntries))
        }
        PersistenceHelper.save(dailyActivity, forKey: dailyActivityKey)
    }

    // MARK: - Analytics

    public var sessionDuration: TimeInterval {
        Date().timeIntervalSince(sessionStart)
    }

    public var formattedSessionDuration: String {
        let duration = sessionDuration
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }

    public var totalFeatureUses: Int {
        featureUsage.reduce(0) { $0 + $1.count }
    }

    public var mostUsedFeature: AppFeature? {
        featureUsage.max(by: { $0.count < $1.count })?.feature
    }

    public var recentActivity: [DailyActivityEntry] {
        Array(dailyActivity.suffix(7))
    }

    public var weeklySearches: Int {
        recentActivity.reduce(0) { $0 + $1.searches }
    }

    public var weeklyExports: Int {
        recentActivity.reduce(0) { $0 + $1.exports }
    }

    public var weeklyImports: Int {
        recentActivity.reduce(0) { $0 + $1.imports }
    }

    public var weeklyTrainings: Int {
        recentActivity.reduce(0) { $0 + $1.trainings }
    }

    public var weeklyChats: Int {
        recentActivity.reduce(0) { $0 + $1.chats }
    }

    // MARK: - Reset

    public func resetAnalytics() {
        totalSessions = 0
        appLaunchCount = 0
        lastLaunchDate = nil
        featureUsage.removeAll()
        dailyActivity.removeAll()
        PersistenceHelper.set(0, forKey: "\(sessionKey)_total")
        PersistenceHelper.set(0, forKey: "\(sessionKey)_launch_count")
        PersistenceHelper.remove(forKey: "\(sessionKey)_last_launch")
        PersistenceHelper.remove(forKey: featureUsageKey)
        PersistenceHelper.remove(forKey: dailyActivityKey)
    }
}

// MARK: - Analytics Models

public enum AppFeature: String, CaseIterable, Codable, Sendable {
    case dashboard
    case imports
    case interfaces
    case core
    case training
    case search
    case chat
    case visualization
    case tools
    case website
    case settings
    case backup
    case export
    case help

    public var label: String {
        switch self {
        case .dashboard: "Dashboard"
        case .imports: String(localized: "tab.import")
        case .interfaces: String(localized: "tab.interfaces")
        case .core: String(localized: "tab.ariacore")
        case .training: String(localized: "tab.training")
        case .search: String(localized: "tab.search")
        case .chat: String(localized: "tab.chat")
        case .visualization: String(localized: "tab.visualization")
        case .tools: String(localized: "tab.tools")
        case .website: String(localized: "tab.website")
        case .settings: String(localized: "tab.settings")
        case .backup: String(localized: "settings.backup")
        case .export: String(localized: "export.title")
        case .help: String(localized: "settings.help")
        }
    }

    public var icon: String {
        switch self {
        case .dashboard: "gauge.with.dots.needle.50percent"
        case .imports: "tray.and.arrow.down"
        case .interfaces: "cable.connector"
        case .core: "brain.head.profile"
        case .training: "sparkles"
        case .search: "magnifyingglass"
        case .chat: "bubble.left.and.bubble.right"
        case .visualization: "chart.xyaxis.line"
        case .tools: "square.grid.2x2"
        case .website: "globe"
        case .settings: "gear"
        case .backup: "arrow.triangle.2.circlepath"
        case .export: "square.and.arrow.up"
        case .help: "questionmark.circle"
        }
    }
}

public enum ActivityType: String, Codable, Sendable {
    case appLaunch
    case search
    case export
    case importAction
    case training
    case chat
}

public struct FeatureUsageEntry: Codable, Identifiable, Sendable {
    public var id: String { feature.rawValue }
    public let feature: AppFeature
    public let count: Int
    public let lastUsed: Date

    public init(feature: AppFeature, count: Int, lastUsed: Date) {
        self.feature = feature
        self.count = count
        self.lastUsed = lastUsed
    }
}

public struct DailyActivityEntry: Codable, Identifiable, Sendable {
    public let id = UUID()
    public let date: Date
    public let launches: Int
    public let searches: Int
    public let exports: Int
    public let imports: Int
    public let trainings: Int
    public let chats: Int

    public init(date: Date, launches: Int, searches: Int, exports: Int, imports: Int, trainings: Int, chats: Int) {
        self.date = date
        self.launches = launches
        self.searches = searches
        self.exports = exports
        self.imports = imports
        self.trainings = trainings
        self.chats = chats
    }

    public var totalActions: Int {
        searches + exports + imports + trainings + chats
    }
}
