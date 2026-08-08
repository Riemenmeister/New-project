import XCTest
@testable import AegisMobile

@MainActor
final class DataVisualizationTests: XCTestCase {

    // MARK: - ChartManager

    func testChartManagerInitialization() {
        let manager = ChartManager()
        XCTAssertFalse(manager.configs.isEmpty)
        XCTAssertEqual(manager.selectedChartType, .bar)
        XCTAssertEqual(manager.selectedAggregation, .none)
        XCTAssertTrue(manager.showGridLines)
        XCTAssertFalse(manager.showDataLabels)
        XCTAssertTrue(manager.animationEnabled)
        XCTAssertEqual(manager.colorScheme, .system)
    }

    func testChartManagerDefaultConfigs() {
        let defaults = ChartManager.defaultConfigs
        XCTAssertEqual(defaults.count, 6)
    }

    func testAddConfig() {
        let manager = ChartManager()
        let initialCount = manager.configs.count
        let config = ChartConfig(title: "Test", dataSource: .dailyActivity)
        manager.addConfig(config)
        XCTAssertEqual(manager.configs.count, initialCount + 1)
    }

    func testRemoveConfig() {
        let manager = ChartManager()
        let config = ChartConfig(title: "Test", dataSource: .dailyActivity)
        manager.addConfig(config)
        manager.removeConfig(id: config.id)
        XCTAssertFalse(manager.configs.contains(where: { $0.id == config.id }))
    }

    func testUpdateConfig() {
        let manager = ChartManager()
        var config = ChartConfig(title: "Original", dataSource: .dailyActivity)
        manager.addConfig(config)
        config = ChartConfig(id: config.id, title: "Updated", dataSource: .featureUsage)
        manager.updateConfig(config)
        let updated = manager.configs.first(where: { $0.id == config.id })
        XCTAssertEqual(updated?.title, "Updated")
    }

    func testToggleVisibility() {
        let manager = ChartManager()
        let config = ChartConfig(title: "Test", dataSource: .dailyActivity, isVisible: true)
        manager.addConfig(config)
        manager.toggleVisibility(id: config.id)
        let toggled = manager.configs.first(where: { $0.id == config.id })
        XCTAssertFalse(toggled?.isVisible ?? true)
    }

    func testResetToDefaults() {
        let manager = ChartManager()
        manager.addConfig(ChartConfig(title: "Extra", dataSource: .dailyActivity))
        manager.resetToDefaults()
        XCTAssertEqual(manager.configs.count, ChartManager.defaultConfigs.count)
    }

    func testPrepareDailyActivityData() {
        let manager = ChartManager()
        let analytics = AnalyticsManager()
        let storage = StorageAnalyzer()
        let data = manager.prepareData(for: .dailyActivity, analytics: analytics, storage: storage)
        XCTAssertNotNil(data)
    }

    func testPrepareFeatureUsageData() {
        let manager = ChartManager()
        let analytics = AnalyticsManager()
        let storage = StorageAnalyzer()
        let data = manager.prepareData(for: .featureUsage, analytics: analytics, storage: storage)
        XCTAssertNotNil(data)
    }

    func testPrepareStorageData() {
        let manager = ChartManager()
        let analytics = AnalyticsManager()
        let storage = StorageAnalyzer()
        let data = manager.prepareData(for: .storageDistribution, analytics: analytics, storage: storage)
        XCTAssertNotNil(data)
    }

    func testAggregateSum() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, category: "cat1"),
            ChartDataPoint(label: "B", value: 20, category: "cat1"),
            ChartDataPoint(label: "C", value: 5, category: "cat2"),
        ]
        let aggregated = manager.aggregate(data, using: .sum)
        XCTAssertEqual(aggregated.count, 2)
        let cat1 = aggregated.first(where: { $0.category == "cat1" })
        XCTAssertEqual(cat1?.value, 30)
    }

    func testAggregateAverage() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, category: "cat1"),
            ChartDataPoint(label: "B", value: 20, category: "cat1"),
        ]
        let aggregated = manager.aggregate(data, using: .average)
        XCTAssertEqual(aggregated.count, 1)
        XCTAssertEqual(aggregated.first?.value, 15)
    }

    func testAggregateMax() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, category: "cat1"),
            ChartDataPoint(label: "B", value: 30, category: "cat1"),
            ChartDataPoint(label: "C", value: 20, category: "cat1"),
        ]
        let aggregated = manager.aggregate(data, using: .max)
        XCTAssertEqual(aggregated.first?.value, 30)
    }

    func testAggregateMin() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, category: "cat1"),
            ChartDataPoint(label: "B", value: 30, category: "cat1"),
        ]
        let aggregated = manager.aggregate(data, using: .min)
        XCTAssertEqual(aggregated.first?.value, 10)
    }

    func testAggregateCount() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, category: "cat1"),
            ChartDataPoint(label: "B", value: 20, category: "cat1"),
        ]
        let aggregated = manager.aggregate(data, using: .count)
        XCTAssertEqual(aggregated.first?.value, 2)
    }

    func testAggregateIgnoresNonFiniteValues() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, category: "cat1"),
            ChartDataPoint(label: "B", value: .infinity, category: "cat1"),
            ChartDataPoint(label: "C", value: 5, category: "cat1"),
        ]

        let aggregated = manager.aggregate(data, using: .sum)

        XCTAssertEqual(aggregated.count, 1)
        XCTAssertEqual(aggregated.first?.value, 15)
    }

    func testAggregatePreservesDateAxis() {
        let manager = ChartManager()
        let dayOne = Date(timeIntervalSince1970: 100)
        let dayTwo = Date(timeIntervalSince1970: 200)
        let data = [
            ChartDataPoint(label: "Day 2", value: 20, category: "actions", date: dayTwo),
            ChartDataPoint(label: "Day 1", value: 10, category: "actions", date: dayOne),
        ]

        let aggregated = manager.aggregate(data, using: .sum)

        XCTAssertEqual(aggregated.compactMap(\.date), [dayOne, dayTwo])
        XCTAssertEqual(aggregated.map(\.value), [10, 20])
        XCTAssertEqual(manager.readiness(for: .line, data: aggregated), .sparseTrend(current: 2, recommended: 8))
    }

    func testAggregatePreservesNumericXAxis() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "B", value: 20, category: "score", xValue: 2),
            ChartDataPoint(label: "A", value: 10, category: "score", xValue: 1),
        ]

        let aggregated = manager.aggregate(data, using: .sum)

        XCTAssertEqual(aggregated.compactMap(\.xValue), [1, 2])
        XCTAssertEqual(aggregated.map(\.value), [10, 20])
    }

    func testAggregateDropsNonFiniteNumericXAxis() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, category: "score", xValue: .infinity),
            ChartDataPoint(label: "B", value: 20, category: "score", xValue: 1),
        ]

        let aggregated = manager.aggregate(data, using: .sum)

        XCTAssertFalse(aggregated.contains(where: { $0.xValue?.isFinite == false }))
        XCTAssertEqual(aggregated.compactMap(\.xValue), [1])
    }

    func testAggregateNone() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, category: "cat1"),
            ChartDataPoint(label: "B", value: 20, category: "cat2"),
        ]
        let aggregated = manager.aggregate(data, using: .none)
        XCTAssertEqual(aggregated.count, 2)
    }

    func testReadinessEmptyData() {
        let manager = ChartManager()
        XCTAssertEqual(manager.readiness(for: .bar, data: []), .empty)
    }

    func testReadinessTreatsOnlyNonFiniteValuesAsEmpty() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: .infinity),
            ChartDataPoint(label: "B", value: .nan),
        ]
        XCTAssertEqual(manager.readiness(for: .bar, data: data), .empty)
    }

    func testReadinessSparseTrend() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "Mon", value: 10),
            ChartDataPoint(label: "Tue", value: 14),
            ChartDataPoint(label: "Wed", value: 12),
        ]
        XCTAssertEqual(manager.readiness(for: .line, data: data), .sparseTrend(current: 3, recommended: 8))
    }

    func testReadinessReadyTrend() {
        let manager = ChartManager()
        let data = (1...8).map { day in
            ChartDataPoint(label: "Day \(day)", value: Double(day))
        }
        XCTAssertEqual(manager.readiness(for: .area, data: data), .ready)
    }

    func testReadinessMixedDateTrendUsesLabels() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "Day 1", value: 1, date: Date(timeIntervalSince1970: 100)),
            ChartDataPoint(label: "Day 2", value: 2),
            ChartDataPoint(label: "Day 3", value: 3),
        ]
        XCTAssertEqual(manager.readiness(for: .line, data: data), .sparseTrend(current: 3, recommended: 8))
    }

    func testReadinessSparseScatter() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, xValue: 1),
            ChartDataPoint(label: "B", value: 20, xValue: 2),
        ]
        XCTAssertEqual(manager.readiness(for: .scatter, data: data), .sparseScatter(current: 2, recommended: 12))
    }

    func testReadinessScatterIgnoresNonFiniteValues() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, xValue: 1),
            ChartDataPoint(label: "B", value: .infinity, xValue: 2),
            ChartDataPoint(label: "C", value: 30, xValue: 3),
        ]
        XCTAssertEqual(manager.readiness(for: .scatter, data: data), .sparseScatter(current: 2, recommended: 12))
    }

    func testReadinessMissingScatterXValues() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 20, xValue: 2),
        ]
        XCTAssertEqual(manager.readiness(for: .scatter, data: data), .missingScatterXValues)
    }

    func testReadinessPieRequiresTwoPositiveSlices() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 0),
            ChartDataPoint(label: "C", value: -3),
        ]
        XCTAssertEqual(manager.readiness(for: .pie, data: data), .sparseCategory(current: 1, recommended: 2))
    }

    func testReadinessPieReadyWithTwoPositiveSlices() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 5),
            ChartDataPoint(label: "C", value: 0),
        ]
        XCTAssertEqual(manager.readiness(for: .pie, data: data), .ready)
    }

    func testPreferredFallbackForSparseScatter() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, xValue: 1),
            ChartDataPoint(label: "B", value: 20, xValue: 2),
        ]
        XCTAssertEqual(manager.preferredFallback(for: .scatter, data: data), .bar)
    }

    func testPreferredFallbackForMissingScatterXValues() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 20, xValue: 2),
        ]
        XCTAssertEqual(manager.preferredFallback(for: .scatter, data: data), .bar)
    }

    func testPreferredFallbackForSparseThreePointTrend() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "Mon", value: 10),
            ChartDataPoint(label: "Tue", value: 12),
            ChartDataPoint(label: "Wed", value: 11),
        ]
        XCTAssertEqual(manager.preferredFallback(for: .line, data: data), .bar)
    }

    func testPreferredFallbackKeepsReadyTrend() {
        let manager = ChartManager()
        let data = (1...8).map { day in
            ChartDataPoint(label: "Day \(day)", value: Double(day))
        }
        XCTAssertEqual(manager.preferredFallback(for: .line, data: data), .line)
    }

    func testPreferredFallbackForSparsePieComposition() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 0),
        ]
        XCTAssertEqual(manager.preferredFallback(for: .pie, data: data), .bar)
    }

    func testPreferredFallbackKeepsReadyPieComposition() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 5),
        ]
        XCTAssertEqual(manager.preferredFallback(for: .pie, data: data), .pie)
    }

    func testDisplayPlanUsesFallbackForSparseScatter() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, xValue: 1),
            ChartDataPoint(label: "B", value: 20, xValue: 2),
        ]
        let plan = manager.displayPlan(for: .scatter, data: data)
        XCTAssertEqual(plan.requestedChartType, .scatter)
        XCTAssertEqual(plan.displayedChartType, .bar)
        XCTAssertEqual(plan.readiness, .sparseScatter(current: 2, recommended: 12))
        XCTAssertTrue(plan.usesFallback)
    }

    func testReadinessScatterRequiresTwelvePoints() {
        let manager = ChartManager()
        let data = (1...11).map { value in
            ChartDataPoint(label: "Point \(value)", value: Double(value), xValue: Double(value))
        }

        XCTAssertEqual(manager.readiness(for: .scatter, data: data), .sparseScatter(current: 11, recommended: 12))
    }

    func testReadinessScatterReadyWithTwelvePoints() {
        let manager = ChartManager()
        let data = (1...12).map { value in
            ChartDataPoint(label: "Point \(value)", value: Double(value), xValue: Double(value))
        }

        XCTAssertEqual(manager.readiness(for: .scatter, data: data), .ready)
    }

    func testEvidenceCaptionIncludesSourceBoundaryAndAggregation() {
        let manager = ChartManager()
        let caption = manager.evidenceCaption(
            for: .syncHistory,
            data: [
                ChartDataPoint(label: "A", value: 1),
                ChartDataPoint(label: "B", value: 2),
            ],
            aggregation: .sum
        )

        XCTAssertTrue(caption.contains(aegisLocalizedFormat("chart.pointCount.plottable", "2")))
        XCTAssertTrue(caption.contains(ChartDataSource.syncHistory.evidenceCaption))
        XCTAssertTrue(caption.contains(ChartAggregation.sum.label))
    }

    func testPresentationDataSortsCategoricalBarsByValueDescending() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "Beta", value: 4),
            ChartDataPoint(label: "Alpha", value: 4),
            ChartDataPoint(label: "Gamma", value: 9),
        ]

        let presented = manager.presentationData(for: .bar, data: data)

        XCTAssertEqual(presented.map(\.label), ["Gamma", "Alpha", "Beta"])
    }

    func testPresentationDataPreservesDateAxisForBarFallbacks() {
        let manager = ChartManager()
        let dayOne = Date(timeIntervalSince1970: 100)
        let dayTwo = Date(timeIntervalSince1970: 200)
        let data = [
            ChartDataPoint(label: "Day 2", value: 20, date: dayTwo),
            ChartDataPoint(label: "Day 1", value: 10, date: dayOne),
        ]

        let presented = manager.presentationData(for: .bar, data: data)

        XCTAssertEqual(presented.compactMap(\.date), [dayTwo, dayOne])
    }

    func testPresentationDataPreservesScatterOrder() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "B", value: 20, xValue: 2),
            ChartDataPoint(label: "A", value: 10, xValue: 1),
        ]

        let presented = manager.presentationData(for: .scatter, data: data)

        XCTAssertEqual(presented.map(\.label), ["B", "A"])
    }

    func testPresentationDataGroupsSmallPieSlicesIntoOther() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10, category: "usage"),
            ChartDataPoint(label: "B", value: 9, category: "usage"),
            ChartDataPoint(label: "C", value: 8, category: "usage"),
            ChartDataPoint(label: "D", value: 7, category: "usage"),
            ChartDataPoint(label: "E", value: 6, category: "usage"),
            ChartDataPoint(label: "F", value: 5, category: "usage"),
            ChartDataPoint(label: "G", value: 4, category: "usage"),
        ]

        let presented = manager.presentationData(for: .pie, data: data)

        XCTAssertEqual(presented.map(\.label), ["A", "B", "C", "D", "E", aegisLocalized("chart.other")])
        XCTAssertEqual(presented.last?.value, 9)
        XCTAssertEqual(presented.last?.category, "usage")
    }

    func testPresentationDataDropsNonPositivePieSlices() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 0),
            ChartDataPoint(label: "C", value: -2),
        ]

        let presented = manager.presentationData(for: .pie, data: data)

        XCTAssertEqual(presented.map(\.label), ["A"])
    }

    func testPresentationNoticeExplainsGroupedPieSlices() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 9),
            ChartDataPoint(label: "C", value: 8),
            ChartDataPoint(label: "D", value: 7),
            ChartDataPoint(label: "E", value: 6),
            ChartDataPoint(label: "F", value: 5),
            ChartDataPoint(label: "G", value: 4),
        ]
        let presented = manager.presentationData(for: .pie, data: data)

        let notice = manager.presentationNotice(for: .pie, originalData: data, presentedData: presented)

        let expected = aegisLocalizedFormat("chart.presentation.notice.grouped", "2", "9", "18.4%")
        XCTAssertEqual(notice, expected)
    }

    func testPresentationNoticeExplainsHiddenNonPositivePieSlices() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 0),
            ChartDataPoint(label: "C", value: -1),
        ]
        let presented = manager.presentationData(for: .pie, data: data)

        let notice = manager.presentationNotice(for: .pie, originalData: data, presentedData: presented)

        XCTAssertEqual(notice, aegisLocalizedFormat("chart.presentation.notice.omitted", "2"))
    }

    func testPresentationNoticeIsNilForUnchangedBarPresentation() {
        let manager = ChartManager()
        let data = [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 5),
        ]

        let notice = manager.presentationNotice(for: .bar, originalData: data, presentedData: data)

        XCTAssertNil(notice)
    }

    func testDisplayPlanKeepsReadyLineChart() {
        let manager = ChartManager()
        let data = (1...8).map { day in
            ChartDataPoint(label: "Day \(day)", value: Double(day))
        }
        let plan = manager.displayPlan(for: .line, data: data)
        XCTAssertEqual(plan.requestedChartType, .line)
        XCTAssertEqual(plan.displayedChartType, .line)
        XCTAssertEqual(plan.readiness, .ready)
        XCTAssertFalse(plan.usesFallback)
    }

    func testDisplayPlanNoticeMessagesIncludeFallback() {
        let plan = ChartDisplayPlan(
            requestedChartType: .scatter,
            displayedChartType: .bar,
            readiness: .missingScatterXValues
        )

        XCTAssertEqual(
            plan.noticeMessage,
            aegisLocalized("chart.readiness.missingScatterXValues")
        )
        XCTAssertTrue(plan.fallbackMessage?.contains(ChartType.bar.label) == true)
        XCTAssertTrue(plan.fallbackMessage?.contains(ChartType.scatter.label) == true)
        XCTAssertEqual(
            plan.accessibilityNoticeMessage,
            [plan.noticeMessage, plan.fallbackMessage].compactMap { $0 }.joined(separator: " ")
        )
    }

    func testDisplayPlanNoticeMessagesWithoutFallback() {
        let plan = ChartDisplayPlan(
            requestedChartType: .line,
            displayedChartType: .line,
            readiness: .ready
        )

        XCTAssertNil(plan.noticeMessage)
        XCTAssertNil(plan.fallbackMessage)
        XCTAssertEqual(plan.accessibilityNoticeMessage, "")
    }

    // MARK: - ChartType

    func testChartTypeLabels() {
        XCTAssertFalse(ChartType.bar.label.isEmpty)
        XCTAssertFalse(ChartType.line.label.isEmpty)
        XCTAssertFalse(ChartType.pie.label.isEmpty)
        XCTAssertFalse(ChartType.area.label.isEmpty)
        XCTAssertFalse(ChartType.scatter.label.isEmpty)
    }

    func testChartTypeIcons() {
        XCTAssertFalse(ChartType.bar.icon.isEmpty)
        XCTAssertFalse(ChartType.line.icon.isEmpty)
        XCTAssertFalse(ChartType.pie.icon.isEmpty)
        XCTAssertFalse(ChartType.area.icon.isEmpty)
        XCTAssertFalse(ChartType.scatter.icon.isEmpty)
    }

    func testChartTypeAllCases() {
        XCTAssertEqual(ChartType.allCases.count, 5)
    }

    // MARK: - ChartDataSource

    func testChartDataSourceLabels() {
        for source in ChartDataSource.allCases {
            XCTAssertFalse(source.label.isEmpty)
        }
    }

    func testChartDataSourceIcons() {
        for source in ChartDataSource.allCases {
            XCTAssertFalse(source.icon.isEmpty)
        }
    }

    func testChartDataSourceEvidenceCaptionsKeepPassiveBoundary() {
        for source in ChartDataSource.allCases {
            XCTAssertFalse(source.evidenceCaption.isEmpty)
            XCTAssertFalse(source.evidenceCaption.localizedCaseInsensitiveContains("live"))
        }
    }

    func testChartDataSourceAllCases() {
        XCTAssertEqual(ChartDataSource.allCases.count, 6)
    }

    // MARK: - ChartAggregation

    func testChartAggregationLabels() {
        for agg in ChartAggregation.allCases {
            XCTAssertFalse(agg.label.isEmpty)
        }
    }

    func testChartAggregationAllCases() {
        XCTAssertEqual(ChartAggregation.allCases.count, 6)
    }

    // MARK: - ChartConfig

    func testChartConfigCodable() throws {
        let config = ChartConfig(title: "Test", dataSource: .dailyActivity, chartType: .line, aggregation: .sum, isVisible: false, maxHeight: 300)
        let data = try JSONEncoder().encode(config)
        let decoded = try JSONDecoder().decode(ChartConfig.self, from: data)
        XCTAssertEqual(decoded.title, "Test")
        XCTAssertEqual(decoded.chartType, .line)
        XCTAssertEqual(decoded.aggregation, .sum)
        XCTAssertFalse(decoded.isVisible)
        XCTAssertEqual(decoded.maxHeight, 300)
    }

    func testChartConfigDefaults() {
        let config = ChartConfig(title: "Test", dataSource: .dailyActivity)
        XCTAssertEqual(config.chartType, .bar)
        XCTAssertEqual(config.aggregation, .none)
        XCTAssertTrue(config.isVisible)
        XCTAssertEqual(config.maxHeight, 200)
    }

    // MARK: - ChartDataPoint

    func testChartDataPointProperties() {
        let point = ChartDataPoint(label: "Test", value: 42.0, category: "cat", date: Date(), xValue: 7)
        XCTAssertEqual(point.label, "Test")
        XCTAssertEqual(point.value, 42.0)
        XCTAssertEqual(point.category, "cat")
        XCTAssertNotNil(point.date)
        XCTAssertEqual(point.xValue, 7)
    }

    func testChartDataPointDefaults() {
        let point = ChartDataPoint(label: "A", value: 10)
        XCTAssertEqual(point.category, "")
        XCTAssertNil(point.date)
        XCTAssertNil(point.xValue)
        XCTAssertNil(point.plottedXValue)
    }

    func testChartDataPointPlottedXValuePrefersExplicitXValue() {
        let date = Date(timeIntervalSince1970: 100)
        let point = ChartDataPoint(label: "A", value: 10, date: date, xValue: 7)
        XCTAssertEqual(point.plottedXValue, 7)
    }

    func testChartDataPointPlottedXValueUsesDateWhenNoExplicitXValue() {
        let date = Date(timeIntervalSince1970: 100)
        let point = ChartDataPoint(label: "A", value: 10, date: date)
        XCTAssertEqual(point.plottedXValue, 100)
    }

    func testChartDataPointPlottedXValueDropsNonFiniteExplicitXValue() {
        let point = ChartDataPoint(label: "A", value: 10, xValue: .infinity)
        XCTAssertNil(point.plottedXValue)
    }

    func testChartDataPointPlottableFlags() {
        XCTAssertTrue(ChartDataPoint(label: "A", value: 10).isPlottable)
        XCTAssertTrue(ChartDataPoint(label: "A", value: 10).isPositivePlottable)
        XCTAssertFalse(ChartDataPoint(label: "B", value: 0).isPositivePlottable)
        XCTAssertFalse(ChartDataPoint(label: "C", value: .nan).isPlottable)
    }

    func testChartDataPointFormattedValueKeepsIntegerClean() {
        let point = ChartDataPoint(label: "A", value: 10)
        XCTAssertEqual(point.formattedValue, "10")
    }

    func testChartDataPointFormattedValueKeepsDecimalPrecision() {
        let point = ChartDataPoint(label: "A", value: 10.25)
        XCTAssertEqual(point.formattedValue, "10.2")
    }

    func testChartDataPointFormattedValueHandlesNonFiniteValues() {
        let point = ChartDataPoint(label: "A", value: .infinity)
        XCTAssertEqual(point.formattedValue, "n/a")
    }

    // MARK: - ChartDatasetSummary

    func testChartDatasetSummaryIgnoresNonFiniteValues() {
        let summary = ChartDatasetSummary(data: [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: .infinity),
            ChartDataPoint(label: "C", value: 25.2),
        ])

        XCTAssertEqual(summary.pointCount, 2)
        XCTAssertEqual(summary.totalValue, 35.2, accuracy: 0.0001)
        XCTAssertEqual(summary.minimumLabel, "A")
        XCTAssertEqual(summary.minimumValue, "10")
        XCTAssertEqual(summary.maximumLabel, "C")
        XCTAssertEqual(summary.maximumValue, "25.2")
    }

    func testChartDatasetSummaryAccessibilityValue() {
        let summary = ChartDatasetSummary(data: [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 20),
        ])

        XCTAssertEqual(
            summary.accessibilityValue,
            aegisLocalizedFormat("chart.accessibility.summary", "2", "30", "A 10", "B 20")
        )
    }

    func testChartDatasetSummaryVisibleSummary() {
        let summary = ChartDatasetSummary(data: [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 20),
        ])

        XCTAssertEqual(
            summary.visibleSummary,
            aegisLocalizedFormat("chart.summary.visible", "30", "A 10", "B 20")
        )
    }

    func testChartDatasetSummaryPointCountLabelUsesPlottableData() {
        let summary = ChartDatasetSummary(data: [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: .nan),
            ChartDataPoint(label: "C", value: 20),
        ])

        XCTAssertEqual(summary.pointCountLabel, aegisLocalizedFormat("chart.pointCount.plottable", "2"))
    }

    func testChartDatasetSummaryVisibleSummaryForEmptyData() {
        let summary = ChartDatasetSummary(data: [
            ChartDataPoint(label: "A", value: .nan),
        ])

        XCTAssertEqual(summary.visibleSummary, aegisLocalized("chart.summary.novalues"))
    }

    func testChartLegendMoreFormatKey() {
        XCTAssertEqual(aegisLocalizedFormat("chart.legend.more", "3"), "3 weitere")
    }

    func testChartDatasetSummaryAccessibilitySummaryIncludesVisualCaveats() {
        let summary = ChartDatasetSummary(data: [
            ChartDataPoint(label: "A", value: 10),
            ChartDataPoint(label: "B", value: 20),
        ])
        let plan = ChartDisplayPlan(
            requestedChartType: .scatter,
            displayedChartType: .bar,
            readiness: .missingScatterXValues
        )

        let accessibilitySummary = summary.accessibilitySummary(
            title: "Test Chart",
            evidenceCaption: "Lokale Quelle.",
            displayPlan: plan,
            presentationNotice: "Praesentation wurde angepasst."
        )

        XCTAssertTrue(accessibilitySummary.contains("Test Chart"))
        XCTAssertTrue(accessibilitySummary.contains(aegisLocalizedFormat("chart.pointCount.plottable", "2")))
        XCTAssertTrue(accessibilitySummary.contains(aegisLocalizedFormat("chart.summary.visible", "30", "A 10", "B 20")))
        XCTAssertTrue(accessibilitySummary.contains("Lokale Quelle."))
        XCTAssertTrue(accessibilitySummary.contains(aegisLocalized("chart.readiness.missingScatterXValues")))
        XCTAssertTrue(accessibilitySummary.contains(plan.fallbackMessage ?? ""))
        XCTAssertTrue(accessibilitySummary.contains("Praesentation wurde angepasst."))
    }

    func testChartDatasetSummaryAccessibilityValueForEmptyData() {
        let summary = ChartDatasetSummary(data: [
            ChartDataPoint(label: "A", value: .nan),
        ])

        XCTAssertEqual(summary.accessibilityValue, aegisLocalized("chart.accessibility.nopoints"))
    }

    // MARK: - ChartColorPalette

    func testChartColorPalettePrimary() {
        XCTAssertFalse(ChartColorPalette.primary.isEmpty)
        XCTAssertEqual(ChartColorPalette.primary.count, 5)
    }

    func testChartColorPaletteWarm() {
        XCTAssertFalse(ChartColorPalette.warm.isEmpty)
        XCTAssertEqual(ChartColorPalette.warm.count, 3)
    }

    func testChartColorPaletteCool() {
        XCTAssertFalse(ChartColorPalette.cool.isEmpty)
        XCTAssertEqual(ChartColorPalette.cool.count, 2)
    }

    func testChartColorPaletteCategorical() {
        XCTAssertFalse(ChartColorPalette.categorical.isEmpty)
        XCTAssertEqual(ChartColorPalette.categorical.count, 5)
    }

    func testChartColorPaletteColorForIndex() {
        let color = ChartColorPalette.color(for: 0)
        XCTAssertNotNil(color)
    }

    func testChartColorPaletteColorForIndexWrap() {
        let color1 = ChartColorPalette.color(for: 0)
        let color2 = ChartColorPalette.color(for: ChartColorPalette.primary.count)
        // Should wrap around
        XCTAssertNotNil(color1)
        XCTAssertNotNil(color2)
    }

    func testChartColorPaletteFallsBackWhenPaletteIsEmpty() {
        let color = ChartColorPalette.color(for: 0, in: [])
        XCTAssertNotNil(color)
    }

    func testChartColorPaletteHandlesNegativeIndex() {
        let color = ChartColorPalette.color(for: -1)
        XCTAssertNotNil(color)
    }

    // MARK: - ChartColorScheme

    func testChartColorSchemeLabels() {
        for scheme in ChartColorScheme.allCases {
            XCTAssertFalse(scheme.label.isEmpty)
        }
    }

    func testChartColorSchemeColors() {
        for scheme in ChartColorScheme.allCases {
            XCTAssertFalse(scheme.colors.isEmpty)
        }
    }

    func testChartColorSchemeAllCases() {
        XCTAssertEqual(ChartColorScheme.allCases.count, 4)
    }

    // MARK: - StorageAnalyzer

    func testStorageAnalyzerInitialization() {
        let analyzer = StorageAnalyzer()
        XCTAssertTrue(analyzer.moduleStorage.isEmpty)
        XCTAssertEqual(analyzer.totalStorageBytes, 0)
    }

    func testFormattedSize() {
        let analyzer = StorageAnalyzer()
        let formatted = analyzer.formattedSize(1024)
        XCTAssertFalse(formatted.isEmpty)
    }

    func testPercentage() {
        let analyzer = StorageAnalyzer()
        let entry = ModuleStorageEntry(module: .chat, byteSize: 500, itemCount: 10, itemLabel: "Messages")
        let percentage = analyzer.percentage(of: entry)
        XCTAssertEqual(percentage, 0)
    }
}
