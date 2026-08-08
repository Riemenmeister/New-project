import SwiftUI

public struct UnifiedDashboardView: View {
    @Environment(AegisImportStore.self) private var importStore
    @Environment(AriaChatStore.self) private var chatStore
    @Environment(InterfaceShutdownStore.self) private var interfaceStore
    @Environment(AriaCoreStore.self) private var coreStore
    @Environment(NodeRPGStore.self) private var rpgStore
    @Environment(TaskStore.self) private var taskStore
    @Environment(AnalyticsManager.self) private var analyticsManager
    @Environment(GamificationManager.self) private var gamificationManager
    @Environment(TimelineStore.self) private var timelineStore
    @Environment(JournalStore.self) private var journalStore
    @Environment(DashboardConfig.self) private var config

    @State private var systemStatus: SystemStatus = .analyzing

    public init() {}

    public var body: some View {
        List {
            Section(String(localized: "dashboard.unified.systemstatus")) {
                SystemStatusHeader(status: systemStatus)
                HStack {
                    StatTile(label: String(localized: "dashboard.unified.modules"), value: "\(moduleCount)/\(DashboardWidgetID.allCases.count)")
                    StatTile(label: String(localized: "dashboard.unified.data"), value: dataStatus)
                    StatTile(label: String(localized: "dashboard.unified.protect"), value: systemStatus == .protected ? String(localized: "dashboard.unified.active") : "—",
                             color: systemStatus == .protected ? .green : .secondary)
                }
            }

            ForEach(config.visibleWidgets) { widget in
                Section(String(localized: widget.id.label)) {
                    widgetContent(for: widget.id)
                }
            }
        }
        .navigationTitle(String(localized: "dashboard.unified.title"))
        .refreshable {
            await refreshStatus()
        }
        .task {
            await refreshStatus()
        }
    }

    @ViewBuilder
    private func widgetContent(for id: DashboardWidgetID) -> some View {
        switch id {
        case .safety:
            SafetyOverviewCard(coreStore: coreStore)
        case .imports:
            ImportOverviewCard(store: importStore)
        case .chat:
            ChatOverviewCard(store: chatStore)
        case .interfaces:
            InterfaceOverviewCard(store: interfaceStore, coreStore: coreStore)
        case .core:
            AriaCoreOverviewCard(coreStore: coreStore)
        case .training:
            TrainingOverviewCard(store: rpgStore)
        case .tasks:
            TaskOverviewCard(store: taskStore)
        case .insights:
            InsightsOverviewCard(analytics: analyticsManager, taskStore: taskStore, gamification: gamificationManager)
        case .timeline:
            TimelineOverviewCard(store: timelineStore)
        case .journal:
            JournalOverviewCard(store: journalStore)
        case .summary:
            SystemSummaryCard(
                importStore: importStore,
                chatStore: chatStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore,
                taskStore: taskStore,
                journalStore: journalStore,
                analyticsManager: analyticsManager
            )
        }
    }

    private var moduleCount: Int {
        var count = 0
        if !importStore.bundles.isEmpty { count += 1 }
        if !chatStore.messages.isEmpty { count += 1 }
        if !interfaceStore.entries.isEmpty { count += 1 }
        if coreStore.interfaceEreignisse.isEmpty == false { count += 1 }
        if coreStore.lastAutonomyResult != nil { count += 1 }
        if coreStore.lastHyperempathyResult != nil { count += 1 }
        if rpgStore.totalTrainingActions > 0 { count += 1 }
        if !taskStore.items.isEmpty { count += 1 }
        if analyticsManager.totalSessions > 0 { count += 1 }
        if timelineStore.isPopulated { count += 1 }
        if !journalStore.entries.isEmpty { count += 1 }
        count += 1
        return count
    }

    private var dataStatus: String {
        let total = importStore.totalHosts + chatStore.messages.count + interfaceStore.entries.count + taskStore.items.count
        if total > 999 { return "\(total / 1000)k" }
        return "\(total)"
    }

    @MainActor
    private func refreshStatus() async {
        systemStatus = .analyzing
        try? await Task.sleep(for: .milliseconds(300))
        systemStatus = evaluateStatus()
    }

    private func evaluateStatus() -> SystemStatus {
        let autonomyOK = coreStore.lastAutonomyResult?.entscheidung != .blockieren
        let hasData = !importStore.bundles.isEmpty || !chatStore.messages.isEmpty
        if autonomyOK && hasData {
            return .protected
        } else if autonomyOK {
            return .ready
        } else {
            return .attention
        }
    }
}

// MARK: - System Status

private enum SystemStatus {
    case analyzing
    case protected
    case ready
    case attention
}

private struct SystemStatusHeader: View {
    let status: SystemStatus

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Circle()
                .fill(statusColor)
                .frame(width: 12, height: 12)
                .overlay {
                    if status == .analyzing {
                        Circle()
                            .stroke(statusColor, lineWidth: 2)
                            .opacity(0.5)
                    }
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(statusTitle)
                    .font(.headline)
                Text(statusDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(statusTitle). \(statusDescription)")
    }

    private var statusColor: Color {
        switch status {
        case .analyzing: return .gray
        case .protected: return .green
        case .ready: return .blue
        case .attention: return .orange
        }
    }

    private var statusTitle: String {
        switch status {
        case .analyzing: return String(localized: "dashboard.unified.analyzing")
        case .protected: return String(localized: "dashboard.unified.protected")
        case .ready: return String(localized: "dashboard.unified.ready")
        case .attention: return String(localized: "dashboard.unified.attention")
        }
    }

    private var statusDescription: String {
        switch status {
        case .analyzing: return String(localized: "dashboard.unified.analyzing.desc")
        case .protected: return String(localized: "dashboard.unified.protected.desc")
        case .ready: return String(localized: "dashboard.unified.ready.desc")
        case .attention: return String(localized: "dashboard.unified.attention.desc")
        }
    }
}

// MARK: - Safety Overview

private struct SafetyOverviewCard: View {
    let coreStore: AriaCoreStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let result = coreStore.lastAutonomyResult {
                LabeledContent(String(localized: "dashboard.unified.decision"), value: result.entscheidung.rawValue)
                LabeledContent(String(localized: "dashboard.unified.rule"), value: result.regel)
                if let grund = result.grund {
                    LabeledContent(String(localized: "dashboard.unified.reason"), value: grund)
                }
            } else {
                Text(String(localized: "dashboard.unified.noprecheck"))
                    .foregroundStyle(.secondary)
                    .font(.footnote)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Import Overview

private struct ImportOverviewCard: View {
    let store: AegisImportStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "dashboard.unified.bundles"), value: "\(store.bundles.count)")
                StatTile(label: String(localized: "dashboard.unified.hosts"), value: "\(store.totalHosts)")
                StatTile(label: String(localized: "dashboard.unified.alerts"), value: "\(store.totalAlerts)")
            }
            if let last = store.bundles.last {
                Text("\(String(localized: "dashboard.unified.lastimport"))\(last.sourceName)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text(String(localized: "dashboard.unified.noimports"))
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Chat Overview

private struct ChatOverviewCard: View {
    let store: AriaChatStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "dashboard.unified.messages"), value: "\(store.messages.count)")
                StatTile(label: String(localized: "dashboard.unified.questions"), value: "\(store.analytics.totalQuestions)")
                StatTile(label: String(localized: "dashboard.unified.photos"), value: "\(store.analytics.imageMessages)")
            }
            if let last = store.messages.last {
                Text("\(String(localized: "dashboard.unified.lastmessage"))\(last.text.prefix(40))...")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Interface Overview

private struct InterfaceOverviewCard: View {
    let store: InterfaceShutdownStore
    let coreStore: AriaCoreStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "dashboard.unified.entries"), value: "\(store.entries.count)")
                StatTile(label: String(localized: "dashboard.unified.events"), value: "\(coreStore.interfaceEreignisse.count)")
            }
            if let analyse = coreStore.lastInterfaceAnalyse {
                Text("\(String(localized: "dashboard.unified.lastanalysis"))\(analyse.ereignisse) \(String(localized: "dashboard.unified.events"))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Aria Core Overview

private struct AriaCoreOverviewCard: View {
    let coreStore: AriaCoreStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "dashboard.unified.resonance"), value: coreStore.selectedResonanzStufe.rawValue)
                StatTile(label: String(localized: "dashboard.unified.polarity"), value: coreStore.lastHyperempathyResult?.polaritaet.rawValue ?? "—")
            }
            if let interaction = coreStore.lastInteractionResult {
                StatTile(label: String(localized: "dashboard.unified.mode"), value: interaction.modus.rawValue)
            }
            if let presence = coreStore.lastPresenceResult {
                StatTile(label: String(localized: "dashboard.unified.presence"), value: presence.ton.rawValue)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Training Overview

private struct TrainingOverviewCard: View {
    let store: NodeRPGStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "dashboard.unified.actions"), value: "\(store.totalTrainingActions)")
                StatTile(label: String(localized: "dashboard.unified.energy"), value: "\(store.energy)")
                StatTile(label: String(localized: "dashboard.unified.insight"), value: "\(store.insight)")
            }
            HStack {
                StatTile(label: String(localized: "dashboard.unified.progress"), value: "\(store.fortifiedCount)/64")
                StatTile(label: String(localized: "dashboard.unified.avgstrength"), value: String(format: "%.1f", store.averageStrength))
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Task Overview

private struct TaskOverviewCard: View {
    let store: TaskStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "dashboard.unified.tasks"), value: "\(store.stats.total)")
                StatTile(label: String(localized: "dashboard.unified.pending"), value: "\(store.stats.pending)")
                StatTile(label: String(localized: "dashboard.unified.overdue"), value: "\(store.stats.overdue)",
                         color: store.stats.overdue > 0 ? .red : .secondary)
            }
            HStack {
                StatTile(label: String(localized: "dashboard.unified.completion"), value: String(format: "%.0f%%", store.stats.completionRate * 100))
                StatTile(label: String(localized: "dashboard.unified.duetoday"), value: "\(store.stats.dueToday)",
                         color: store.stats.dueToday > 0 ? .orange : .secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Insights Overview

private struct InsightsOverviewCard: View {
    let analytics: AnalyticsManager
    let taskStore: TaskStore
    let gamification: GamificationManager

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "dashboard.unified.sessions"), value: "\(analytics.totalSessions)")
                StatTile(label: String(localized: "dashboard.unified.level"), value: "\(gamification.userProfile.level)")
                StatTile(label: String(localized: "dashboard.unified.streak"), value: "\(gamification.streakDays)d")
            }
            HStack {
                StatTile(label: String(localized: "dashboard.unified.features"), value: "\(analytics.totalFeatureUses)")
                StatTile(label: String(localized: "dashboard.unified.badges"), value: "\(gamification.unlockedBadgeCount)")
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Timeline Overview

private struct TimelineOverviewCard: View {
    let store: TimelineStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "dashboard.unified.events"), value: "\(store.stats.totalEvents)")
                StatTile(label: String(localized: "dashboard.unified.today"), value: "\(store.stats.eventsToday)")
                StatTile(label: String(localized: "dashboard.unified.week"), value: "\(store.stats.eventsThisWeek)")
            }
            if let module = store.stats.mostActiveModule {
                HStack {
                    Image(systemName: module.icon)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(String(localized: "dashboard.unified.mostactive"))\(module.label)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Journal Overview

private struct JournalOverviewCard: View {
    let store: JournalStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "dashboard.unified.entries"), value: "\(store.stats.totalEntries)")
                StatTile(label: String(localized: "dashboard.unified.week"), value: "\(store.stats.entriesThisWeek)")
                StatTile(label: String(localized: "dashboard.unified.streak"), value: "\(store.stats.streakDays)d")
            }
            HStack {
                StatTile(label: String(localized: "dashboard.unified.avgwords"), value: "\(Int(store.stats.avgWordsPerEntry))")
                StatTile(label: String(localized: "dashboard.unified.favorites"), value: "\(store.stats.favoriteCount)")
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - System Summary

private struct SystemSummaryCard: View {
    let importStore: AegisImportStore
    let chatStore: AriaChatStore
    let interfaceStore: InterfaceShutdownStore
    let coreStore: AriaCoreStore
    let rpgStore: NodeRPGStore
    let taskStore: TaskStore
    let journalStore: JournalStore
    let analyticsManager: AnalyticsManager

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "dashboard.unified.totaldata"), value: "\(totalEntries)")
                StatTile(label: String(localized: "dashboard.unified.activemodules"), value: "\(activeModules)/\(DashboardWidgetID.allCases.count)")
            }
            HStack {
                StatTile(label: String(localized: "dashboard.unified.storage"), value: isPersisted ? "OK" : "—",
                         color: isPersisted ? .green : .secondary)
                StatTile(label: String(localized: "dashboard.unified.protect"), value: protectionStatus)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var totalEntries: Int {
        importStore.totalHosts + chatStore.messages.count + interfaceStore.entries.count + coreStore.interfaceEreignisse.count + rpgStore.totalTrainingActions + taskStore.items.count + journalStore.entries.count
    }

    private var activeModules: Int {
        var count = 0
        if !importStore.bundles.isEmpty { count += 1 }
        if !chatStore.messages.isEmpty { count += 1 }
        if !interfaceStore.entries.isEmpty { count += 1 }
        if !coreStore.interfaceEreignisse.isEmpty { count += 1 }
        if coreStore.lastAutonomyResult != nil { count += 1 }
        if coreStore.lastHyperempathyResult != nil { count += 1 }
        if rpgStore.totalTrainingActions > 0 { count += 1 }
        if !taskStore.items.isEmpty { count += 1 }
        if analyticsManager.totalSessions > 0 { count += 1 }
        count += 1
        return count
    }

    private var isPersisted: Bool {
        importStore.isPersisted || coreStore.isPersisted || interfaceStore.isPersisted
    }

    private var protectionStatus: String {
        coreStore.lastAutonomyResult?.entscheidung.rawValue ?? "—"
    }
}
