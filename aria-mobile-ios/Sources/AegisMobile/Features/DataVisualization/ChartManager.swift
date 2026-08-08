import Foundation
import SwiftUI
import Observation

// MARK: - ChartManager

@MainActor
@Observable
public final class ChartManager {
    public var configs: [ChartConfig]
    public var selectedDataSource: ChartDataSource = .dailyActivity
    public var selectedChartType: ChartType = .bar
    public var selectedAggregation: ChartAggregation = .none
    public var showGridLines = true
    public var showDataLabels = false
    public var animationEnabled = true
    public var colorScheme: ChartColorScheme = .system

    private let configKey = "aegis_chart_manager_v1"
    private let maxCompositionSlices = 5

    public init() {
        self.configs = PersistenceHelper.loadOrDefault([ChartConfig].self, forKey: configKey, defaultValue: ChartManager.defaultConfigs)
    }

    // MARK: - Default Configs

    public static let defaultConfigs: [ChartConfig] = [
        ChartConfig(title: aegisLocalized("chart.title.dailyActivity"), dataSource: .dailyActivity, chartType: .bar),
        ChartConfig(title: aegisLocalized("chart.title.featureUsage"), dataSource: .featureUsage, chartType: .pie),
        ChartConfig(title: aegisLocalized("chart.title.storageDistribution"), dataSource: .storageDistribution, chartType: .pie),
        ChartConfig(title: aegisLocalized("chart.title.syncHistory"), dataSource: .syncHistory, chartType: .line),
        ChartConfig(title: aegisLocalized("chart.title.gamificationProgress"), dataSource: .gamificationProgress, chartType: .line),
        ChartConfig(title: aegisLocalized("chart.title.exportHistory"), dataSource: .exportHistory, chartType: .bar),
    ]

    // MARK: - Data Preparation

    public func prepareData(for source: ChartDataSource, analytics: AnalyticsManager, storage: StorageAnalyzer) -> [ChartDataPoint] {
        switch source {
        case .dailyActivity:
            return prepareDailyActivityData(analytics: analytics)
        case .featureUsage:
            return prepareFeatureUsageData(analytics: analytics)
        case .storageDistribution:
            return prepareStorageData(storage: storage)
        case .syncHistory:
            return prepareSyncData()
        case .gamificationProgress:
            return prepareGamificationData()
        case .exportHistory:
            return prepareExportData()
        }
    }

    private func prepareDailyActivityData(analytics: AnalyticsManager) -> [ChartDataPoint] {
        analytics.dailyActivity.suffix(14).map { entry in
            ChartDataPoint(
                label: entry.date.formatted(.dateTime.day().month()),
                value: Double(entry.totalActions),
                category: aegisLocalized("chart.category.actions"),
                date: entry.date
            )
        }
    }

    private func prepareFeatureUsageData(analytics: AnalyticsManager) -> [ChartDataPoint] {
        analytics.featureUsage.prefix(10).map { entry in
            ChartDataPoint(
                label: entry.feature.label,
                value: Double(entry.count),
                category: aegisLocalized("chart.category.usage")
            )
        }
    }

    private func prepareStorageData(storage: StorageAnalyzer) -> [ChartDataPoint] {
        storage.moduleStorage.map { entry in
            ChartDataPoint(
                label: entry.module.label,
                value: Double(entry.byteSize),
                category: aegisLocalized("chart.category.storage")
            )
        }
    }

    private func prepareSyncData() -> [ChartDataPoint] {
        let history: [SyncHistoryEntry] = PersistenceHelper.loadOrDefault([SyncHistoryEntry].self, forKey: "aegis_sync_history", defaultValue: [])
        let grouped = Dictionary(grouping: history, by: { Calendar.current.startOfDay(for: $0.timestamp) })
        return grouped.map { (date, entries) in
            ChartDataPoint(
                label: date.formatted(.dateTime.day().month()),
                value: Double(entries.count),
                category: aegisLocalized("chart.category.syncs"),
                date: date
            )
        }.sorted { lhs, rhs in
            switch (lhs.date, rhs.date) {
            case let (lhsDate?, rhsDate?):
                lhsDate < rhsDate
            default:
                lhs.label < rhs.label
            }
        }
    }

    private func prepareGamificationData() -> [ChartDataPoint] {
        let profile: UserProfile = PersistenceHelper.loadOrDefault(UserProfile.self, forKey: "aegis_gamification_profile", defaultValue: UserProfile())
        return [
            ChartDataPoint(label: aegisLocalized("chart.category.level"), value: Double(profile.level)),
            ChartDataPoint(label: aegisLocalized("chart.category.xp"), value: Double(profile.xp)),
        ]
    }

    private func prepareExportData() -> [ChartDataPoint] {
        let history: [ExportHistoryEntry] = PersistenceHelper.loadOrDefault([ExportHistoryEntry].self, forKey: "aegis_export_history", defaultValue: [])
        let grouped = Dictionary(grouping: history, by: { $0.format })
        return grouped.map { (format, entries) in
            ChartDataPoint(
                label: format.rawValue,
                value: Double(entries.count),
                category: aegisLocalized("chart.category.exports")
            )
        }
    }

    // MARK: - Aggregation

    public func aggregate(_ data: [ChartDataPoint], using aggregation: ChartAggregation) -> [ChartDataPoint] {
        guard aggregation != .none else { return data }

        let plottableData = data.filter(\.isPlottable)
        let grouped = Dictionary(grouping: plottableData, by: aggregationGroup(for:))
        return grouped.map { (group, points) in
            let values = points.map(\.value)
            let aggregatedValue: Double
            switch aggregation {
            case .sum: aggregatedValue = values.reduce(0, +)
            case .average: aggregatedValue = values.isEmpty ? 0 : values.reduce(0, +) / Double(values.count)
            case .max: aggregatedValue = values.max() ?? 0
            case .min: aggregatedValue = values.min() ?? 0
            case .count: aggregatedValue = Double(values.count)
            case .none: aggregatedValue = values.reduce(0, +)
            }
            return ChartDataPoint(
                label: group.label,
                value: aggregatedValue,
                category: group.category,
                date: group.date,
                xValue: group.xValue
            )
        }.sorted { lhs, rhs in
            switch (lhs.date, rhs.date, lhs.xValue, rhs.xValue) {
            case let (lhsDate?, rhsDate?, _, _):
                lhsDate < rhsDate
            case let (_, _, lhsX?, rhsX?):
                lhsX < rhsX
            default:
                lhs.label < rhs.label
            }
        }
    }

    private func aggregationGroup(for point: ChartDataPoint) -> ChartAggregationGroup {
        if let date = point.date {
            return ChartAggregationGroup(label: point.label, category: point.category, date: date, xValue: nil)
        }
        if let xValue = point.xValue, xValue.isFinite {
            return ChartAggregationGroup(label: point.label, category: point.category, date: nil, xValue: xValue)
        }
        return ChartAggregationGroup(label: point.category, category: point.category, date: nil, xValue: nil)
    }

    // MARK: - Chart Readiness

    public func readiness(for chartType: ChartType, data: [ChartDataPoint]) -> ChartReadiness {
        let plottableData = data.filter(\.isPlottable)
        guard !plottableData.isEmpty else { return .empty }

        switch chartType {
        case .line, .area:
            let labelPoints = Set(plottableData.map(\.label)).count
            let pointCount = plottableData.allSatisfy({ $0.date != nil })
                ? Set(plottableData.compactMap(\.date)).count
                : labelPoints
            return pointCount >= 8 ? .ready : .sparseTrend(current: pointCount, recommended: 8)
        case .scatter:
            guard plottableData.allSatisfy({ $0.plottedXValue != nil }) else {
                return .missingScatterXValues
            }
            return plottableData.count >= 12 ? .ready : .sparseScatter(current: plottableData.count, recommended: 12)
        case .bar:
            let categories = Set(plottableData.map(\.label)).count
            return categories >= 2 ? .ready : .sparseCategory(current: categories, recommended: 2)
        case .pie:
            let positiveSlices = Set(plottableData.filter(\.isPositivePlottable).map(\.label)).count
            return positiveSlices >= 2 ? .ready : .sparseCategory(current: positiveSlices, recommended: 2)
        }
    }

    public func preferredFallback(for chartType: ChartType, data: [ChartDataPoint]) -> ChartType {
        preferredFallback(for: chartType, readiness: readiness(for: chartType, data: data), data: data)
    }

    private func preferredFallback(for chartType: ChartType, readiness: ChartReadiness, data: [ChartDataPoint]) -> ChartType {
        switch readiness {
        case .ready:
            chartType
        case .empty:
            chartType
        case .sparseTrend:
            data.count <= 3 ? .bar : chartType
        case .sparseScatter:
            .bar
        case .missingScatterXValues:
            .bar
        case .sparseCategory:
            chartType == .pie ? .bar : chartType
        }
    }

    public func displayPlan(for chartType: ChartType, data: [ChartDataPoint]) -> ChartDisplayPlan {
        let readiness = readiness(for: chartType, data: data)
        let displayedChartType = preferredFallback(for: chartType, readiness: readiness, data: data)
        return ChartDisplayPlan(
            requestedChartType: chartType,
            displayedChartType: displayedChartType,
            readiness: readiness
        )
    }

    public func presentationData(for chartType: ChartType, data: [ChartDataPoint]) -> [ChartDataPoint] {
        switch chartType {
        case .bar:
            guard data.allSatisfy({ $0.date == nil && $0.xValue == nil }) else { return data }
            return data.sorted(by: descendingValueThenLabel)
        case .pie:
            return groupedCompositionData(data)
        case .line, .area, .scatter:
            return data
        }
    }

    public func evidenceCaption(for source: ChartDataSource, data: [ChartDataPoint], aggregation: ChartAggregation) -> String {
        let summary = ChartDatasetSummary(data: data)
        return "\(summary.pointCountLabel). \(source.evidenceCaption) Aggregation: \(aggregation.label)."
    }

    public func presentationNotice(for chartType: ChartType, originalData: [ChartDataPoint], presentedData: [ChartDataPoint]) -> String? {
        guard chartType == .pie else { return nil }

        let originalPositiveCount = originalData.filter(\.isPositivePlottable).count
        let omittedNonPositiveCount = originalData.filter { $0.isPlottable && !$0.isPositivePlottable }.count
        let groupedCount = max(0, originalPositiveCount - maxCompositionSlices)
        let positiveTotal = originalData.filter(\.isPositivePlottable).map(\.value).reduce(0, +)
        var messages: [String] = []

        if groupedCount > 0, presentedData.contains(where: { $0.label == aegisLocalized("chart.other") }) {
            let otherValue = presentedData.first(where: { $0.label == aegisLocalized("chart.other") })?.value ?? 0
            let otherShare = positiveTotal > 0 ? otherValue / positiveTotal : 0
            let otherPercent = String(format: "%.1f", otherShare * 100)
            let formattedOtherValue = ChartDataPoint(label: aegisLocalized("chart.other"), value: otherValue).formattedValue
            messages.append(aegisLocalizedFormat("chart.presentation.notice.grouped", "\(groupedCount)", formattedOtherValue, "\(otherPercent)%"))
        }

        if omittedNonPositiveCount > 0 {
            messages.append(aegisLocalizedFormat("chart.presentation.notice.omitted", "\(omittedNonPositiveCount)"))
        }

        return messages.isEmpty ? nil : messages.joined(separator: " ")
    }

    private func descendingValueThenLabel(_ lhs: ChartDataPoint, _ rhs: ChartDataPoint) -> Bool {
        if lhs.value == rhs.value {
            return lhs.label.localizedStandardCompare(rhs.label) == .orderedAscending
        }
        return lhs.value > rhs.value
    }

    private func groupedCompositionData(_ data: [ChartDataPoint]) -> [ChartDataPoint] {
        let positiveData = data
            .filter(\.isPositivePlottable)
            .sorted(by: descendingValueThenLabel)

        guard positiveData.count > maxCompositionSlices else { return positiveData }

        let visibleData = Array(positiveData.prefix(maxCompositionSlices))
        let otherValue = positiveData.dropFirst(maxCompositionSlices).map(\.value).reduce(0, +)
        guard otherValue > 0 else { return visibleData }

        return visibleData + [
            ChartDataPoint(
                label: aegisLocalized("chart.other"),
                value: otherValue,
                category: visibleData.first?.category ?? ""
            )
        ]
    }

    // MARK: - Config Management

    public func addConfig(_ config: ChartConfig) {
        configs.append(config)
        save()
    }

    public func removeConfig(id: UUID) {
        configs.removeAll { $0.id == id }
        save()
    }

    public func updateConfig(_ config: ChartConfig) {
        if let index = configs.firstIndex(where: { $0.id == config.id }) {
            configs[index] = config
            save()
        }
    }

    public func toggleVisibility(id: UUID) {
        if let index = configs.firstIndex(where: { $0.id == id }) {
            configs[index] = ChartConfig(
                id: configs[index].id,
                title: configs[index].title,
                dataSource: configs[index].dataSource,
                chartType: configs[index].chartType,
                aggregation: configs[index].aggregation,
                isVisible: !configs[index].isVisible,
                maxHeight: configs[index].maxHeight
            )
            save()
        }
    }

    public func resetToDefaults() {
        configs = ChartManager.defaultConfigs
        save()
    }

    // MARK: - Persistence

    private func save() {
        PersistenceHelper.save(configs, forKey: configKey)
    }
}

private struct ChartAggregationGroup: Hashable {
    let label: String
    let category: String
    let date: Date?
    let xValue: Double?
}
