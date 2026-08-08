import XCTest
@testable import AegisMobile

final class InsightsTests: XCTestCase {

    // MARK: - Insight Model

    func testInsightCreation() {
        let insight = Insight(
            category: .usage,
            title: "Test Insight",
            message: "This is a test",
            severity: .positive,
            icon: "star.fill"
        )
        XCTAssertEqual(insight.category, .usage)
        XCTAssertEqual(insight.title, "Test Insight")
        XCTAssertEqual(insight.severity, .positive)
    }

    func testInsightCategoryAllCases() {
        XCTAssertEqual(InsightCategory.allCases.count, 6)
    }

    func testInsightSeverityAllCases() {
        XCTAssertEqual(InsightSeverity.allCases.count, 4)
    }

    func testInsightSeveritySortWeight() {
        XCTAssertEqual(InsightSeverity.critical.sortWeight, 0)
        XCTAssertEqual(InsightSeverity.warning.sortWeight, 1)
        XCTAssertEqual(InsightSeverity.neutral.sortWeight, 2)
        XCTAssertEqual(InsightSeverity.positive.sortWeight, 3)
    }

    // MARK: - Heatmap

    func testHeatmapDayCreation() {
        let day = ActivityHeatmapDay(
            date: Date(),
            dayOfWeek: 1,
            weekOfMonth: 0,
            totalActions: 5,
            intensity: .medium
        )
        XCTAssertEqual(day.totalActions, 5)
        XCTAssertEqual(day.intensity, .medium)
    }

    func testHeatmapIntensityAllCases() {
        XCTAssertEqual(HeatmapIntensity.allCases.count, 5)
    }

    // MARK: - TrendData

    func testTrendDataCreation() {
        let trend = TrendData(
            label: "Chats",
            values: [1, 2, 3, 4, 5],
            direction: .rising
        )
        XCTAssertEqual(trend.label, "Chats")
        XCTAssertEqual(trend.average, 3.0, accuracy: 0.01)
        XCTAssertEqual(trend.latest, 5.0)
        XCTAssertEqual(trend.direction, .rising)
    }

    func testTrendDataAverage() {
        let trend = TrendData(label: "Test", values: [10, 20, 30], direction: .stable)
        XCTAssertEqual(trend.average, 20.0, accuracy: 0.01)
    }

    func testTrendDataEmptyValues() {
        let trend = TrendData(label: "Empty", values: [], direction: .stable)
        XCTAssertEqual(trend.average, 0)
        XCTAssertEqual(trend.latest, 0)
    }

    func testTrendDirectionAllCases() {
        XCTAssertEqual(TrendDirection.allCases.count, 3)
    }

    // MARK: - TaskAnalytics

    func testTaskAnalyticsCreation() {
        let analytics = TaskAnalytics(
            avgTimeToComplete: 3600,
            completionByPriority: ["high": 0.8, "low": 0.5],
            overdueRate: 0.1,
            productivityScore: 85
        )
        XCTAssertEqual(analytics.avgTimeToComplete, 3600)
        XCTAssertEqual(analytics.overdueRate, 0.1, accuracy: 0.01)
        XCTAssertEqual(analytics.productivityScore, 85, accuracy: 0.01)
    }

    func testTaskAnalyticsDefaults() {
        let analytics = TaskAnalytics()
        XCTAssertNil(analytics.avgTimeToComplete)
        XCTAssertTrue(analytics.completionByPriority.isEmpty)
        XCTAssertEqual(analytics.overdueRate, 0)
    }

    // MARK: - UsagePattern

    func testUsagePatternCreation() {
        let pattern = UsagePattern(
            peakHour: 14,
            peakDay: "Monday",
            avgDailyActions: 5.5,
            activeDays: 20,
            totalDays: 30
        )
        XCTAssertEqual(pattern.peakHour, 14)
        XCTAssertEqual(pattern.avgDailyActions, 5.5, accuracy: 0.01)
        XCTAssertEqual(pattern.activeDays, 20)
        XCTAssertEqual(pattern.activityRate, 20.0 / 30.0, accuracy: 0.01)
    }

    func testUsagePatternDefaults() {
        let pattern = UsagePattern()
        XCTAssertEqual(pattern.activityRate, 0)
        XCTAssertEqual(pattern.totalDays, 0)
    }

    // MARK: - OverallScore

    func testOverallScoreCreation() {
        let score = OverallScore(score: 75, label: "Advanced", breakdown: ["Usage": 20, "Tasks": 30])
        XCTAssertEqual(score.score, 75)
        XCTAssertEqual(score.label, "Advanced")
        XCTAssertEqual(score.breakdown.count, 2)
    }

    // MARK: - InsightsEngine

    func testInsightsEngineTaskAnalytics() {
        let store = TaskStore()
        store.createTask(title: "A", priority: .high)
        store.createTask(title: "B", priority: .low)
        store.completeTask(store.items[0])

        let analytics = InsightsEngine.computeTaskAnalytics(store: store)
        XCTAssertEqual(analytics.completionByPriority.count, 2)
        XCTAssertNotNil(analytics.completionByPriority["high"])
        XCTAssertEqual(analytics.completionByPriority["high"], 1.0, accuracy: 0.01)
        XCTAssertEqual(analytics.completionByPriority["low"], 0.0, accuracy: 0.01)
    }

    func testInsightsEngineUsagePattern() {
        let manager = AnalyticsManager()
        let pattern = InsightsEngine.computeUsagePattern(analytics: manager)
        XCTAssertEqual(pattern.totalDays, 0)
    }

    func testInsightsEngineOverallScore() {
        let analytics = AnalyticsManager()
        let taskStore = TaskStore()
        let chatStore = AriaChatStore()
        let gamification = GamificationManager()

        let score = InsightsEngine.computeOverallScore(
            analytics: analytics,
            taskStore: taskStore,
            chatStore: chatStore,
            gamification: gamification
        )
        XCTAssertGreaterThanOrEqual(score.score, 0)
        XCTAssertLessThanOrEqual(score.score, 100)
    }

    func testInsightsEngineHeatmap() {
        let manager = AnalyticsManager()
        let heatmap = InsightsEngine.generateHeatmap(analytics: manager)
        XCTAssertTrue(heatmap.isEmpty)
    }

    func testInsightsEngineTrends() {
        let manager = AnalyticsManager()
        let trends = InsightsEngine.computeTrends(analytics: manager)
        XCTAssertTrue(trends.isEmpty)
    }

    // MARK: - Integration

    func testInsightsEngineGenerateInsights() {
        let analytics = AnalyticsManager()
        let taskStore = TaskStore()
        let chatStore = AriaChatStore()
        let rpgStore = NodeRPGStore()
        let gamification = GamificationManager()
        let importStore = AegisImportStore()

        let insights = InsightsEngine.generateInsights(
            analytics: analytics,
            taskStore: taskStore,
            chatStore: chatStore,
            rpgStore: rpgStore,
            gamification: gamification,
            importStore: importStore
        )
        XCTAssertNotNil(insights)
    }
}
