import Testing
import Foundation
@testable import AegisMobile

@Suite("WidgetTests")
struct WidgetTests {

    // MARK: - WidgetSystemStatus

    @Test("WidgetSystemStatus defaults to zero")
    func widgetSystemStatusDefaults() {
        let status = WidgetSystemStatus()
        #expect(status.importCount == 0)
        #expect(status.messageCount == 0)
        #expect(status.eventCount == 0)
        #expect(status.lastImportDate == nil)
        #expect(status.hasActiveSafety == false)
    }

    @Test("WidgetSystemStatus statusLabel shows ready when data exists")
    func widgetSystemStatusLabelReady() {
        let status = WidgetSystemStatus(importCount: 1, messageCount: 5, eventCount: 2)
        #expect(status.statusLabel == "Bereit")
    }

    @Test("WidgetSystemStatus statusLabel shows safety when active")
    func widgetSystemStatusLabelSafety() {
        let status = WidgetSystemStatus(hasActiveSafety: true)
        #expect(status.statusLabel == "SCHUTZ AKTIV")
    }

    @Test("WidgetSystemStatus statusLabel shows initializing when empty")
    func widgetSystemStatusLabelInitializing() {
        let status = WidgetSystemStatus()
        #expect(status.statusLabel == "Initialisiere...")
    }

    @Test("WidgetSystemStatus statusColor is green when ready")
    func widgetSystemStatusColorGreen() {
        let status = WidgetSystemStatus(importCount: 1, messageCount: 5, eventCount: 2)
        #expect(status.statusColor == "green")
    }

    @Test("WidgetSystemStatus statusColor is red when safety active")
    func widgetSystemStatusColorRed() {
        let status = WidgetSystemStatus(hasActiveSafety: true)
        #expect(status.statusColor == "red")
    }

    @Test("WidgetSystemStatus statusColor is yellow when initializing")
    func widgetSystemStatusColorYellow() {
        let status = WidgetSystemStatus()
        #expect(status.statusColor == "yellow")
    }

    // MARK: - WidgetQuickStats

    @Test("WidgetQuickStats defaults to zero")
    func widgetQuickStatsDefaults() {
        let stats = WidgetQuickStats()
        #expect(stats.totalHosts == 0)
        #expect(stats.totalAlerts == 0)
        #expect(stats.openCirclebacks == 0)
        #expect(stats.fortifiedNodes == 0)
        #expect(stats.avgStrength == 0)
    }

    @Test("WidgetQuickStats stores values correctly")
    func widgetQuickStatsStoresValues() {
        let stats = WidgetQuickStats(
            totalHosts: 10,
            totalAlerts: 3,
            openCirclebacks: 2,
            fortifiedNodes: 32,
            avgStrength: 5.7
        )
        #expect(stats.totalHosts == 10)
        #expect(stats.totalAlerts == 3)
        #expect(stats.openCirclebacks == 2)
        #expect(stats.fortifiedNodes == 32)
        #expect(stats.avgStrength == 5.7)
    }

    // MARK: - Codable

    @Test("WidgetSystemStatus encodes and decodes")
    func widgetSystemStatusCodable() throws {
        let status = WidgetSystemStatus(
            importCount: 5,
            messageCount: 20,
            eventCount: 10,
            lastImportDate: Date(),
            hasActiveSafety: true
        )
        let data = try JSONEncoder().encode(status)
        let decoded = try JSONDecoder().decode(WidgetSystemStatus.self, from: data)
        #expect(decoded.importCount == 5)
        #expect(decoded.messageCount == 20)
        #expect(decoded.eventCount == 10)
        #expect(decoded.hasActiveSafety == true)
    }

    @Test("WidgetQuickStats encodes and decodes")
    func widgetQuickStatsCodable() throws {
        let stats = WidgetQuickStats(
            totalHosts: 15,
            totalAlerts: 4,
            openCirclebacks: 1,
            fortifiedNodes: 48,
            avgStrength: 7.2
        )
        let data = try JSONEncoder().encode(stats)
        let decoded = try JSONDecoder().decode(WidgetQuickStats.self, from: data)
        #expect(decoded.totalHosts == 15)
        #expect(decoded.totalAlerts == 4)
        #expect(decoded.fortifiedNodes == 48)
        #expect(decoded.avgStrength == 7.2)
    }

    // MARK: - Widget Localization Keys

    @Test("Widget localization keys are not empty")
    func widgetLocalizationKeysNotEmpty() {
        let labels = [
            String(localized: "widget.status.safety"),
            String(localized: "widget.status.initializing"),
            String(localized: "widget.status.ready"),
            String(localized: "widget.hosts"),
            String(localized: "widget.alerts"),
            String(localized: "widget.imports"),
            String(localized: "widget.messages"),
            String(localized: "widget.events"),
            String(localized: "widget.fortified"),
            String(localized: "widget.open"),
            String(localized: "widget.circlebacks"),
            String(localized: "widget.systemstatus"),
            String(localized: "widget.avgstrength"),
            String(localized: "widget.displayname"),
            String(localized: "widget.description"),
            String(localized: "widget.quickstats.name"),
            String(localized: "widget.quickstats.description"),
            String(localized: "widget.quickstats.title")
        ]
        for label in labels {
            #expect(!label.isEmpty)
        }
    }
}
