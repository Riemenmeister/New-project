import Foundation
import Observation

@MainActor
@Observable
public final class AutoRefreshManager {
    public private(set) var isAutoRefreshEnabled: Bool
    public private(set) var refreshInterval: RefreshInterval
    public private(set) var lastRefreshDate: Date?
    public private(set) var refreshCount: Int
    public private(set) var refreshHistory: [RefreshHistoryEntry]
    public private(set) var isRefreshing: Bool

    private let settingsKey = "aegis_auto_refresh_settings_v1"
    private let historyKey = "aegis_auto_refresh_history_v1"
    private var refreshTask: Task<Void, Never>?
    private let maxHistoryCount = 30

    public init() {
        let settings = PersistenceHelper.loadOrDefault(RefreshSettings.self, forKey: settingsKey, defaultValue: RefreshSettings())
        self.isAutoRefreshEnabled = settings.isEnabled
        self.refreshInterval = settings.interval
        self.lastRefreshDate = PersistenceHelper.object(forKey: "\(settingsKey)_last")
        self.refreshCount = PersistenceHelper.integer(forKey: "\(settingsKey)_count")
        self.refreshHistory = PersistenceHelper.loadOrDefault([RefreshHistoryEntry].self, forKey: historyKey, defaultValue: [])
        self.isRefreshing = false

        if isAutoRefreshEnabled {
            startAutoRefresh()
        }
    }

    // MARK: - Settings

    public func setAutoRefreshEnabled(_ enabled: Bool) {
        isAutoRefreshEnabled = enabled
        saveSettings()
        if enabled {
            startAutoRefresh()
        } else {
            stopAutoRefresh()
        }
    }

    public func setRefreshInterval(_ interval: RefreshInterval) {
        refreshInterval = interval
        saveSettings()
        if isAutoRefreshEnabled {
            stopAutoRefresh()
            startAutoRefresh()
        }
    }

    // MARK: - Manual Refresh

    public func manualRefresh(
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        onRefresh: @escaping () -> Void
    ) {
        guard !isRefreshing else { return }
        performRefresh(onRefresh: onRefresh)
    }

    // MARK: - Auto Refresh

    private func startAutoRefresh() {
        refreshTask?.cancel()
        let interval = refreshInterval
        refreshTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(interval.seconds))
                guard !Task.isCancelled else { break }
                self?.performRefresh(onRefresh: {})
            }
        }
    }

    private func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    private func performRefresh(onRefresh: @escaping () -> Void) {
        isRefreshing = true
        lastRefreshDate = Date()
        refreshCount += 1
        PersistenceHelper.set(lastRefreshDate, forKey: "\(settingsKey)_last")
        PersistenceHelper.set(refreshCount, forKey: "\(settingsKey)_count")

        let entry = RefreshHistoryEntry(refreshedAt: Date(), type: isAutoRefreshEnabled ? .auto : .manual)
        refreshHistory.insert(entry, at: 0)
        if refreshHistory.count > maxHistoryCount {
            refreshHistory = Array(refreshHistory.prefix(maxHistoryCount))
        }
        PersistenceHelper.save(refreshHistory, forKey: historyKey)

        onRefresh()
        isRefreshing = false
    }

    // MARK: - History

    public func clearHistory() {
        refreshHistory.removeAll()
        PersistenceHelper.save(refreshHistory, forKey: historyKey)
    }

    // MARK: - Formatting

    public var timeSinceLastRefresh: String {
        guard let lastDate = lastRefreshDate else {
            return String(localized: "refresh.never")
        }
        return lastDate.formatted(.relative(presentation: .named))
    }

    public var nextRefreshDate: Date? {
        guard isAutoRefreshEnabled, let lastDate = lastRefreshDate else { return nil }
        return lastDate.addingTimeInterval(refreshInterval.seconds)
    }

    public var formattedNextRefresh: String {
        guard let next = nextRefreshDate else {
            return String(localized: "refresh.notscheduled")
        }
        return next.formatted(.relative(presentation: .named))
    }

    // MARK: - Private

    private func saveSettings() {
        let settings = RefreshSettings(isEnabled: isAutoRefreshEnabled, interval: refreshInterval)
        PersistenceHelper.save(settings, forKey: settingsKey)
    }
}

// MARK: - Refresh Models

public struct RefreshSettings: Codable, Sendable {
    public let isEnabled: Bool
    public let interval: RefreshInterval

    public init(isEnabled: Bool = false, interval: RefreshInterval = .every30Minutes) {
        self.isEnabled = isEnabled
        self.interval = interval
    }
}

public enum RefreshInterval: String, CaseIterable, Identifiable, Codable, Sendable {
    case every5Minutes
    case every15Minutes
    case every30Minutes
    case everyHour
    case every2Hours
    case every6Hours
    case every12Hours
    case everyDay

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .every5Minutes: String(localized: "refresh.interval.5min")
        case .every15Minutes: String(localized: "refresh.interval.15min")
        case .every30Minutes: String(localized: "refresh.interval.30min")
        case .everyHour: String(localized: "refresh.interval.1hour")
        case .every2Hours: String(localized: "refresh.interval.2hours")
        case .every6Hours: String(localized: "refresh.interval.6hours")
        case .every12Hours: String(localized: "refresh.interval.12hours")
        case .everyDay: String(localized: "refresh.interval.1day")
        }
    }

    public var seconds: TimeInterval {
        switch self {
        case .every5Minutes: 300
        case .every15Minutes: 900
        case .every30Minutes: 1800
        case .everyHour: 3600
        case .every2Hours: 7200
        case .every6Hours: 21600
        case .every12Hours: 43200
        case .everyDay: 86400
        }
    }
}

public enum RefreshType: String, Codable, Sendable {
    case manual
    case auto
}

public struct RefreshHistoryEntry: Codable, Identifiable, Sendable {
    public let id: UUID
    public let refreshedAt: Date
    public let type: RefreshType

    public init(refreshedAt: Date, type: RefreshType) {
        self.id = UUID()
        self.refreshedAt = refreshedAt
        self.type = type
    }
}
