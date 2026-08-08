import Foundation
import Observation

@MainActor
@Observable
public final class ShortcutManager {
    public private(set) var shortcuts: [AppShortcut] = []
    public private(set) var quickActions: [QuickAction] = []
    public private(set) var shortcutHistory: [ShortcutHistoryEntry] = []
    public private(set) var enabledShortcuts: Set<String> = []

    private let shortcutsKey = "aegis_shortcuts_v1"
    private let enabledKey = "aegis_enabled_shortcuts_v1"
    private let historyKey = "aegis_shortcut_history_v1"
    private let maxHistoryCount = 30

    public init() {
        enabledShortcuts = PersistenceHelper.loadOrDefault(Set<String>.self, forKey: enabledKey, defaultValue: [])
        shortcutHistory = PersistenceHelper.loadOrDefault([ShortcutHistoryEntry].self, forKey: historyKey, defaultValue: [])
        setupDefaultShortcuts()
        setupQuickActions()
    }

    // MARK: - Shortcuts

    private func setupDefaultShortcuts() {
        shortcuts = [
            AppShortcut(
                id: "open_dashboard",
                name: String(localized: "shortcut.dashboard.name"),
                description: String(localized: "shortcut.dashboard.description"),
                icon: "gauge.with.dots.needle.50percent",
                category: .navigation,
                parameters: [],
                isEnabled: enabledShortcuts.contains("open_dashboard")
            ),
            AppShortcut(
                id: "open_import",
                name: String(localized: "shortcut.import.name"),
                description: String(localized: "shortcut.import.description"),
                icon: "tray.and.arrow.down",
                category: .navigation,
                parameters: [],
                isEnabled: enabledShortcuts.contains("open_import")
            ),
            AppShortcut(
                id: "open_core",
                name: String(localized: "shortcut.core.name"),
                description: String(localized: "shortcut.core.description"),
                icon: "brain.head.profile",
                category: .navigation,
                parameters: [],
                isEnabled: enabledShortcuts.contains("open_core")
            ),
            AppShortcut(
                id: "open_chat",
                name: String(localized: "shortcut.chat.name"),
                description: String(localized: "shortcut.chat.description"),
                icon: "bubble.left.and.bubble.right",
                category: .navigation,
                parameters: [],
                isEnabled: enabledShortcuts.contains("open_chat")
            ),
            AppShortcut(
                id: "export_data",
                name: String(localized: "shortcut.export.name"),
                description: String(localized: "shortcut.export.description"),
                icon: "square.and.arrow.up",
                category: .action,
                parameters: [
                    ShortcutParameter(name: String(localized: "shortcut.param.format"), type: .string, options: ["CSV", "JSON", "PDF"])
                ],
                isEnabled: enabledShortcuts.contains("export_data")
            ),
            AppShortcut(
                id: "search_data",
                name: String(localized: "shortcut.search.name"),
                description: String(localized: "shortcut.search.description"),
                icon: "magnifyingglass",
                category: .action,
                parameters: [
                    ShortcutParameter(name: String(localized: "shortcut.param.query"), type: .string, options: [])
                ],
                isEnabled: enabledShortcuts.contains("search_data")
            ),
            AppShortcut(
                id: "privacy_report",
                name: String(localized: "shortcut.privacy.name"),
                description: String(localized: "shortcut.privacy.description"),
                icon: "lock.shield",
                category: .information,
                parameters: [],
                isEnabled: enabledShortcuts.contains("privacy_report")
            ),
            AppShortcut(
                id: "analytics_view",
                name: String(localized: "shortcut.analytics.name"),
                description: String(localized: "shortcut.analytics.description"),
                icon: "chart.bar",
                category: .information,
                parameters: [],
                isEnabled: enabledShortcuts.contains("analytics_view")
            ),
        ]
    }

    private func setupQuickActions() {
        quickActions = [
            QuickAction(
                id: "action_export_csv",
                name: String(localized: "quickaction.export.csv"),
                icon: "doc.text",
                shortcutId: "export_data",
                parameters: ["format": "CSV"]
            ),
            QuickAction(
                id: "action_export_json",
                name: String(localized: "quickaction.export.json"),
                icon: "doc.text",
                shortcutId: "export_data",
                parameters: ["format": "JSON"]
            ),
            QuickAction(
                id: "action_search",
                name: String(localized: "quickaction.search"),
                icon: "magnifyingglass",
                shortcutId: "search_data",
                parameters: [:]
            ),
            QuickAction(
                id: "action_privacy",
                name: String(localized: "quickaction.privacy"),
                icon: "lock.shield",
                shortcutId: "privacy_report",
                parameters: [:]
            ),
        ]
    }

    // MARK: - Enable/Disable

    public func toggleShortcut(_ shortcut: AppShortcut) {
        if enabledShortcuts.contains(shortcut.id) {
            enabledShortcuts.remove(shortcut.id)
        } else {
            enabledShortcuts.insert(shortcut.id)
        }
        PersistenceHelper.save(enabledShortcuts, forKey: enabledKey)
        updateShortcutStates()
    }

    public func enableAllShortcuts() {
        for shortcut in shortcuts {
            enabledShortcuts.insert(shortcut.id)
        }
        PersistenceHelper.save(enabledShortcuts, forKey: enabledKey)
        updateShortcutStates()
    }

    public func disableAllShortcuts() {
        enabledShortcuts.removeAll()
        PersistenceHelper.save(enabledShortcuts, forKey: enabledKey)
        updateShortcutStates()
    }

    private func updateShortcutStates() {
        for i in shortcuts.indices {
            shortcuts[i] = AppShortcut(
                id: shortcuts[i].id,
                name: shortcuts[i].name,
                description: shortcuts[i].description,
                icon: shortcuts[i].icon,
                category: shortcuts[i].category,
                parameters: shortcuts[i].parameters,
                isEnabled: enabledShortcuts.contains(shortcuts[i].id)
            )
        }
    }

    // MARK: - Execute

    public func executeShortcut(_ shortcut: AppShortcut, parameters: [String: String] = [:]) -> ShortcutResult {
        logHistory(shortcut: shortcut, parameters: parameters)

        switch shortcut.id {
        case "open_dashboard":
            return .navigateTo(.dashboard)
        case "open_import":
            return .navigateTo(.imports)
        case "open_core":
            return .navigateTo(.core)
        case "open_chat":
            return .navigateTo(.chat)
        case "export_data":
            let format = parameters["format"] ?? "CSV"
            return .performAction(.export(format: format))
        case "search_data":
            let query = parameters["query"] ?? ""
            return .performAction(.search(query: query))
        case "privacy_report":
            return .navigateTo(.privacy)
        case "analytics_view":
            return .navigateTo(.analytics)
        default:
            return .failure(String(localized: "shortcut.error.unknown"))
        }
    }

    // MARK: - History

    private func logHistory(shortcut: AppShortcut, parameters: [String: String]) {
        let entry = ShortcutHistoryEntry(
            shortcutId: shortcut.id,
            shortcutName: shortcut.name,
            parameters: parameters,
            executedAt: Date()
        )
        shortcutHistory.insert(entry, at: 0)
        if shortcutHistory.count > maxHistoryCount {
            shortcutHistory = Array(shortcutHistory.prefix(maxHistoryCount))
        }
        PersistenceHelper.save(shortcutHistory, forKey: historyKey)
    }

    public func clearHistory() {
        shortcutHistory.removeAll()
        PersistenceHelper.save(shortcutHistory, forKey: historyKey)
    }

    // MARK: - Computed

    public var enabledCount: Int { enabledShortcuts.count }
    public var disabledCount: Int { shortcuts.count - enabledCount }

    public func shortcuts(for category: ShortcutCategory) -> [AppShortcut] {
        shortcuts.filter { $0.category == category }
    }

    public func recentShortcuts(limit: Int = 5) -> [AppShortcut] {
        let recentIds = Array(Set(shortcutHistory.prefix(limit).map(\.shortcutId)))
        return recentIds.compactMap { id in shortcuts.first(where: { $0.id == id }) }
    }
}


