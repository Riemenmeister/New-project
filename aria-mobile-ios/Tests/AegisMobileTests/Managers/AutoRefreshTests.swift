import XCTest
@testable import AegisMobile

@MainActor
final class AutoRefreshTests: XCTestCase {

    // MARK: - AutoRefreshManager

    func testAutoRefreshManagerInitialization() {
        let manager = AutoRefreshManager()
        XCTAssertNotNil(manager.refreshInterval)
        XCTAssertFalse(manager.isRefreshing)
    }

    func testSetAutoRefreshEnabled() {
        let manager = AutoRefreshManager()
        manager.setAutoRefreshEnabled(true)
        XCTAssertTrue(manager.isAutoRefreshEnabled)
        manager.setAutoRefreshEnabled(false)
        XCTAssertFalse(manager.isAutoRefreshEnabled)
    }

    func testSetRefreshInterval() {
        let manager = AutoRefreshManager()
        manager.setRefreshInterval(.everyHour)
        XCTAssertEqual(manager.refreshInterval, .everyHour)
    }

    func testManualRefresh() {
        let manager = AutoRefreshManager()
        var refreshed = false
        manager.manualRefresh(
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            onRefresh: { refreshed = true }
        )
        XCTAssertTrue(refreshed)
        XCTAssertNotNil(manager.lastRefreshDate)
        XCTAssertGreaterThan(manager.refreshCount, 0)
    }

    func testClearHistory() {
        let manager = AutoRefreshManager()
        manager.clearHistory()
        XCTAssertTrue(manager.refreshHistory.isEmpty)
    }

    func testTimeSinceLastRefresh() {
        let manager = AutoRefreshManager()
        let time = manager.timeSinceLastRefresh
        XCTAssertFalse(time.isEmpty)
    }

    func testFormattedNextRefresh() {
        let manager = AutoRefreshManager()
        let formatted = manager.formattedNextRefresh
        XCTAssertFalse(formatted.isEmpty)
    }

    // MARK: - RefreshInterval

    func testRefreshIntervalLabels() {
        XCTAssertEqual(RefreshInterval.every5Minutes.label, String(localized: "refresh.interval.5min"))
        XCTAssertEqual(RefreshInterval.every15Minutes.label, String(localized: "refresh.interval.15min"))
        XCTAssertEqual(RefreshInterval.every30Minutes.label, String(localized: "refresh.interval.30min"))
        XCTAssertEqual(RefreshInterval.everyHour.label, String(localized: "refresh.interval.1hour"))
        XCTAssertEqual(RefreshInterval.every2Hours.label, String(localized: "refresh.interval.2hours"))
        XCTAssertEqual(RefreshInterval.every6Hours.label, String(localized: "refresh.interval.6hours"))
        XCTAssertEqual(RefreshInterval.every12Hours.label, String(localized: "refresh.interval.12hours"))
        XCTAssertEqual(RefreshInterval.everyDay.label, String(localized: "refresh.interval.1day"))
    }

    func testRefreshIntervalSeconds() {
        XCTAssertEqual(RefreshInterval.every5Minutes.seconds, 300)
        XCTAssertEqual(RefreshInterval.every15Minutes.seconds, 900)
        XCTAssertEqual(RefreshInterval.every30Minutes.seconds, 1800)
        XCTAssertEqual(RefreshInterval.everyHour.seconds, 3600)
        XCTAssertEqual(RefreshInterval.every2Hours.seconds, 7200)
        XCTAssertEqual(RefreshInterval.every6Hours.seconds, 21600)
        XCTAssertEqual(RefreshInterval.every12Hours.seconds, 43200)
        XCTAssertEqual(RefreshInterval.everyDay.seconds, 86400)
    }

    func testRefreshIntervalAllCases() {
        XCTAssertEqual(RefreshInterval.allCases.count, 8)
    }

    // MARK: - Models

    func testRefreshSettingsProperties() {
        let settings = RefreshSettings(isEnabled: true, interval: .everyHour)
        XCTAssertTrue(settings.isEnabled)
        XCTAssertEqual(settings.interval, .everyHour)
    }

    func testRefreshHistoryEntryProperties() {
        let entry = RefreshHistoryEntry(refreshedAt: Date(), type: .auto)
        XCTAssertEqual(entry.type, .auto)
        XCTAssertNotNil(entry.id)
    }

    func testRefreshTypeRawValues() {
        XCTAssertEqual(RefreshType.manual.rawValue, "manual")
        XCTAssertEqual(RefreshType.auto.rawValue, "auto")
    }
}
