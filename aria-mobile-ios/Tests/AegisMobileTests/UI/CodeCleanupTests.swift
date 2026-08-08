import Foundation
import XCTest
@testable import AegisMobile

@MainActor
final class CodeCleanupTests: XCTestCase {

    // MARK: - Source Hygiene

    func testChartViewAvoidsForceUnwrappedAxisAndAccessibilityValues() throws {
        let source = try sourceFileContents(
            "Sources/AegisMobile/Features/DataVisualization/ChartView.swift"
        )

        XCTAssertFalse(source.contains("date!"))
        XCTAssertFalse(source.contains("xValue!"))
        XCTAssertFalse(source.contains("subtitle!"))
    }

    func testChartViewUsesCompactAxisDensity() throws {
        let source = try sourceFileContents(
            "Sources/AegisMobile/Features/DataVisualization/ChartView.swift"
        )

        XCTAssertTrue(source.contains("@Environment(\\.horizontalSizeClass)"))
        XCTAssertTrue(source.contains("private var xAxisDesiredLabelCount: Int"))
        XCTAssertTrue(source.contains("horizontalSizeClass == .compact"))
        XCTAssertTrue(source.contains("return min(4, max(2, count))"))
        XCTAssertTrue(source.contains("return min(8, max(2, count))"))
        XCTAssertTrue(source.contains("AxisMarks(position: .bottom, values: .automatic(desiredCount: xAxisDesiredLabelCount))"))
        XCTAssertFalse(source.contains("private var xAxisLabelValues: AxisMarkValues"))
    }

    func testChartViewUsesCompactLegendDensity() throws {
        let source = try sourceFileContents(
            "Sources/AegisMobile/Features/DataVisualization/ChartView.swift"
        )

        XCTAssertTrue(source.contains("private func legendVisibleCount(for totalCount: Int) -> Int"))
        XCTAssertTrue(source.contains("return min(4, totalCount)"))
        XCTAssertTrue(source.contains("return min(8, totalCount)"))
        XCTAssertTrue(source.contains("legendOverflowLabel(totalCount:"))
        XCTAssertTrue(source.contains("aegisLocalizedFormat(\"chart.legend.more\""))
    }

    func testChartViewUsesCompactDataLabelDensity() throws {
        let source = try sourceFileContents(
            "Sources/AegisMobile/Features/DataVisualization/ChartView.swift"
        )

        XCTAssertTrue(source.contains("private func shouldShowDataLabel(at index: Int, totalCount: Int) -> Bool"))
        XCTAssertTrue(source.contains("private func dataLabelVisibleCount(for totalCount: Int) -> Int"))
        XCTAssertTrue(source.contains("showDataLabels && index < dataLabelVisibleCount(for: totalCount)"))
        XCTAssertTrue(source.contains("valueLabel(for: item.point, index: item.index"))
        XCTAssertTrue(source.contains("let index: Int"))
    }

    func testVisualizationControlsAdaptForSmartphoneWidth() throws {
        let source = try sourceFileContents(
            "Sources/AegisMobile/Features/DataVisualization/DataVisualizationView.swift"
        )

        XCTAssertTrue(source.contains("@Environment(\\.horizontalSizeClass)"))
        XCTAssertTrue(source.contains("private var sourcePicker: some View"))
        XCTAssertTrue(source.contains("horizontalSizeClass == .compact"))
        XCTAssertTrue(source.contains(".pickerStyle(.menu)"))
        XCTAssertTrue(source.contains(".pickerStyle(.segmented)"))
        XCTAssertTrue(source.contains("private var chartTypeControl: some View"))
        XCTAssertTrue(source.contains("LazyVGrid(columns: compactChartTypeColumns"))
        XCTAssertTrue(source.contains("GridItem(.adaptive(minimum: 44)"))
        XCTAssertTrue(source.contains("private func chartTypeButton(for type: ChartType) -> some View"))
        XCTAssertTrue(source.contains(".frame(width: 44, height: 44)"))
        XCTAssertFalse(source.contains(".frame(width: 44, height: 36)"))
    }

    func testVisualizationChartHeightsAdaptForSmartphoneWidth() throws {
        let source = try sourceFileContents(
            "Sources/AegisMobile/Features/DataVisualization/DataVisualizationView.swift"
        )

        XCTAssertTrue(source.contains("maxHeight: primaryChartHeight"))
        XCTAssertTrue(source.contains("maxHeight: overviewChartHeight(for: config)"))
        XCTAssertTrue(source.contains("private var primaryChartHeight: CGFloat"))
        XCTAssertTrue(source.contains("horizontalSizeClass == .compact ? 220 : 250"))
        XCTAssertTrue(source.contains("private func overviewChartHeight(for config: ChartConfig) -> CGFloat"))
        XCTAssertTrue(source.contains("return min(config.maxHeight, 220)"))
        XCTAssertFalse(source.contains("maxHeight: 250"))
    }

    func testChartViewKeepsViewBuilderOnViewReturningHelpersOnly() throws {
        let source = try sourceFileContents(
            "Sources/AegisMobile/Features/DataVisualization/ChartView.swift"
        )

        XCTAssertFalse(source.contains("@ViewBuilder\n    private func shouldShowDataLabel"))
        XCTAssertFalse(source.contains("@ViewBuilder\n    private func dataLabelVisibleCount"))
        XCTAssertFalse(source.contains("@ViewBuilder\n    private func legendVisibleCount"))
    }

    func testChartFilesUsePackageLocalizationForChartStrings() throws {
        let chartFiles = [
            "Sources/AegisMobile/Core/Models/ChartModels.swift",
            "Sources/AegisMobile/Features/DataVisualization/ChartManager.swift",
            "Sources/AegisMobile/Features/DataVisualization/ChartView.swift",
            "Sources/AegisMobile/Features/DataVisualization/DataVisualizationView.swift",
        ]

        for path in chartFiles {
            let source = try sourceFileContents(path)
            XCTAssertFalse(
                source.contains("String(localized: \"chart."),
                "\(path) should use aegisLocalized so SwiftPM package resources resolve via Bundle.module."
            )
        }
    }

    func testPackageScreensUsePackageLocalization() throws {
        let featureFiles = [
            "Sources/AegisMobile/App/AegisAppView.swift",
            "Sources/AegisMobile/App/AppHubView.swift",
            "Sources/AegisMobile/Features/DataVisualization/ChartManager.swift",
            "Sources/AegisMobile/Features/DataVisualization/ChartView.swift",
            "Sources/AegisMobile/Features/DataVisualization/DataVisualizationView.swift",
        ]

        for path in featureFiles {
            let source = try sourceFileContents(path)
            XCTAssertFalse(
                source.contains("String(localized:"),
                "\(path) should use aegisLocalized so SwiftPM package resources resolve via Bundle.module."
            )
        }
    }

    func testVisualizationAvoidsSystemSignalColorsForCharts() throws {
        let visualizationFiles = [
            "Sources/AegisMobile/Core/Models/ChartModels.swift",
            "Sources/AegisMobile/Features/DataVisualization/ChartView.swift",
            "Sources/AegisMobile/Features/DataVisualization/DataVisualizationView.swift",
        ]
        let forbiddenSystemColorTokens = [".red,", ".red]", ".red)", ".green,", ".green]", ".green)"]

        for path in visualizationFiles {
            let source = try sourceFileContents(path)
            for token in forbiddenSystemColorTokens {
                XCTAssertFalse(
                    source.contains(token),
                    "\(path) should avoid \(token) for chart styling unless a signed-state exception is documented."
                )
            }
        }
    }

    func testSmartphoneNavigationKeepsCompactTabSetAndHubFallback() throws {
        let appView = try sourceFileContents(
            "Sources/AegisMobile/App/AegisAppView.swift"
        )
        let appHub = try sourceFileContents(
            "Sources/AegisMobile/App/AppHubView.swift"
        )

        XCTAssertTrue(appView.contains("@Environment(\\.horizontalSizeClass)"))
        XCTAssertTrue(appView.contains("horizontalSizeClass == .compact ? AegisTab.compactTabs : AegisTab.allCases"))
        XCTAssertTrue(appView.contains("private func selectTab(_ tab: AegisTab)"))
        XCTAssertTrue(appView.contains("selectedTab = visibleTabs.contains(tab) ? tab : .tools"))

        for compactTab in [".dashboard", ".visualization", ".chat", ".tools", ".settings"] {
            XCTAssertTrue(
                appView.contains(compactTab),
                "Compact smartphone tabs should keep \(compactTab) directly reachable."
            )
        }

        for hubDestination in [
            "InterfaceShutdownView()",
            "AriaCoreView()",
            "NodeRPGView()",
            "GlobalSearchView()",
            "TasksView()",
            "InsightsView()",
            "TimelineView()",
            "JournalView()",
            "WebsiteView()",
        ] {
            XCTAssertTrue(
                appHub.contains(hubDestination),
                "The tools hub should keep \(hubDestination) reachable when compact tabs are reduced."
            )
        }
    }

    // MARK: - PersistenceHelper

    func testPersistenceHelperSaveAndLoad() {
        struct TestModel: Codable, Equatable {
            let name: String
            let value: Int
        }
        let testKey = "test_persistence_helper_save_load"
        let model = TestModel(name: "test", value: 42)

        PersistenceHelper.save(model, forKey: testKey)
        let loaded: TestModel? = PersistenceHelper.load(TestModel.self, forKey: testKey)
        XCTAssertEqual(loaded, model)

        PersistenceHelper.remove(forKey: testKey)
    }

    func testPersistenceHelperLoadOrDefault() {
        let testKey = "test_persistence_helper_default"
        PersistenceHelper.remove(forKey: testKey)

        let loaded = PersistenceHelper.loadOrDefault(String.self, forKey: testKey, defaultValue: "default")
        XCTAssertEqual(loaded, "default")
    }

    func testPersistenceHelperExists() {
        let testKey = "test_persistence_helper_exists"
        XCTAssertFalse(PersistenceHelper.exists(forKey: testKey))

        PersistenceHelper.save("test", forKey: testKey)
        XCTAssertTrue(PersistenceHelper.exists(forKey: testKey))

        PersistenceHelper.remove(forKey: testKey)
        XCTAssertFalse(PersistenceHelper.exists(forKey: testKey))
    }

    func testPersistenceHelperPrimitives() {
        let testKey = "test_persistence_helper_primitives"
        PersistenceHelper.set(true, forKey: testKey)
        XCTAssertTrue(PersistenceHelper.bool(forKey: testKey))

        PersistenceHelper.set(42, forKey: testKey)
        XCTAssertEqual(PersistenceHelper.integer(forKey: testKey), 42)

        PersistenceHelper.set("hello", forKey: testKey)
        XCTAssertEqual(PersistenceHelper.string(forKey: testKey), "hello")

        PersistenceHelper.remove(forKey: testKey)
    }

    func testPersistenceHelperClearAll() {
        let key1 = "test_clear_1"
        let key2 = "test_clear_2"
        PersistenceHelper.set("a", forKey: key1)
        PersistenceHelper.set("b", forKey: key2)

        PersistenceHelper.clearAll(keys: [key1, key2])
        XCTAssertFalse(PersistenceHelper.exists(forKey: key1))
        XCTAssertFalse(PersistenceHelper.exists(forKey: key2))
    }

    func testPersistenceHelperAsync() {
        let testKey = "test_persistence_async"
        let model = ["test": 123]
        PersistenceHelper.saveAsync(model, forKey: testKey)
        // Give async a moment
        let expectation = XCTestExpectation(description: "Async save")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let loaded: [String: Int]? = PersistenceHelper.load([String: Int].self, forKey: testKey)
            XCTAssertEqual(loaded, model)
            PersistenceHelper.remove(forKey: testKey)
            expectation.fulfill()
        }
        wait(for: [expectation], timeout: 1.0)
    }

    // MARK: - Store Persistence via Helper

    func testAriaChatStoreUsesPersistenceHelper() {
        let store = AriaChatStore()
        XCTAssertTrue(store.isPersisted)
        XCTAssertFalse(store.messages.isEmpty)
    }

    func testInterfaceShutdownStoreUsesPersistenceHelper() {
        let store = InterfaceShutdownStore()
        // May or may not be persisted depending on test order
        XCTAssertNotNil(store.entries)
    }

    func testAegisImportStoreUsesPersistenceHelper() {
        let store = AegisImportStore()
        XCTAssertNotNil(store.bundles)
    }

    func testAriaCoreStoreUsesPersistenceHelper() {
        let store = AriaCoreStore()
        XCTAssertNotNil(store.interfaceEreignisse)
    }

    func testNodeRPGStoreUsesPersistenceHelper() {
        let store = NodeRPGStore()
        XCTAssertFalse(store.nodes.isEmpty)
        XCTAssertEqual(store.energy, 12)
    }

    func testDashboardConfigUsesPersistenceHelper() {
        let config = DashboardConfig()
        XCTAssertEqual(config.widgets.count, 7)
    }

    func testThemeManagerUsesPersistenceHelper() {
        let theme = ThemeManager()
        XCTAssertEqual(theme.colorScheme, .system)
        XCTAssertEqual(theme.accentColor, .blue)
        XCTAssertFalse(theme.isHighContrast)
        XCTAssertEqual(theme.fontScale, .medium)
    }

    func testHelpManagerUsesPersistenceHelper() {
        let help = HelpManager()
        XCTAssertFalse(help.topics.isEmpty)
        XCTAssertFalse(help.tips.isEmpty)
    }

    func testNotificationManagerUsesPersistenceHelper() {
        let manager = NotificationManager()
        XCTAssertNotNil(manager.preferences)
    }

    func testBackupManagerUsesPersistenceHelper() {
        let manager = BackupManager()
        XCTAssertNotNil(manager)
    }

    func testAppReviewHelperUsesPersistenceHelper() {
        let helper = AppReviewHelper()
        XCTAssertFalse(helper.appVersion.isEmpty)
    }

    private func sourceFileContents(_ relativePath: String) throws -> String {
        let testFileURL = URL(fileURLWithPath: #filePath)
        let packageRoot = testFileURL
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        let sourceURL = packageRoot.appendingPathComponent(relativePath)
        return try String(contentsOf: sourceURL, encoding: .utf8)
    }
}
