import Foundation
import WidgetKit

public enum WidgetDataStore {
    private static let suiteName = "group.local.aegis.mobile"
    private static let statusKey = "widget_system_status"
    private static let statsKey = "widget_quick_stats"

    public static var shared: UserDefaults? {
        UserDefaults(suiteName: suiteName)
    }

    // MARK: - System Status

    public static func updateSystemStatus(_ status: WidgetSystemStatus) {
        guard let data = try? JSONEncoder().encode(status) else { return }
        shared?.set(data, forKey: statusKey)
        WidgetCenter.shared.reloadAllTimelines()
    }

    public static func loadSystemStatus() -> WidgetSystemStatus {
        guard let data = shared?.data(forKey: statusKey),
              let status = try? JSONDecoder().decode(WidgetSystemStatus.self, from: data) else {
            return WidgetSystemStatus()
        }
        return status
    }

    // MARK: - Quick Stats

    public static func updateQuickStats(_ stats: WidgetQuickStats) {
        guard let data = try? JSONEncoder().encode(stats) else { return }
        shared?.set(data, forKey: statsKey)
        WidgetCenter.shared.reloadAllTimelines()
    }

    public static func loadQuickStats() -> WidgetQuickStats {
        guard let data = shared?.data(forKey: statsKey),
              let stats = try? JSONDecoder().decode(WidgetQuickStats.self, from: data) else {
            return WidgetQuickStats()
        }
        return stats
    }

    // MARK: - Sync from Stores

    public static func syncFromStores(
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore
    ) {
        let status = WidgetSystemStatus(
            importCount: importStore.bundles.count,
            messageCount: chatStore.messages.count,
            eventCount: coreStore.interfaceEreignisse.count,
            lastImportDate: importStore.bundles.last?.importedAt,
            hasActiveSafety: coreStore.lastAutonomyResult?.entscheidung == .blockieren
        )
        updateSystemStatus(status)

        let stats = WidgetQuickStats(
            totalHosts: importStore.totalHosts,
            totalAlerts: importStore.totalAlerts,
            openCirclebacks: chatStore.openCirclebacks.count,
            fortifiedNodes: rpgStore.fortifiedCount,
            avgStrength: rpgStore.averageStrength
        )
        updateQuickStats(stats)
    }
}

// MARK: - Shared Data Structures

public struct WidgetSystemStatus: Codable, Sendable {
    public let importCount: Int
    public let messageCount: Int
    public let eventCount: Int
    public let lastImportDate: Date?
    public let hasActiveSafety: Bool

    public init(
        importCount: Int = 0,
        messageCount: Int = 0,
        eventCount: Int = 0,
        lastImportDate: Date? = nil,
        hasActiveSafety: Bool = false
    ) {
        self.importCount = importCount
        self.messageCount = messageCount
        self.eventCount = eventCount
        self.lastImportDate = lastImportDate
        self.hasActiveSafety = hasActiveSafety
    }

    public var statusLabel: String {
        if hasActiveSafety { return String(localized: "widget.status.safety") }
        if importCount == 0 && messageCount == 0 { return String(localized: "widget.status.initializing") }
        return String(localized: "widget.status.ready")
    }

    public var statusColor: String {
        if hasActiveSafety { return "red" }
        if importCount == 0 && messageCount == 0 { return "yellow" }
        return "green"
    }
}

public struct WidgetQuickStats: Codable, Sendable {
    public let totalHosts: Int
    public let totalAlerts: Int
    public let openCirclebacks: Int
    public let fortifiedNodes: Int
    public let avgStrength: Double

    public init(
        totalHosts: Int = 0,
        totalAlerts: Int = 0,
        openCirclebacks: Int = 0,
        fortifiedNodes: Int = 0,
        avgStrength: Double = 0
    ) {
        self.totalHosts = totalHosts
        self.totalAlerts = totalAlerts
        self.openCirclebacks = openCirclebacks
        self.fortifiedNodes = fortifiedNodes
        self.avgStrength = avgStrength
    }
}
