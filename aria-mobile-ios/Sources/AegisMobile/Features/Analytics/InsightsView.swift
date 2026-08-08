import SwiftUI

public struct InsightsView: View {
    @Environment(AnalyticsManager.self) private var analytics
    @Environment(TaskStore.self) private var taskStore
    @Environment(AriaChatStore.self) private var chatStore
    @Environment(NodeRPGStore.self) private var rpgStore
    @Environment(GamificationManager.self) private var gamification
    @Environment(AegisImportStore.self) private var importStore

    @State private var insights: [Insight] = []
    @State private var heatmap: [ActivityHeatmapDay] = []
    @State private var trends: [TrendData] = []
    @State private var taskAnalytics = TaskAnalytics()
    @State private var usagePattern = UsagePattern()
    @State private var overallScore = OverallScore(score: 0, label: "")

    public init() {}

    public var body: some View {
        List {
            overallScoreSection

            insightsSection

            if !trends.isEmpty {
                trendsSection
            }

            if !heatmap.isEmpty {
                heatmapSection
            }

            taskAnalyticsSection

            usagePatternSection
        }
        .navigationTitle(String(localized: "insights.title"))
        .task {
            refresh()
        }
        .refreshable {
            refresh()
        }
    }

    // MARK: - Overall Score

    private var overallScoreSection: some View {
        Section(String(localized: "insights.section.score")) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .bottom) {
                    Text("\(overallScore.score)")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(scoreColor)
                    Text(String(localized: "insights.score.outof100"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)
                }
                Text(overallScore.label)
                    .font(.headline)

                ForEach(overallScore.breakdown.sorted(by: { $0.value > $1.value }), id: \.key) { key, value in
                    HStack {
                        Text(key)
                            .font(.caption)
                        Spacer()
                        ProgressView(value: Double(value), total: 30)
                            .frame(width: 80)
                        Text("\(value)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private var scoreColor: Color {
        switch overallScore.score {
        case 0..<25: .red
        case 25..<50: .orange
        case 50..<75: .blue
        default: .green
        }
    }

    // MARK: - Insights

    private var insightsSection: some View {
        Section(String(localized: "insights.section.insights")) {
            if insights.isEmpty {
                Text(String(localized: "insights.empty"))
                    .foregroundStyle(.secondary)
                    .font(.footnote)
            } else {
                ForEach(insights) { insight in
                    InsightRow(insight: insight)
                }
            }
        }
    }

    // MARK: - Trends

    private var trendsSection: some View {
        Section(String(localized: "insights.section.trends")) {
            ForEach(trends, id: \.label) { trend in
                TrendRow(trend: trend)
            }
        }
    }

    // MARK: - Heatmap

    private var heatmapSection: some View {
        Section(String(localized: "insights.section.heatmap")) {
            HeatmapGrid(days: heatmap)
                .frame(height: 120)
                .accessibilityLabel(String(localized: "insights.heatmap.label"))
        }
    }

    // MARK: - Task Analytics

    private var taskAnalyticsSection: some View {
        Section(String(localized: "insights.section.taskanalytics")) {
            if taskStore.stats.total > 0 {
                LabeledContent(String(localized: "insights.tasks.productivity"), value: "\(Int(taskAnalytics.productivityScore))%")
                    .accessibilityElement(children: .combine)

                if let avgTime = taskAnalytics.avgTimeToComplete {
                    let hours = Int(avgTime) / 3600
                    let minutes = (Int(avgTime) % 3600) / 60
                    LabeledContent(String(localized: "insights.tasks.avgtime"), value: "\(hours)h \(minutes)m")
                        .accessibilityElement(children: .combine)
                }

                LabeledContent(String(localized: "insights.tasks.overduerate"), value: String(format: "%.0f%%", taskAnalytics.overdueRate * 100))
                    .accessibilityElement(children: .combine)

                ForEach(TaskPriority.allCases, id: \.self) { priority in
                    if let rate = taskAnalytics.completionByPriority[priority.rawValue] {
                        HStack {
                            Image(systemName: priority.systemImage)
                                .foregroundStyle(.secondary)
                            Text(priority.label)
                            Spacer()
                            ProgressView(value: rate)
                                .frame(width: 60)
                            Text("\(Int(rate * 100))%")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            } else {
                Text(String(localized: "insights.tasks.empty"))
                    .foregroundStyle(.secondary)
                    .font(.footnote)
            }
        }
    }

    // MARK: - Usage Pattern

    private var usagePatternSection: some View {
        Section(String(localized: "insights.section.pattern")) {
            if usagePattern.totalDays > 0 {
                LabeledContent(String(localized: "insights.pattern.avgdaily"), value: String(format: "%.1f", usagePattern.avgDailyActions))
                    .accessibilityElement(children: .combine)
                LabeledContent(String(localized: "insights.pattern.activedays"), value: "\(usagePattern.activeDays)/\(usagePattern.totalDays)")
                    .accessibilityElement(children: .combine)
                LabeledContent(String(localized: "insights.pattern.activityrate"), value: String(format: "%.0f%%", usagePattern.activityRate * 100))
                    .accessibilityElement(children: .combine)
                if !usagePattern.peakDay.isEmpty {
                    LabeledContent(String(localized: "insights.pattern.peakday"), value: usagePattern.peakDay)
                        .accessibilityElement(children: .combine)
                }
            } else {
                Text(String(localized: "insights.pattern.empty"))
                    .foregroundStyle(.secondary)
                    .font(.footnote)
            }
        }
    }

    // MARK: - Refresh

    private func refresh() {
        insights = InsightsEngine.generateInsights(
            analytics: analytics,
            taskStore: taskStore,
            chatStore: chatStore,
            rpgStore: rpgStore,
            gamification: gamification,
            importStore: importStore
        )
        heatmap = InsightsEngine.generateHeatmap(analytics: analytics)
        trends = InsightsEngine.computeTrends(analytics: analytics)
        taskAnalytics = InsightsEngine.computeTaskAnalytics(store: taskStore)
        usagePattern = InsightsEngine.computeUsagePattern(analytics: analytics)
        overallScore = InsightsEngine.computeOverallScore(
            analytics: analytics,
            taskStore: taskStore,
            chatStore: chatStore,
            gamification: gamification
        )
    }
}

// MARK: - Insight Row

private struct InsightRow: View {
    let insight: Insight

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: insight.icon)
                .foregroundStyle(severityColor)
                .frame(width: 24)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(insight.title)
                    .font(.subheadline.weight(.semibold))
                Text(insight.message)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
            Spacer()
            Circle()
                .fill(severityColor)
                .frame(width: 8, height: 8)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }

    private var severityColor: Color {
        switch insight.severity {
        case .positive: .green
        case .neutral: .blue
        case .warning: .orange
        case .critical: .red
        }
    }
}

// MARK: - Trend Row

private struct TrendRow: View {
    let trend: TrendData

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(trend.label)
                    .font(.subheadline)
                HStack(spacing: 4) {
                    Image(systemName: trend.direction.icon)
                        .font(.caption)
                    Text(trend.direction.label)
                        .font(.caption)
                }
                .foregroundStyle(directionColor)
            }
            Spacer()
            SparklineView(values: trend.values)
                .frame(width: 80, height: 24)
            Text(String(format: "%.1f", trend.average))
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var directionColor: Color {
        switch trend.direction {
        case .rising: .green
        case .falling: .red
        case .stable: .gray
        }
    }
}

// MARK: - Sparkline View

private struct SparklineView: View {
    let values: [Double]

    var body: some View {
        GeometryReader { geo in
            let maxVal = values.max() ?? 1
            let minVal = values.min() ?? 0
            let range = max(maxVal - minVal, 1)

            Path { path in
                for (index, value) in values.enumerated() {
                    let x = geo.size.width * Double(index) / Double(max(values.count - 1, 1))
                    let y = geo.size.height * (1 - (value - minVal) / range)
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(.blue, lineWidth: 1.5)
        }
    }
}

// MARK: - Heatmap Grid

private struct HeatmapGrid: View {
    let days: [ActivityHeatmapDay]

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 2) {
            ForEach(Array(days.prefix(28))) { day in
                RoundedRectangle(cornerRadius: 2)
                    .fill(color(for: day.intensity))
                    .aspectRatio(1, contentMode: .fit)
                    .accessibilityLabel("\(day.date.formatted(.dateTime.day().month())), \(day.intensity.label), \(day.totalActions) Aktionen")
            }
        }
    }

    private func color(for intensity: HeatmapIntensity) -> Color {
        switch intensity {
        case .none: Color.secondary.opacity(0.1)
        case .low: Color.green.opacity(0.3)
        case .medium: Color.green.opacity(0.5)
        case .high: Color.green.opacity(0.7)
        case .veryHigh: Color.green
        }
    }
}
