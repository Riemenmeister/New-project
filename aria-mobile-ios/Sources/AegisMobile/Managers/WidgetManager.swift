import Foundation
import Observation

@MainActor
@Observable
public final class WidgetManager {
    public private(set) var widgetConfigs: [WidgetConfig] = []
    public private(set) var widgetActions: [WidgetAction] = []
    public private(set) var widgetHistory: [WidgetInteractionEntry] = []
    public private(set) var liveActivities: [LiveActivity] = []

    private let configsKey = "aegis_widget_configs_v2"
    private let actionsKey = "aegis_widget_actions_v1"
    private let historyKey = "aegis_widget_history_v1"
    private let liveActivitiesKey = "aegis_widget_live_activities_v1"
    private let maxHistoryCount = 50

    public init() {
        widgetConfigs = PersistenceHelper.loadOrDefault([WidgetConfig].self, forKey: configsKey, defaultValue: [])
        widgetActions = PersistenceHelper.loadOrDefault([WidgetAction].self, forKey: actionsKey, defaultValue: [])
        widgetHistory = PersistenceHelper.loadOrDefault([WidgetInteractionEntry].self, forKey: historyKey, defaultValue: [])
        liveActivities = PersistenceHelper.loadOrDefault([LiveActivity].self, forKey: liveActivitiesKey, defaultValue: [])
        loadDefaultConfigs()
        loadDefaultActions()
    }

    // MARK: - Widget Configs

    private func loadDefaultConfigs() {
        if widgetConfigs.isEmpty {
            widgetConfigs = [
                WidgetConfig(
                    id: "widget_status",
                    name: String(localized: "widgetconfig.status.name"),
                    description: String(localized: "widgetconfig.status.description"),
                    icon: "gauge.with.dots.needle.50percent",
                    family: .systemSmall,
                    isEnabled: true
                ),
                WidgetConfig(
                    id: "widget_stats",
                    name: String(localized: "widgetconfig.stats.name"),
                    description: String(localized: "widgetconfig.stats.description"),
                    icon: "chart.bar",
                    family: .systemMedium,
                    isEnabled: true
                ),
                WidgetConfig(
                    id: "widget_quick",
                    name: String(localized: "widgetconfig.quick.name"),
                    description: String(localized: "widgetconfig.quick.description"),
                    icon: "bolt.fill",
                    family: .systemSmall,
                    isEnabled: true
                ),
                WidgetConfig(
                    id: "widget_privacy",
                    name: String(localized: "widgetconfig.privacy.name"),
                    description: String(localized: "widgetconfig.privacy.description"),
                    icon: "lock.shield",
                    family: .systemSmall,
                    isEnabled: false
                ),
                WidgetConfig(
                    id: "widget_export",
                    name: String(localized: "widgetconfig.export.name"),
                    description: String(localized: "widgetconfig.export.description"),
                    icon: "square.and.arrow.up",
                    family: .systemMedium,
                    isEnabled: false
                ),
            ]
            save()
        }
    }

    private func loadDefaultActions() {
        if widgetActions.isEmpty {
            widgetActions = [
                WidgetAction(id: "action_open_dashboard", name: String(localized: "widgetaction.open.dashboard"), icon: "gauge.with.dots.needle.50percent", destination: .dashboard, shortcutId: "open_dashboard"),
                WidgetAction(id: "action_open_import", name: String(localized: "widgetaction.open.import"), icon: "tray.and.arrow.down", destination: .imports, shortcutId: "open_import"),
                WidgetAction(id: "action_open_core", name: String(localized: "widgetaction.open.core"), icon: "brain.head.profile", destination: .core, shortcutId: "open_core"),
                WidgetAction(id: "action_open_chat", name: String(localized: "widgetaction.open.chat"), icon: "bubble.left.and.bubble.right", destination: .chat, shortcutId: "open_chat"),
                WidgetAction(id: "action_export_csv", name: String(localized: "widgetaction.export.csv"), icon: "doc.text", destination: nil, shortcutId: "export_data"),
                WidgetAction(id: "action_search", name: String(localized: "widgetaction.search"), icon: "magnifyingglass", destination: .search, shortcutId: "search_data"),
                WidgetAction(id: "action_privacy", name: String(localized: "widgetaction.privacy"), icon: "lock.shield", destination: .privacy, shortcutId: "privacy_report"),
            ]
            save()
        }
    }

    // MARK: - Toggle Widget

    public func toggleWidget(_ config: WidgetConfig) {
        if let index = widgetConfigs.firstIndex(where: { $0.id == config.id }) {
            widgetConfigs[index].isEnabled.toggle()
            save()
        }
    }

    public func updateWidget(_ config: WidgetConfig, name: String, description: String, isEnabled: Bool) {
        if let index = widgetConfigs.firstIndex(where: { $0.id == config.id }) {
            widgetConfigs[index] = WidgetConfig(
                id: config.id,
                name: name,
                description: description,
                icon: config.icon,
                family: config.family,
                isEnabled: isEnabled
            )
            save()
        }
    }

    // MARK: - Execute Action

    public func executeAction(_ action: WidgetAction) -> WidgetActionResult {
        logInteraction(action: action)
        return .navigateTo(action.destination ?? .dashboard)
    }

    public func executeDeepLink(_ url: URL) -> WidgetActionResult {
        guard let host = url.host else { return .failure(String(localized: "widget.error.invalidurl")) }

        let action = widgetActions.first(where: { $0.shortcutId == host })
        if let action {
            logInteraction(action: action)
            return .navigateTo(action.destination ?? .dashboard)
        }

        if host == "dashboard" { return .navigateTo(.dashboard) }
        if host == "import" { return .navigateTo(.imports) }
        if host == "core" { return .navigateTo(.core) }
        if host == "chat" { return .navigateTo(.chat) }
        if host == "privacy" { return .navigateTo(.privacy) }
        if host == "analytics" { return .navigateTo(.analytics) }
        if host == "search" { return .navigateTo(.search) }

        return .failure(String(localized: "widget.error.unknownroute"))
    }

    // MARK: - Live Activities

    public func startLiveActivity(type: LiveActivityType, title: String, subtitle: String) {
        let activity = LiveActivity(
            id: UUID().uuidString,
            type: type,
            title: title,
            subtitle: subtitle,
            startDate: Date(),
            isActive: true
        )
        liveActivities.append(activity)
        save()
    }

    public func updateLiveActivity(id: String, subtitle: String) {
        if let index = liveActivities.firstIndex(where: { $0.id == id }) {
            liveActivities[index] = LiveActivity(
                id: liveActivities[index].id,
                type: liveActivities[index].type,
                title: liveActivities[index].title,
                subtitle: subtitle,
                startDate: liveActivities[index].startDate,
                isActive: liveActivities[index].isActive
            )
            save()
        }
    }

    public func endLiveActivity(id: String) {
        if let index = liveActivities.firstIndex(where: { $0.id == id }) {
            liveActivities[index] = LiveActivity(
                id: liveActivities[index].id,
                type: liveActivities[index].type,
                title: liveActivities[index].title,
                subtitle: liveActivities[index].subtitle,
                startDate: liveActivities[index].startDate,
                isActive: false
            )
            save()
        }
    }

    public func removeLiveActivity(id: String) {
        liveActivities.removeAll { $0.id == id }
        save()
    }

    // MARK: - History

    private func logInteraction(action: WidgetAction) {
        let entry = WidgetInteractionEntry(
            id: UUID().uuidString,
            actionId: action.id,
            actionName: action.name,
            executedAt: Date()
        )
        widgetHistory.insert(entry, at: 0)
        if widgetHistory.count > maxHistoryCount {
            widgetHistory = Array(widgetHistory.prefix(maxHistoryCount))
        }
        PersistenceHelper.save(widgetHistory, forKey: historyKey)
    }

    public func clearHistory() {
        widgetHistory.removeAll()
        PersistenceHelper.save(widgetHistory, forKey: historyKey)
    }

    // MARK: - Computed

    public var enabledWidgetCount: Int { widgetConfigs.filter(\.isEnabled).count }
    public var activeLiveActivityCount: Int { liveActivities.filter(\.isActive).count }

    public func actions(for destination: WidgetActionResult.WidgetDestination?) -> [WidgetAction] {
        widgetActions.filter { $0.destination == destination }
    }

    // MARK: - Private

    private func save() {
        PersistenceHelper.save(widgetConfigs, forKey: configsKey)
        PersistenceHelper.save(widgetActions, forKey: actionsKey)
        PersistenceHelper.save(liveActivities, forKey: liveActivitiesKey)
    }
}


