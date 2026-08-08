import Foundation

@MainActor
public struct InsightsEngine {

    // MARK: - Generate All Insights

    public static func generateInsights(
        analytics: AnalyticsManager,
        taskStore: TaskStore,
        chatStore: AriaChatStore,
        rpgStore: NodeRPGStore,
        gamification: GamificationManager,
        importStore: AegisImportStore
    ) -> [Insight] {
        var insights: [Insight] = []
        insights.append(contentsOf: usageInsights(analytics: analytics))
        insights.append(contentsOf: taskInsights(store: taskStore))
        insights.append(contentsOf: chatInsights(store: chatStore))
        insights.append(contentsOf: trainingInsights(store: rpgStore))
        insights.append(contentsOf: streakInsights(gamification: gamification))
        return insights.sorted { $0.severity.sortWeight < $1.severity.sortWeight }
    }

    // MARK: - Usage Insights

    private static func usageInsights(analytics: AnalyticsManager) -> [Insight] {
        var insights: [Insight] = []

        if analytics.dailyActivity.count >= 7 {
            let recent = Array(analytics.dailyActivity.suffix(7))
            let older = Array(analytics.dailyActivity.prefix(max(0, analytics.dailyActivity.count - 7)))
            let recentAvg = Double(recent.reduce(0) { $0 + $1.totalActions }) / 7.0
            let olderAvg = older.isEmpty ? recentAvg : Double(older.reduce(0) { $0 + $1.totalActions }) / Double(older.count)

            if recentAvg > olderAvg * 1.3 && recentAvg > 2 {
                insights.append(Insight(
                    category: .usage,
                    title: String(localized: "insight.usage.rising.title"),
                    message: String(localized: "insight.usage.rising.message"),
                    severity: .positive,
                    icon: "arrow.up.right"
                ))
            } else if recentAvg < olderAvg * 0.7 && olderAvg > 2 {
                insights.append(Insight(
                    category: .usage,
                    title: String(localized: "insight.usage.declining.title"),
                    message: String(localized: "insight.usage.declining.message"),
                    severity: .warning,
                    icon: "arrow.down.right"
                ))
            }
        }

        if let mostUsed = analytics.mostUsedFeature {
            insights.append(Insight(
                category: .usage,
                title: String(localized: "insight.usage.favorite.title"),
                message: String(localized: "insight.usage.favorite.message \(mostUsed.label)"),
                severity: .neutral,
                icon: "star.fill"
            ))
        }

        if analytics.totalSessions >= 10 {
            insights.append(Insight(
                category: .usage,
                title: String(localized: "insight.usage.dedicated.title"),
                message: String(localized: "insight.usage.dedicated.message \(analytics.totalSessions)"),
                severity: .positive,
                icon: "heart.fill"
            ))
        }

        return insights
    }

    // MARK: - Task Insights

    private static func taskInsights(store: TaskStore) -> [Insight] {
        var insights: [Insight] = []

        let stats = store.stats
        if stats.total > 5 && stats.completionRate >= 0.8 {
            insights.append(Insight(
                category: .task,
                title: String(localized: "insight.task.excellent.title"),
                message: String(localized: "insight.task.excellent.message \(Int(stats.completionRate * 100))"),
                severity: .positive,
                icon: "checkmark.seal.fill"
            ))
        }

        if stats.overdue > 0 {
            insights.append(Insight(
                category: .task,
                title: String(localized: "insight.task.overdue.title"),
                message: String(localized: "insight.task.overdue.message \(stats.overdue)"),
                severity: stats.overdue > 3 ? .critical : .warning,
                icon: "exclamationmark.triangle.fill"
            ))
        }

        let completedWithDates = store.items.filter { $0.isCompleted && $0.completedAt != nil }
        if completedWithDates.count >= 3 {
            let times = completedWithDates.compactMap { task -> TimeInterval? in
                guard let completed = task.completedAt else { return nil }
                return completed.timeIntervalSince(task.createdAt)
            }
            let avgTime = times.reduce(0, +) / Double(times.count)
            let hours = Int(avgTime) / 3600
            if hours > 0 {
                insights.append(Insight(
                    category: .task,
                    title: String(localized: "insight.task.avgtime.title"),
                    message: String(localized: "insight.task.avgtime.message \(hours)"),
                    severity: .neutral,
                    icon: "clock.fill"
                ))
            }
        }

        if stats.total > 0 && stats.pending == 0 && stats.total > 0 {
            insights.append(Insight(
                category: .task,
                title: String(localized: "insight.task.allcomplete.title"),
                message: String(localized: "insight.task.allcomplete.message"),
                severity: .positive,
                icon: "checkmark.circle.fill"
            ))
        }

        return insights
    }

    // MARK: - Chat Insights

    private static func chatInsights(store: AriaChatStore) -> [Insight] {
        var insights: [Insight] = []

        let analytics = store.analytics
        if analytics.totalQuestions >= 5 {
            insights.append(Insight(
                category: .chat,
                title: String(localized: "insight.chat.engagement.title"),
                message: String(localized: "insight.chat.engagement.message \(analytics.totalQuestions)"),
                severity: .neutral,
                icon: "bubble.left.and.bubble.right.fill"
            ))
        }

        if analytics.openQuestions > 3 {
            insights.append(Insight(
                category: .chat,
                title: String(localized: "insight.chat.open.title"),
                message: String(localized: "insight.chat.open.message \(analytics.openQuestions)"),
                severity: .warning,
                icon: "questionmark.circle.fill"
            ))
        }

        if analytics.completionRate > 0.7 && analytics.totalQuestions >= 3 {
            insights.append(Insight(
                category: .chat,
                title: String(localized: "insight.chat.resolved.title"),
                message: String(localized: "insight.chat.resolved.message \(Int(analytics.completionRate * 100))"),
                severity: .positive,
                icon: "checkmark.bubble.fill"
            ))
        }

        return insights
    }

    // MARK: - Training Insights

    private static func trainingInsights(store: NodeRPGStore) -> [Insight] {
        var insights: [Insight] = []

        if store.totalTrainingActions > 20 {
            insights.append(Insight(
                category: .training,
                title: String(localized: "insight.training.dedicated.title"),
                message: String(localized: "insight.training.dedicated.message \(store.totalTrainingActions)"),
                severity: .positive,
                icon: "sparkles"
            ))
        }

        if store.fortifiedCount > 0 && store.fortifiedCount % 16 == 0 {
            insights.append(Insight(
                category: .training,
                title: String(localized: "insight.training.milestone.title"),
                message: String(localized: "insight.training.milestone.message \(store.fortifiedCount)"),
                severity: .positive,
                icon: "star.fill"
            ))
        }

        return insights
    }

    // MARK: - Streak Insights

    private static func streakInsights(gamification: GamificationManager) -> [Insight] {
        var insights: [Insight] = []

        let streaks = gamification.streaks
        if let daily = streaks.first(where: { $0.type == .daily }), daily.currentCount >= 3 {
            insights.append(Insight(
                category: .streak,
                title: String(localized: "insight.streak.onfire.title"),
                message: String(localized: "insight.streak.onfire.message \(daily.currentCount)"),
                severity: .positive,
                icon: "flame.fill"
            ))
        }

        if let daily = streaks.first(where: { $0.type == .daily }), daily.currentCount == 0 && daily.bestCount >= 5 {
            insights.append(Insight(
                category: .streak,
                title: String(localized: "insight.streak.broken.title"),
                message: String(localized: "insight.streak.broken.message \(daily.bestCount)"),
                severity: .warning,
                icon: "flame"
            ))
        }

        if gamification.unlockedBadgeCount >= 3 {
            insights.append(Insight(
                category: .streak,
                title: String(localized: "insight.streak.badges.title"),
                message: String(localized: "insight.streak.badges.message \(gamification.unlockedBadgeCount)"),
                severity: .positive,
                icon: "rosette"
            ))
        }

        return insights
    }

    // MARK: - Heatmap

    public static func generateHeatmap(analytics: AnalyticsManager) -> [ActivityHeatmapDay] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let dayFormatter = DateFormatter()
        dayFormatter.locale = Locale.current
        dayFormatter.dateFormat = "EEEE"

        return analytics.dailyActivity.map { entry in
            let date = calendar.startOfDay(for: entry.date)
            let components = calendar.dateComponents([.weekday, .weekOfMonth], from: date)
            let dayOfWeek = (components.weekday ?? 1) - 1
            let weekOfMonth = (components.weekOfMonth ?? 1) - 1
            let total = entry.totalActions
            let intensity = Self.intensity(for: total)

            return ActivityHeatmapDay(
                date: date,
                dayOfWeek: dayOfWeek,
                weekOfMonth: weekOfMonth,
                totalActions: total,
                intensity: intensity
            )
        }
    }

    private static func intensity(for actions: Int) -> HeatmapIntensity {
        switch actions {
        case 0: .none
        case 1...2: .low
        case 3...5: .medium
        case 6...10: .high
        default: .veryHigh
        }
    }

    // MARK: - Trends

    public static func computeTrends(analytics: AnalyticsManager) -> [TrendData] {
        let activity = analytics.dailyActivity
        guard activity.count >= 3 else { return [] }

        let recent7 = Array(activity.suffix(7))
        let older7 = Array(activity.prefix(max(0, activity.count - 7)))

        let recentAvg = Double(recent7.reduce(0) { $0 + $1.totalActions }) / Double(max(recent7.count, 1))
        let olderAvg = older7.isEmpty ? recentAvg : Double(older7.reduce(0) { $0 + $1.totalActions }) / Double(older7.count)

        var trends: [TrendData] = []

        let launchValues = recent7.map { Double($0.launches) }
        let launchDirection: TrendDirection = recentAvg > olderAvg ? .rising : (recentAvg < olderAvg ? .falling : .stable)
        trends.append(TrendData(label: String(localized: "trend.launches"), values: launchValues, direction: launchDirection))

        let chatValues = recent7.map { Double($0.chats) }
        let chatOlderAvg = older7.isEmpty ? chatValues.reduce(0, +) / Double(max(chatValues.count, 1)) : Double(older7.reduce(0) { $0 + $1.chats }) / Double(older7.count)
        let chatRecentAvg = chatValues.reduce(0, +) / Double(max(chatValues.count, 1))
        let chatDirection: TrendDirection = chatRecentAvg > chatOlderAvg ? .rising : (chatRecentAvg < chatOlderAvg ? .falling : .stable)
        trends.append(TrendData(label: String(localized: "trend.chats"), values: chatValues, direction: chatDirection))

        let searchValues = recent7.map { Double($0.searches) }
        let searchOlderAvg = older7.isEmpty ? searchValues.reduce(0, +) / Double(max(searchValues.count, 1)) : Double(older7.reduce(0) { $0 + $1.searches }) / Double(older7.count)
        let searchRecentAvg = searchValues.reduce(0, +) / Double(max(searchValues.count, 1))
        let searchDirection: TrendDirection = searchRecentAvg > searchOlderAvg ? .rising : (searchRecentAvg < searchOlderAvg ? .falling : .stable)
        trends.append(TrendData(label: String(localized: "trend.searches"), values: searchValues, direction: searchDirection))

        return trends
    }

    // MARK: - Task Analytics

    public static func computeTaskAnalytics(store: TaskStore) -> TaskAnalytics {
        let stats = store.stats

        let completedWithDates = store.items.filter { $0.isCompleted && $0.completedAt != nil }
        let avgTime: TimeInterval? = {
            guard completedWithDates.count >= 2 else { return nil }
            let times = completedWithDates.compactMap { task -> TimeInterval? in
                guard let completed = task.completedAt else { return nil }
                return completed.timeIntervalSince(task.createdAt)
            }
            return times.reduce(0, +) / Double(times.count)
        }()

        var completionByPriority: [String: Double] = [:]
        for priority in TaskPriority.allCases {
            let total = store.items.filter { $0.priority == priority }.count
            let completed = store.items.filter { $0.priority == priority && $0.isCompleted }.count
            if total > 0 {
                completionByPriority[priority.rawValue] = Double(completed) / Double(total)
            }
        }

        let overdueRate = stats.total > 0 ? Double(stats.overdue) / Double(stats.total) : 0
        let productivityScore = min(100, Int(stats.completionRate * 70 + (1 - overdueRate) * 30))

        return TaskAnalytics(
            avgTimeToComplete: avgTime,
            completionByPriority: completionByPriority,
            overdueRate: overdueRate,
            productivityScore: Double(productivityScore)
        )
    }

    // MARK: - Usage Pattern

    public static func computeUsagePattern(analytics: AnalyticsManager) -> UsagePattern {
        let activity = analytics.dailyActivity
        guard !activity.isEmpty else { return UsagePattern() }

        let totalActions = activity.reduce(0) { $0 + $1.totalActions }
        let avgDaily = Double(totalActions) / Double(max(activity.count, 1))
        let activeDays = activity.filter { $0.totalActions > 0 }.count

        let dayFormatter = DateFormatter()
        dayFormatter.locale = Locale.current
        dayFormatter.dateFormat = "EEEE"

        var dayTotals: [String: Int] = [:]
        for entry in activity {
            let dayName = dayFormatter.string(from: entry.date)
            dayTotals[dayName, default: 0] += entry.totalActions
        }
        let peakDay = dayTotals.max(by: { $0.value < $1.value })?.key ?? ""

        return UsagePattern(
            peakHour: 12,
            peakDay: peakDay,
            avgDailyActions: avgDaily,
            activeDays: activeDays,
            totalDays: activity.count
        )
    }

    // MARK: - Overall Score

    public static func computeOverallScore(
        analytics: AnalyticsManager,
        taskStore: TaskStore,
        chatStore: AriaChatStore,
        gamification: GamificationManager
    ) -> OverallScore {
        var breakdown: [String: Int] = [:]

        let usageScore = min(30, analytics.totalSessions * 3)
        breakdown[String(localized: "score.usage")] = usageScore

        let taskStats = taskStore.stats
        let taskScore = min(30, Int(taskStats.completionRate * 30))
        breakdown[String(localized: "score.tasks")] = taskScore

        let chatScore = min(20, chatStore.analytics.totalQuestions * 2)
        breakdown[String(localized: "score.chat")] = chatScore

        let gamScore = min(20, gamification.userProfile.level * 4)
        breakdown[String(localized: "score.gamification")] = gamScore

        let total = usageScore + taskScore + chatScore + gamScore

        let label: String
        switch total {
        case 0..<25: label = String(localized: "score.label.beginner")
        case 25..<50: label = String(localized: "score.label.growing")
        case 50..<75: label = String(localized: "score.label.advanced")
        default: label = String(localized: "score.label.expert")
        }

        return OverallScore(score: total, label: label, breakdown: breakdown)
    }
}

// MARK: - InsightSeverity Extension

extension InsightSeverity {
    var sortWeight: Int {
        switch self {
        case .critical: 0
        case .warning: 1
        case .neutral: 2
        case .positive: 3
        }
    }
}
