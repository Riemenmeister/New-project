import XCTest
@testable import AegisMobile

final class WidgetDataStoreTests: XCTestCase {

    // MARK: - WidgetSystemStatus

    func testSystemStatusDefaultValues() {
        let status = WidgetSystemStatus()
        XCTAssertEqual(status.importCount, 0)
        XCTAssertEqual(status.messageCount, 0)
        XCTAssertEqual(status.eventCount, 0)
        XCTAssertNil(status.lastImportDate)
        XCTAssertFalse(status.hasActiveSafety)
    }

    func testSystemStatusEncodeDecode() throws {
        let status = WidgetSystemStatus(
            importCount: 5,
            messageCount: 12,
            eventCount: 3,
            lastImportDate: Date(timeIntervalSince1970: 1_000_000),
            hasActiveSafety: true
        )

        let data = try JSONEncoder().encode(status)
        let decoded = try JSONDecoder().decode(WidgetSystemStatus.self, from: data)

        XCTAssertEqual(decoded.importCount, 5)
        XCTAssertEqual(decoded.messageCount, 12)
        XCTAssertEqual(decoded.eventCount, 3)
        XCTAssertNotNil(decoded.lastImportDate)
        XCTAssertTrue(decoded.hasActiveSafety)
    }

    func testStatusLabelReady() {
        let status = WidgetSystemStatus(importCount: 1, messageCount: 1)
        XCTAssertEqual(status.statusLabel, String(localized: "widget.status.ready"))
    }

    func testStatusLabelInitializing() {
        let status = WidgetSystemStatus()
        XCTAssertEqual(status.statusLabel, String(localized: "widget.status.initializing"))
    }

    func testStatusLabelSafety() {
        let status = WidgetSystemStatus(hasActiveSafety: true)
        XCTAssertEqual(status.statusLabel, String(localized: "widget.status.safety"))
    }

    func testStatusColorGreen() {
        let status = WidgetSystemStatus(importCount: 1, messageCount: 1)
        XCTAssertEqual(status.statusColor, "green")
    }

    func testStatusColorYellow() {
        let status = WidgetSystemStatus()
        XCTAssertEqual(status.statusColor, "yellow")
    }

    func testStatusColorRed() {
        let status = WidgetSystemStatus(hasActiveSafety: true)
        XCTAssertEqual(status.statusColor, "red")
    }

    // MARK: - WidgetQuickStats

    func testQuickStatsDefaultValues() {
        let stats = WidgetQuickStats()
        XCTAssertEqual(stats.totalHosts, 0)
        XCTAssertEqual(stats.totalAlerts, 0)
        XCTAssertEqual(stats.openCirclebacks, 0)
        XCTAssertEqual(stats.fortifiedNodes, 0)
        XCTAssertEqual(stats.avgStrength, 0)
    }

    func testQuickStatsEncodeDecode() throws {
        let stats = WidgetQuickStats(
            totalHosts: 10,
            totalAlerts: 2,
            openCirclebacks: 3,
            fortifiedNodes: 5,
            avgStrength: 4.5
        )

        let data = try JSONEncoder().encode(stats)
        let decoded = try JSONDecoder().decode(WidgetQuickStats.self, from: data)

        XCTAssertEqual(decoded.totalHosts, 10)
        XCTAssertEqual(decoded.totalAlerts, 2)
        XCTAssertEqual(decoded.openCirclebacks, 3)
        XCTAssertEqual(decoded.fortifiedNodes, 5)
        XCTAssertEqual(decoded.avgStrength, 4.5, accuracy: 0.01)
    }

    // MARK: - WidgetDataStore (persistence via UserDefaults suite)

    func testUpdateAndLoadSystemStatus() {
        let status = WidgetSystemStatus(importCount: 7, messageCount: 3)
        WidgetDataStore.updateSystemStatus(status)

        let loaded = WidgetDataStore.loadSystemStatus()
        XCTAssertEqual(loaded.importCount, 7)
        XCTAssertEqual(loaded.messageCount, 3)
    }

    func testUpdateAndLoadQuickStats() {
        let stats = WidgetQuickStats(totalHosts: 20, fortifiedNodes: 8)
        WidgetDataStore.updateQuickStats(stats)

        let loaded = WidgetDataStore.loadQuickStats()
        XCTAssertEqual(loaded.totalHosts, 20)
        XCTAssertEqual(loaded.fortifiedNodes, 8)
    }

    func testLoadDefaultStatusWhenEmpty() {
        let loaded = WidgetDataStore.loadSystemStatus()
        XCTAssertEqual(loaded.importCount, 0)
        XCTAssertEqual(loaded.messageCount, 0)
    }

    func testLoadDefaultStatsWhenEmpty() {
        let loaded = WidgetDataStore.loadQuickStats()
        XCTAssertEqual(loaded.totalHosts, 0)
    }
}
