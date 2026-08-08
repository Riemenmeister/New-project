import Foundation
import Observation

@MainActor
@Observable
public final class TimelineStore {
    public private(set) var events: [TimelineEvent] = []
    public var filter = TimelineFilter()
    public var searchText: String = ""

    public init() {}

    // MARK: - Computed

    public var filteredEvents: [TimelineEvent] {
        var result = events

        if let modules = filter.modules, !modules.isEmpty {
            result = result.filter { modules.contains($0.module) }
        }

        if let types = filter.types, !types.isEmpty {
            result = result.filter { types.contains($0.type) }
        }

        let query = searchText.isEmpty ? filter.searchText : searchText
        if let query, !query.isEmpty {
            let lower = query.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(lower) ||
                $0.detail.lowercased().contains(lower)
            }
        }

        return result.sorted { $0.timestamp > $1.timestamp }
    }

    public var groupedEvents: [TimelineGroup] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredEvents) { event in
            calendar.startOfDay(for: event.timestamp)
        }
        return grouped.map { date, events in
            let formatter = DateFormatter()
            formatter.locale = Locale.current
            formatter.dateStyle = .medium
            return TimelineGroup(date: date, dateLabel: formatter.string(from: date), events: events)
        }
        .sorted { $0.date > $1.date }
    }

    public var stats: TimelineStats {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today) ?? today

        let todayCount = events.filter { calendar.isDate($0.timestamp, inSameDayAs: today) }.count
        let weekCount = events.filter { $0.timestamp >= weekAgo }.count

        let moduleCounts = Dictionary(grouping: events, by: \.module).mapValues(\.count)
        let mostActive = moduleCounts.max(by: { $0.value < $1.value })?.key

        let uniqueDays = Set(events.map { calendar.startOfDay(for: $0.timestamp) }).count

        return TimelineStats(
            totalEvents: events.count,
            eventsToday: todayCount,
            eventsThisWeek: weekCount,
            mostActiveModule: mostActive,
            uniqueDays: uniqueDays
        )
    }

    public var isPopulated: Bool {
        !events.isEmpty
    }

    // MARK: - Build Events

    public func buildEvents(
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        taskStore: TaskStore,
        gamification: GamificationManager,
        tagManager: TagManager,
        analytics: AnalyticsManager
    ) {
        var all: [TimelineEvent] = []

        all.append(contentsOf: importEvents(store: importStore))
        all.append(contentsOf: chatEvents(store: chatStore))
        all.append(contentsOf: taskEvents(store: taskStore))
        all.append(contentsOf: gamificationEvents(store: gamification))
        all.append(contentsOf: tagEvents(store: tagManager))
        all.append(contentsOf: analyticsEvents(store: analytics))

        events = all.sorted { $0.timestamp > $1.timestamp }
    }

    // MARK: - Import Events

    private func importEvents(store: AegisImportStore) -> [TimelineEvent] {
        store.bundles.map { bundle in
            TimelineEvent(
                timestamp: bundle.importedAt,
                type: .importAction,
                title: String(localized: "timeline.event.imported \(bundle.sourceName)"),
                detail: "\(bundle.hosts.count) Hosts, \(bundle.predictiveAlerts.count) Alerts",
                icon: "tray.and.arrow.down",
                color: "orange",
                module: .importData
            )
        }
    }

    // MARK: - Chat Events

    private func chatEvents(store: AriaChatStore) -> [TimelineEvent] {
        store.messages.suffix(50).map { msg in
            let roleLabel = msg.role == .user ? String(localized: "timeline.event.user") : "Aria"
            return TimelineEvent(
                timestamp: msg.createdAt,
                type: .chat,
                title: String(localized: "timeline.event.chat \(roleLabel)"),
                detail: String(msg.text.prefix(80)),
                icon: "bubble.left.and.bubble.right",
                color: "teal",
                module: .chat
            )
        }
    }

    // MARK: - Task Events

    private func taskEvents(store: TaskStore) -> [TimelineEvent] {
        var events: [TimelineEvent] = []

        for task in store.items {
            events.append(TimelineEvent(
                timestamp: task.createdAt,
                type: .taskCreated,
                title: String(localized: "timeline.event.taskcreated \(task.title)"),
                detail: task.priority.label,
                icon: "checklist",
                color: "blue",
                module: .tasks
            ))

            if let completed = task.completedAt {
                events.append(TimelineEvent(
                    timestamp: completed,
                    type: .taskCompleted,
                    title: String(localized: "timeline.event.taskcompleted \(task.title)"),
                    detail: task.priority.label,
                    icon: "checkmark.circle.fill",
                    color: "green",
                    module: .tasks
                ))
            }
        }

        return events
    }

    // MARK: - Gamification Events

    private func gamificationEvents(store: GamificationManager) -> [TimelineEvent] {
        var events: [TimelineEvent] = []

        for activity in store.recentActivity {
            events.append(TimelineEvent(
                timestamp: activity.timestamp,
                type: .gamification,
                title: activity.details,
                detail: activity.type.label,
                icon: "star.fill",
                color: "yellow",
                module: .gamification
            ))
        }

        for badge in store.badges where badge.isUnlocked {
            if let unlocked = badge.unlockedAt {
                events.append(TimelineEvent(
                    timestamp: unlocked,
                    type: .badge,
                    title: String(localized: "timeline.event.badge \(badge.name)"),
                    detail: badge.rarity.label,
                    icon: "rosette",
                    color: "purple",
                    module: .gamification
                ))
            }
        }

        for milestone in store.milestones where milestone.isCompleted {
            if let completed = milestone.completedAt {
                events.append(TimelineEvent(
                    timestamp: completed,
                    type: .milestone,
                    title: String(localized: "timeline.event.milestone \(milestone.name)"),
                    detail: milestone.category.rawValue,
                    icon: "flag.fill",
                    color: "green",
                    module: .gamification
                ))
            }
        }

        return events
    }

    // MARK: - Tag Events

    private func tagEvents(store: TagManager) -> [TimelineEvent] {
        store.tags.map { tag in
            TimelineEvent(
                timestamp: tag.createdAt,
                type: .tagCreated,
                title: String(localized: "timeline.event.tagcreated \(tag.name)"),
                detail: tag.color.label,
                icon: "tag.fill",
                color: tag.color.rawValue,
                module: .tags
            )
        }
    }

    // MARK: - Analytics Events

    private func analyticsEvents(store: AnalyticsManager) -> [TimelineEvent] {
        var events: [TimelineEvent] = []

        if let lastLaunch = store.lastLaunchDate {
            events.append(TimelineEvent(
                timestamp: lastLaunch,
                type: .appLaunch,
                title: String(localized: "timeline.event.applaunch"),
                detail: String(localized: "timeline.event.applaunch.detail \(store.totalSessions)"),
                icon: "arrow.up.circle",
                color: "blue",
                module: .system
            ))
        }

        for entry in store.featureUsage where entry.count > 0 {
            events.append(TimelineEvent(
                timestamp: entry.lastUsed,
                type: .featureUsed,
                title: String(localized: "timeline.event.featureused \(entry.feature.label)"),
                detail: "\(entry.count)x",
                icon: entry.feature.icon,
                color: "gray",
                module: .analytics
            ))
        }

        return events
    }
}
