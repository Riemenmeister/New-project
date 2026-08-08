import Foundation
import SwiftUI

// MARK: - Chart Type

public enum ChartType: String, CaseIterable, Codable, Identifiable {
    case bar
    case line
    case pie
    case area
    case scatter

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .bar: aegisLocalized("chart.type.bar")
        case .line: aegisLocalized("chart.type.line")
        case .pie: aegisLocalized("chart.type.pie")
        case .area: aegisLocalized("chart.type.area")
        case .scatter: aegisLocalized("chart.type.scatter")
        }
    }

    public var icon: String {
        switch self {
        case .bar: "chart.bar"
        case .line: "chart.line.uptrend.xyaxis"
        case .pie: "chart.pie"
        case .area: "chart.xyaxis.line"
        case .scatter: "chart.dots.scatter"
        }
    }
}

// MARK: - Chart Data Source

public enum ChartDataSource: String, CaseIterable, Codable, Identifiable {
    case dailyActivity
    case featureUsage
    case storageDistribution
    case syncHistory
    case gamificationProgress
    case exportHistory

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .dailyActivity: aegisLocalized("chart.source.dailyActivity")
        case .featureUsage: aegisLocalized("chart.source.featureUsage")
        case .storageDistribution: aegisLocalized("chart.source.storageDistribution")
        case .syncHistory: aegisLocalized("chart.source.syncHistory")
        case .gamificationProgress: aegisLocalized("chart.source.gamificationProgress")
        case .exportHistory: aegisLocalized("chart.source.exportHistory")
        }
    }

    public var icon: String {
        switch self {
        case .dailyActivity: "calendar"
        case .featureUsage: "chart.bar"
        case .storageDistribution: "internaldrive"
        case .syncHistory: "arrow.triangle.2.circlepath"
        case .gamificationProgress: "star.fill"
        case .exportHistory: "square.and.arrow.up"
        }
    }

    public var evidenceCaption: String {
        switch self {
        case .dailyActivity:
            aegisLocalized("chart.source.dailyActivity.caption")
        case .featureUsage:
            aegisLocalized("chart.source.featureUsage.caption")
        case .storageDistribution:
            aegisLocalized("chart.source.storageDistribution.caption")
        case .syncHistory:
            aegisLocalized("chart.source.syncHistory.caption")
        case .gamificationProgress:
            aegisLocalized("chart.source.gamificationProgress.caption")
        case .exportHistory:
            aegisLocalized("chart.source.exportHistory.caption")
        }
    }
}

// MARK: - Chart Aggregation

public enum ChartAggregation: String, CaseIterable, Codable, Identifiable {
    case none
    case sum
    case average
    case max
    case min
    case count

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .none: aegisLocalized("chart.aggregation.none")
        case .sum: aegisLocalized("chart.aggregation.sum")
        case .average: aegisLocalized("chart.aggregation.average")
        case .max: aegisLocalized("chart.aggregation.max")
        case .min: aegisLocalized("chart.aggregation.min")
        case .count: aegisLocalized("chart.aggregation.count")
        }
    }
}

// MARK: - Chart Readiness

public enum ChartReadiness: Equatable {
    case ready
    case empty
    case sparseTrend(current: Int, recommended: Int)
    case sparseScatter(current: Int, recommended: Int)
    case missingScatterXValues
    case sparseCategory(current: Int, recommended: Int)

    public var isReady: Bool {
        self == .ready
    }

    public var message: String? {
        switch self {
        case .ready:
            nil
        case .empty:
            aegisLocalized("chart.readiness.empty")
        case let .sparseTrend(current, recommended):
            aegisLocalizedFormat("chart.readiness.sparseTrend", "\(current)", "\(recommended)")
        case let .sparseScatter(current, recommended):
            aegisLocalizedFormat("chart.readiness.sparseScatter", "\(current)", "\(recommended)")
        case .missingScatterXValues:
            aegisLocalized("chart.readiness.missingScatterXValues")
        case let .sparseCategory(current, recommended):
            aegisLocalizedFormat("chart.readiness.sparseCategory", "\(current)", "\(recommended)")
        }
    }
}

// MARK: - Chart Display Plan

public struct ChartDisplayPlan: Equatable {
    public let requestedChartType: ChartType
    public let displayedChartType: ChartType
    public let readiness: ChartReadiness

    public var usesFallback: Bool {
        requestedChartType != displayedChartType
    }

    public var noticeMessage: String? {
        readiness.message
    }

    public var fallbackMessage: String? {
        guard usesFallback else { return nil }
        return aegisLocalizedFormat("chart.fallback", displayedChartType.label, requestedChartType.label)
    }

    public var accessibilityNoticeMessage: String {
        [noticeMessage, fallbackMessage]
            .compactMap { $0 }
            .joined(separator: " ")
    }

    public init(requestedChartType: ChartType, displayedChartType: ChartType, readiness: ChartReadiness) {
        self.requestedChartType = requestedChartType
        self.displayedChartType = displayedChartType
        self.readiness = readiness
    }
}

// MARK: - Chart Config

public struct ChartConfig: Codable, Identifiable, Hashable {
    public let id: UUID
    public let title: String
    public let dataSource: ChartDataSource
    public let chartType: ChartType
    public let aggregation: ChartAggregation
    public let isVisible: Bool
    public let maxHeight: CGFloat

    public init(
        id: UUID = UUID(),
        title: String,
        dataSource: ChartDataSource,
        chartType: ChartType = .bar,
        aggregation: ChartAggregation = .none,
        isVisible: Bool = true,
        maxHeight: CGFloat = 200
    ) {
        self.id = id
        self.title = title
        self.dataSource = dataSource
        self.chartType = chartType
        self.aggregation = aggregation
        self.isVisible = isVisible
        self.maxHeight = maxHeight
    }
}

// MARK: - Chart Data Point

public struct ChartDataPoint: Identifiable, Hashable {
    public let id = UUID()
    public let label: String
    public let value: Double
    public let category: String
    public let date: Date?
    public let xValue: Double?

    public init(label: String, value: Double, category: String = "", date: Date? = nil, xValue: Double? = nil) {
        self.label = label
        self.value = value
        self.category = category
        self.date = date
        self.xValue = xValue
    }

    public var plottedXValue: Double? {
        if let xValue, xValue.isFinite {
            return xValue
        }
        return date?.timeIntervalSince1970
    }

    public var isPlottable: Bool {
        value.isFinite
    }

    public var isPositivePlottable: Bool {
        value.isFinite && value > 0
    }

    public var formattedValue: String {
        guard value.isFinite else { return "n/a" }
        let rounded = value.rounded()
        if abs(value - rounded) < 0.0001 {
            return String(format: "%.0f", value)
        }
        return String(format: "%.1f", value)
    }
}

// MARK: - Chart Dataset Summary

public struct ChartDatasetSummary: Equatable {
    public let pointCount: Int
    public let totalValue: Double
    public let minimumLabel: String?
    public let minimumValue: String?
    public let maximumLabel: String?
    public let maximumValue: String?

    public var accessibilityValue: String {
        guard pointCount > 0 else {
            return aegisLocalized("chart.accessibility.nopoints")
        }

        let total = ChartDataPoint(label: "", value: totalValue).formattedValue
        let minimum = [minimumLabel, minimumValue].compactMap { $0 }.joined(separator: " ")
        let maximum = [maximumLabel, maximumValue].compactMap { $0 }.joined(separator: " ")
        return aegisLocalizedFormat("chart.accessibility.summary", "\(pointCount)", total, minimum, maximum)
    }

    public var pointCountLabel: String {
        aegisLocalizedFormat("chart.pointCount.plottable", "\(pointCount)")
    }

    public var visibleSummary: String {
        guard pointCount > 0 else {
            return aegisLocalized("chart.summary.novalues")
        }

        let total = ChartDataPoint(label: "", value: totalValue).formattedValue
        let minimum = [minimumLabel, minimumValue].compactMap { $0 }.joined(separator: " ")
        let maximum = [maximumLabel, maximumValue].compactMap { $0 }.joined(separator: " ")
        return aegisLocalizedFormat("chart.summary.visible", total, minimum, maximum)
    }

    public func accessibilitySummary(
        title: String,
        evidenceCaption: String,
        displayPlan: ChartDisplayPlan,
        presentationNotice: String?
    ) -> String {
        var parts = [
            title,
            pointCountLabel,
            visibleSummary,
        ]

        if !evidenceCaption.isEmpty {
            parts.append(evidenceCaption)
        }

        if !displayPlan.accessibilityNoticeMessage.isEmpty {
            parts.append(displayPlan.accessibilityNoticeMessage)
        }

        if let presentationNotice, !presentationNotice.isEmpty {
            parts.append(presentationNotice)
        }

        return parts.joined(separator: ". ")
    }

    public init(data: [ChartDataPoint]) {
        let plottableData = data.filter(\.isPlottable)
        self.pointCount = plottableData.count
        self.totalValue = plottableData.map(\.value).reduce(0, +)

        let minimumPoint = plottableData.min { lhs, rhs in
            lhs.value < rhs.value
        }
        let maximumPoint = plottableData.max { lhs, rhs in
            lhs.value < rhs.value
        }

        self.minimumLabel = minimumPoint?.label
        self.minimumValue = minimumPoint?.formattedValue
        self.maximumLabel = maximumPoint?.label
        self.maximumValue = maximumPoint?.formattedValue
    }
}

internal func aegisLocalized(_ key: String) -> String {
    String(localized: String.LocalizationValue(key), bundle: .module)
}

internal func aegisLocalizedFormat(_ key: String, _ arguments: CVarArg...) -> String {
    String(format: aegisLocalized(key), arguments: arguments)
}

// MARK: - Chart Color Palette

public struct ChartColorPalette {
    public static let blue = Color(red: 0.12, green: 0.32, blue: 0.68)
    public static let gold = Color(red: 0.76, green: 0.55, blue: 0.16)
    public static let orange = Color(red: 0.86, green: 0.42, blue: 0.16)
    public static let olive = Color(red: 0.38, green: 0.46, blue: 0.24)
    public static let pink = Color(red: 0.72, green: 0.22, blue: 0.46)

    public static let primary: [Color] = [blue, gold, orange, olive, pink]
    public static let warm: [Color] = [gold, orange, pink]
    public static let cool: [Color] = [blue, olive]
    public static let categorical: [Color] = [blue, gold, orange, olive, pink]

    public static func color(for index: Int, in palette: [Color] = primary) -> Color {
        let safePalette = palette.isEmpty ? primary : palette
        let safeIndex = ((index % safePalette.count) + safePalette.count) % safePalette.count
        return safePalette[safeIndex]
    }
}

// MARK: - Chart Color Scheme

public enum ChartColorScheme: String, CaseIterable, Codable, Identifiable {
    case system
    case warm
    case cool
    case categorical

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .system: aegisLocalized("chart.colorScheme.system")
        case .warm: aegisLocalized("chart.colorScheme.warm")
        case .cool: aegisLocalized("chart.colorScheme.cool")
        case .categorical: aegisLocalized("chart.colorScheme.categorical")
        }
    }

    public var colors: [Color] {
        switch self {
        case .system: ChartColorPalette.primary
        case .warm: ChartColorPalette.warm
        case .cool: ChartColorPalette.cool
        case .categorical: ChartColorPalette.categorical
        }
    }
}
