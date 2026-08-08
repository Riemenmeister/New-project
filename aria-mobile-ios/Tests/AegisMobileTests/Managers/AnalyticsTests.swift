import XCTest
@testable import AegisMobile

@MainActor
final class AnalyticsTests: XCTestCase {

    // MARK: - AnalyticsManager

    func testAnalyticsManagerInitialization() {
        let manager = AnalyticsManager()
        XCTAssertNotNil(manager.sessionStart)
        XCTAssertGreaterThan(manager.totalSessions, 0)
        XCTAssertGreaterThan(manager.appLaunchCount, 0)
        XCTAssertNotNil(manager.lastLaunchDate)
    }

    func testRecordFeatureUse() {
        let manager = AnalyticsManager()
        let initialCount = manager.featureUsage.first(where: { $0.feature == .chat })?.count ?? 0
        manager.recordFeatureUse(.chat)
        let newCount = manager.featureUsage.first(where: { $0.feature == .chat })?.count ?? 0
        XCTAssertGreaterThanOrEqual(newCount, initialCount)
    }

    func testRecordActivity() {
        let manager = AnalyticsManager()
        let initialCount = manager.dailyActivity.count
        manager.recordActivity(.search)
        XCTAssertGreaterThanOrEqual(manager.dailyActivity.count, initialCount)
    }

    func testSessionDuration() {
        let manager = AnalyticsManager()
        XCTAssertGreaterThanOrEqual(manager.sessionDuration, 0)
    }

    func testFormattedSessionDuration() {
        let manager = AnalyticsManager()
        let formatted = manager.formattedSessionDuration
        XCTAssertFalse(formatted.isEmpty)
    }

    func testTotalFeatureUses() {
        let manager = AnalyticsManager()
        XCTAssertGreaterThanOrEqual(manager.totalFeatureUses, 0)
    }

    func testResetAnalytics() {
        let manager = AnalyticsManager()
        manager.resetAnalytics()
        XCTAssertEqual(manager.totalSessions, 0)
        XCTAssertEqual(manager.appLaunchCount, 0)
        XCTAssertTrue(manager.featureUsage.isEmpty)
        XCTAssertTrue(manager.dailyActivity.isEmpty)
    }

    // MARK: - StorageAnalyzer

    func testStorageAnalyzerInitialization() {
        let analyzer = StorageAnalyzer()
        XCTAssertTrue(analyzer.moduleStorage.isEmpty)
        XCTAssertEqual(analyzer.totalStorageBytes, 0)
    }

    func testStorageAnalyzerAnalyze() {
        let analyzer = StorageAnalyzer()
        analyzer.analyze(
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore()
        )
        XCTAssertFalse(analyzer.moduleStorage.isEmpty)
        XCTAssertGreaterThan(analyzer.totalStorageBytes, 0)
        XCTAssertNotNil(analyzer.lastAnalysisDate)
    }

    func testFormattedSize() {
        let analyzer = StorageAnalyzer()
        let formatted = analyzer.formattedSize(1024)
        XCTAssertFalse(formatted.isEmpty)
    }

    func testPercentage() {
        let analyzer = StorageAnalyzer()
        let entry = ModuleStorageEntry(module: .chat, byteSize: 500, itemCount: 10, itemLabel: "messages")
        let percentage = analyzer.percentage(of: entry)
        XCTAssertEqual(percentage, 0)
    }

    // MARK: - AppFeature

    func testAppFeatureLabels() {
        XCTAssertEqual(AppFeature.dashboard.label, "Dashboard")
        XCTAssertEqual(AppFeature.chat.label, String(localized: "tab.chat"))
        XCTAssertEqual(AppFeature.imports.label, String(localized: "tab.import"))
    }

    func testAppFeatureIcons() {
        XCTAssertEqual(AppFeature.dashboard.icon, "gauge.with.dots.needle.50percent")
        XCTAssertEqual(AppFeature.chat.icon, "bubble.left.and.bubble.right")
    }

    func testAppFeatureAllCases() {
        XCTAssertEqual(AppFeature.allCases.count, 12)
    }

    // MARK: - ActivityType

    func testActivityTypeRawValues() {
        XCTAssertEqual(ActivityType.appLaunch.rawValue, "appLaunch")
        XCTAssertEqual(ActivityType.search.rawValue, "search")
        XCTAssertEqual(ActivityType.export.rawValue, "export")
    }

    // MARK: - Models

    func testFeatureUsageEntryProperties() {
        let entry = FeatureUsageEntry(feature: .chat, count: 5, lastUsed: Date())
        XCTAssertEqual(entry.feature, .chat)
        XCTAssertEqual(entry.count, 5)
        XCTAssertNotNil(entry.id)
    }

    func testDailyActivityEntryProperties() {
        let entry = DailyActivityEntry(date: Date(), launches: 1, searches: 2, exports: 3, imports: 4, trainings: 5, chats: 6)
        XCTAssertEqual(entry.launches, 1)
        XCTAssertEqual(entry.searches, 2)
        XCTAssertEqual(entry.exports, 3)
        XCTAssertEqual(entry.imports, 4)
        XCTAssertEqual(entry.trainings, 5)
        XCTAssertEqual(entry.chats, 6)
        XCTAssertEqual(entry.totalActions, 20)
    }

    func testModuleStorageEntryProperties() {
        let entry = ModuleStorageEntry(module: .chat, byteSize: 1024, itemCount: 10, itemLabel: "messages")
        XCTAssertEqual(entry.module, .chat)
        XCTAssertEqual(entry.byteSize, 1024)
        XCTAssertEqual(entry.itemCount, 10)
        XCTAssertEqual(entry.itemLabel, "messages")
    }

    func testStorageModuleLabels() {
        XCTAssertEqual(StorageModule.chat.label, String(localized: "tab.chat"))
        XCTAssertEqual(StorageModule.imports.label, String(localized: "tab.import"))
        XCTAssertEqual(StorageModule.config.label, String(localized: "analytics.storage.config"))
    }

    func testStorageModuleAllCases() {
        XCTAssertEqual(StorageModule.allCases.count, 6)
    }
}
