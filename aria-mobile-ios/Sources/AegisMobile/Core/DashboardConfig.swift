import Foundation
import Observation

@MainActor
@Observable
public final class DashboardConfig {
    public var widgets: [DashboardWidgetConfig]

    private let storageKey = "aegis_dashboard_config_v1"

    public init() {
        self.widgets = Self.loadConfig() ?? Self.defaultWidgets
    }

    // MARK: - Default Config

    public static let defaultWidgets: [DashboardWidgetConfig] = [
        DashboardWidgetConfig(id: .safety, isVisible: true),
        DashboardWidgetConfig(id: .imports, isVisible: true),
        DashboardWidgetConfig(id: .chat, isVisible: true),
        DashboardWidgetConfig(id: .interfaces, isVisible: true),
        DashboardWidgetConfig(id: .core, isVisible: true),
        DashboardWidgetConfig(id: .training, isVisible: true),
        DashboardWidgetConfig(id: .tasks, isVisible: true),
        DashboardWidgetConfig(id: .insights, isVisible: true),
        DashboardWidgetConfig(id: .timeline, isVisible: true),
        DashboardWidgetConfig(id: .journal, isVisible: true),
        DashboardWidgetConfig(id: .summary, isVisible: true),
    ]

    // MARK: - Visible Widgets

    public var visibleWidgets: [DashboardWidgetConfig] {
        widgets.filter(\.isVisible)
    }

    public var visibleCount: Int {
        visibleWidgets.count
    }

    public var totalCount: Int {
        DashboardWidgetID.allCases.count
    }

    // MARK: - Actions

    public func toggleWidget(_ id: DashboardWidgetID) {
        guard let index = widgets.firstIndex(where: { $0.id == id }) else { return }
        widgets[index].isVisible.toggle()
        save()
    }

    public func moveWidget(from source: IndexSet, to destination: Int) {
        widgets.move(fromOffsets: source, toOffset: destination)
        save()
    }

    public func showAll() {
        for i in widgets.indices {
            widgets[i].isVisible = true
        }
        save()
    }

    public func hideAll() {
        for i in widgets.indices {
            widgets[i].isVisible = false
        }
        save()
    }

    public func resetToDefault() {
        widgets = Self.defaultWidgets
        save()
    }

    // MARK: - Persistence

    private func save() {
        PersistenceHelper.save(widgets, forKey: storageKey)
    }

    private static func loadConfig() -> [DashboardWidgetConfig]? {
        PersistenceHelper.load([DashboardWidgetConfig].self, forKey: storageKey)
    }
}

// MARK: - Widget Config Model

public struct DashboardWidgetConfig: Codable, Identifiable, Sendable {
    public let id: DashboardWidgetID
    public var isVisible: Bool

    public init(id: DashboardWidgetID, isVisible: Bool = true) {
        self.id = id
        self.isVisible = isVisible
    }
}

// MARK: - Widget ID

public enum DashboardWidgetID: String, CaseIterable, Codable, Identifiable, Sendable {
    case safety
    case imports
    case chat
    case interfaces
    case core
    case training
    case tasks
    case insights
    case timeline
    case journal
    case summary

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .safety: String(localized: "dashboard.widget.safety")
        case .imports: String(localized: "dashboard.widget.imports")
        case .chat: String(localized: "dashboard.widget.chat")
        case .interfaces: String(localized: "dashboard.widget.interfaces")
        case .core: String(localized: "dashboard.widget.core")
        case .training: String(localized: "dashboard.widget.training")
        case .tasks: String(localized: "dashboard.widget.tasks")
        case .insights: String(localized: "dashboard.widget.insights")
        case .timeline: String(localized: "dashboard.widget.timeline")
        case .journal: String(localized: "dashboard.widget.journal")
        case .summary: String(localized: "dashboard.widget.summary")
        }
    }

    public var systemImage: String {
        switch self {
        case .safety: "shield.checkered"
        case .imports: "tray.and.arrow.down"
        case .chat: "bubble.left.and.bubble.right"
        case .interfaces: "cable.connector"
        case .core: "brain.head.profile"
        case .training: "sparkles"
        case .tasks: "checklist"
        case .insights: "chart.bar.doc.horizontal"
        case .timeline: "clock"
        case .journal: "book.fill"
        case .summary: "chart.bar.doc.horizontal"
        }
    }

    public var description: String {
        switch self {
        case .safety: String(localized: "dashboard.widget.safety.description")
        case .imports: String(localized: "dashboard.widget.imports.description")
        case .chat: String(localized: "dashboard.widget.chat.description")
        case .interfaces: String(localized: "dashboard.widget.interfaces.description")
        case .core: String(localized: "dashboard.widget.core.description")
        case .training: String(localized: "dashboard.widget.training.description")
        case .tasks: String(localized: "dashboard.widget.tasks.description")
        case .insights: String(localized: "dashboard.widget.insights.description")
        case .timeline: String(localized: "dashboard.widget.timeline.description")
        case .journal: String(localized: "dashboard.widget.journal.description")
        case .summary: String(localized: "dashboard.widget.summary.description")
        }
    }
}
