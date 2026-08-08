import AppIntents
import SwiftUI

// MARK: - AegisTab Enum for AppIntents

public enum AegisTabName: String, AppEnum {
    case dashboard
    case imports
    case interfaces
    case core
    case training
    case search
    case chat
    case tasks
    case insights
    case timeline
    case journal
    case website
    case settings

    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Tab")

    public var displayRepresentation: DisplayRepresentation {
        switch self {
        case .dashboard: String(localized: "tab.dashboard")
        case .imports: String(localized: "tab.import")
        case .interfaces: String(localized: "tab.interfaces")
        case .core: String(localized: "tab.ariacore")
        case .training: String(localized: "tab.training")
        case .search: String(localized: "tab.search")
        case .chat: String(localized: "tab.chat")
        case .tasks: String(localized: "tab.tasks")
        case .insights: String(localized: "tab.insights")
        case .timeline: String(localized: "tab.timeline")
        case .journal: String(localized: "tab.journal")
        case .website: String(localized: "tab.website")
        case .settings: String(localized: "tab.settings")
        }
    }
}

// MARK: - Export Format Enum for AppIntents

public enum ExportFormatIntent: String, AppEnum {
    case csv
    case json
    case pdf

    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Export Format")

    public var displayRepresentation: DisplayRepresentation {
        switch self {
        case .csv: "CSV"
        case .json: "JSON"
        case .pdf: "PDF"
        }
    }
}

// MARK: - Task Priority Enum for AppIntents

public enum TaskPriorityIntent: String, AppEnum {
    case low
    case medium
    case high

    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: LocalizedStringResource("task.priority"))

    public var displayRepresentation: DisplayRepresentation {
        switch self {
        case .low: String(localized: "task.priority.low")
        case .medium: String(localized: "task.priority.medium")
        case .high: String(localized: "task.priority.high")
        }
    }
}

// MARK: - Open Tab Intent

public struct OpenTabIntent: AppIntent {
    public static var title: LocalizedStringResource = String(localized: "intent.open.title")
    public static var description = IntentDescription(String(localized: "intent.open.description"))
    public static var openAppWhenRun: Bool = true

    @Parameter(title: "Tab")
    public var tab: AegisTabName

    public init() {}

    public init(tab: AegisTabName) {
        self.tab = tab
    }

    public func perform() async -> some IntentResult & ReturnsValue<String> {
        let notification = Notification.Name("AEGISNavigateToTab")
        NotificationCenter.default.post(notification, object: tab.rawValue)
        return .result(value: String(localized: "intent.open.result \(tab.rawValue)"))
    }
}

// MARK: - Export Data Intent

public struct ExportDataIntent: AppIntent {
    public static var title: LocalizedStringResource = String(localized: "intent.export.title")
    public static var description = IntentDescription(String(localized: "intent.export.description"))
    public static var openAppWhenRun: Bool = true

    @Parameter(title: "Format")
    public var format: ExportFormatIntent

    public init() {}

    public init(format: ExportFormatIntent) {
        self.format = format
    }

    public func perform() async -> some IntentResult & ReturnsValue<String> {
        let notification = Notification.Name("AEGISExportData")
        NotificationCenter.default.post(notification, object: format.rawValue)
        return .result(value: String(localized: "intent.export.result \(format.rawValue.uppercased())"))
    }
}

// MARK: - Search Data Intent

public struct SearchDataIntent: AppIntent {
    public static var title: LocalizedStringResource = String(localized: "intent.search.title")
    public static var description = IntentDescription(String(localized: "intent.search.description"))
    public static var openAppWhenRun: Bool = true

    @Parameter(title: "Suchbegriff")
    public var query: String

    public init() {}

    public init(query: String) {
        self.query = query
    }

    public func perform() async -> some IntentResult & ReturnsValue<String> {
        let notification = Notification.Name("AEGISSearchData")
        NotificationCenter.default.post(notification, object: query)
        return .result(value: String(localized: "intent.search.result \(query)"))
    }
}

// MARK: - Create Task Intent

public struct CreateTaskIntent: AppIntent {
    public static var title: LocalizedStringResource = String(localized: "intent.createtask.title")
    public static var description = IntentDescription(String(localized: "intent.createtask.description"))
    public static var openAppWhenRun: Bool = true

    @Parameter(title: String(localized: "intent.createtask.param.title"))
    public var title: String

    @Parameter(title: String(localized: "intent.createtask.param.priority"))
    public var priority: TaskPriorityIntent

    public init() {}

    public init(title: String, priority: TaskPriorityIntent = .medium) {
        self.title = title
        self.priority = priority
    }

    public func perform() async -> some IntentResult & ReturnsValue<String> {
        let notification = Notification.Name("AEGISCreateTask")
        let userInfo: [String: Any] = ["title": title, "priority": priority.rawValue]
        NotificationCenter.default.post(notification, object: nil, userInfo: userInfo)
        return .result(value: String(localized: "intent.createtask.result \(title)"))
    }
}

// MARK: - Get Task Summary Intent

public struct GetTaskSummaryIntent: AppIntent {
    public static var title: LocalizedStringResource = String(localized: "intent.tasksummary.title")
    public static var description = IntentDescription(String(localized: "intent.tasksummary.description"))
    public static var openAppWhenRun: Bool = true

    public init() {}

    public func perform() async -> some IntentResult & ReturnsValue<String> {
        let notification = Notification.Name("AEGISNavigateToTab")
        NotificationCenter.default.post(notification, object: "tasks")
        return .result(value: String(localized: "intent.tasksummary.result"))
    }
}

// MARK: - Get Privacy Report Intent

public struct GetPrivacyReportIntent: AppIntent {
    public static var title: LocalizedStringResource = String(localized: "intent.privacy.title")
    public static var description = IntentDescription(String(localized: "intent.privacy.description"))
    public static var openAppWhenRun: Bool = true

    public init() {}

    public func perform() async -> some IntentResult & ReturnsValue<String> {
        let notification = Notification.Name("AEGISNavigateToTab")
        NotificationCenter.default.post(notification, object: "settings")
        return .result(value: String(localized: "intent.privacy.result"))
    }
}

// MARK: - App Shortcuts Provider

public struct AegisAppShortcutsProvider: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: OpenTabIntent(tab: .dashboard),
            phrases: [
                "Oeffne AEGIS Dashboard",
                "Zeig mir das AEGIS Dashboard",
                "AEGIS Dashboard oeffnen"
            ],
            shortTitle: "Dashboard",
            systemImageName: "gauge.with.dots.needle.50percent"
        )

        AppShortcut(
            intent: OpenTabIntent(tab: .chat),
            phrases: [
                "Oeffne AEGIS Chat",
                "Zeig mir den AEGIS Chat",
                "AEGIS Chat oeffnen"
            ],
            shortTitle: "Chat",
            systemImageName: "bubble.left.and.bubble.right"
        )

        AppShortcut(
            intent: OpenTabIntent(tab: .tasks),
            phrases: [
                "Oeffne AEGIS Aufgaben",
                "Zeig mir die AEGIS Aufgaben",
                "AEGIS Aufgaben oeffnen"
            ],
            shortTitle: String(localized: "intent.shortcut.tasks"),
            systemImageName: "checklist"
        )

        AppShortcut(
            intent: ExportDataIntent(format: .csv),
            phrases: [
                "Exportiere AEGIS Daten als CSV",
                "AEGIS Daten exportieren",
                "AEGIS Export starten"
            ],
            shortTitle: String(localized: "intent.shortcut.export"),
            systemImageName: "square.and.arrow.up"
        )

        AppShortcut(
            intent: SearchDataIntent(query: "test"),
            phrases: [
                "Durchsuche AEGIS",
                "AEGIS Suche starten",
                "Suche in AEGIS"
            ],
            shortTitle: String(localized: "intent.shortcut.search"),
            systemImageName: "magnifyingglass"
        )

        AppShortcut(
            intent: CreateTaskIntent(title: "Neue Aufgabe"),
            phrases: [
                "Erstelle eine AEGIS Aufgabe",
                "Neue Aufgabe in AEGIS",
                "AEGIS Aufgabe anlegen"
            ],
            shortTitle: String(localized: "intent.shortcut.createtask"),
            systemImageName: "plus.circle"
        )

        AppShortcut(
            intent: GetTaskSummaryIntent(),
            phrases: [
                "Wie viele Aufgaben habe ich in AEGIS",
                "AEGIS Aufgaben Zusammenfassung",
                "Zeig mir meine AEGIS Aufgaben"
            ],
            shortTitle: String(localized: "intent.shortcut.tasksummary"),
            systemImageName: "chart.bar.doc.horizontal"
        )

        AppShortcut(
            intent: GetPrivacyReportIntent(),
            phrases: [
                "AEGIS Datenschutz Status",
                "Ist AEGIS privat",
                "AEGIS Datenschutz pruefen"
            ],
            shortTitle: String(localized: "intent.shortcut.privacy"),
            systemImageName: "lock.shield"
        )
    }
}
