import SwiftUI

public struct TimelineView: View {
    @Environment(TimelineStore.self) private var timelineStore
    @Environment(AegisImportStore.self) private var importStore
    @Environment(AriaChatStore.self) private var chatStore
    @Environment(TaskStore.self) private var taskStore
    @Environment(GamificationManager.self) private var gamification
    @Environment(TagManager.self) private var tagManager
    @Environment(AnalyticsManager.self) private var analytics

    @State private var showingFilter = false

    public init() {}

    public var body: some View {
        List {
            statsSection

            if timelineStore.groupedEvents.isEmpty {
                emptySection
            } else {
                ForEach(timelineStore.groupedEvents) { group in
                    Section(group.dateLabel) {
                        ForEach(group.events) { event in
                            TimelineEventRow(event: event)
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "timeline.title"))
        .searchable(text: $timelineStore.searchText, prompt: String(localized: "timeline.search.prompt"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingFilter = true
                } label: {
                    Image(systemName: timelineStore.filter.isActive ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        .accessibilityLabel(String(localized: "timeline.filter"))
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    refresh()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .accessibilityLabel(String(localized: "timeline.refresh"))
                }
            }
        }
        .sheet(isPresented: $showingFilter) {
            TimelineFilterSheet(filter: $timelineStore.filter)
        }
        .task {
            refresh()
        }
        .refreshable {
            refresh()
        }
    }

    // MARK: - Stats

    private var statsSection: some View {
        Section(String(localized: "timeline.stats")) {
            HStack {
                StatTile(label: String(localized: "timeline.stats.total"), value: "\(timelineStore.stats.totalEvents)")
                StatTile(label: String(localized: "timeline.stats.today"), value: "\(timelineStore.stats.eventsToday)")
                StatTile(label: String(localized: "timeline.stats.week"), value: "\(timelineStore.stats.eventsThisWeek)")
            }
            HStack {
                StatTile(label: String(localized: "timeline.stats.days"), value: "\(timelineStore.stats.uniqueDays)")
                if let module = timelineStore.stats.mostActiveModule {
                    StatTile(label: String(localized: "timeline.stats.active"), value: module.label)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Empty

    private var emptySection: some View {
        Section {
            VStack(spacing: 12) {
                Image(systemName: "clock.badge.questionmark")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                Text(String(localized: "timeline.empty"))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: - Refresh

    private func refresh() {
        timelineStore.buildEvents(
            importStore: importStore,
            chatStore: chatStore,
            taskStore: taskStore,
            gamification: gamification,
            tagManager: tagManager,
            analytics: analytics
        )
    }
}

// MARK: - Event Row

private struct TimelineEventRow: View {
    let event: TimelineEvent

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Circle()
                .fill(eventColor)
                .frame(width: 10, height: 10)
                .padding(.top, 4)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Image(systemName: event.icon)
                        .font(.caption)
                        .foregroundStyle(eventColor)
                    Text(event.title)
                        .font(.subheadline.weight(.medium))
                        .lineLimit(1)
                }
                if !event.detail.isEmpty {
                    Text(event.detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                HStack(spacing: 4) {
                    Text(event.module.label)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    Text("·")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                    Text(event.timeAgo)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var eventColor: Color {
        switch event.color {
        case "red": .red
        case "orange": .orange
        case "yellow": .yellow
        case "green": .green
        case "blue": .blue
        case "purple": .purple
        case "teal": .teal
        case "pink": .pink
        default: .gray
        }
    }
}

// MARK: - Filter Sheet

private struct TimelineFilterSheet: View {
    @Binding var filter: TimelineFilter
    @Environment(\.dismiss) private var dismiss

    @State private var selectedModules: Set<TimelineModule>
    @State private var selectedTypes: Set<TimelineEventType>

    init(filter: Binding<TimelineFilter>) {
        _filter = filter
        _selectedModules = State(initialValue: filter.wrappedValue.modules ?? Set(TimelineModule.allCases))
        _selectedTypes = State(initialValue: filter.wrappedValue.types ?? Set(TimelineEventType.allCases))
    }

    var body: some View {
        NavigationStack {
            List {
                Section(String(localized: "timeline.filter.modules")) {
                    ForEach(TimelineModule.allCases, id: \.self) { module in
                        Button {
                            toggleModule(module)
                        } label: {
                            HStack {
                                Label(module.label, systemImage: module.icon)
                                Spacer()
                                if selectedModules.contains(module) {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }

                Section(String(localized: "timeline.filter.types")) {
                    ForEach(TimelineEventType.allCases, id: \.self) { type in
                        Button {
                            toggleType(type)
                        } label: {
                            HStack {
                                Text(type.label)
                                Spacer()
                                if selectedTypes.contains(type) {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }
            }
            .navigationTitle(String(localized: "timeline.filter.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "timeline.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "timeline.apply")) {
                        filter.modules = selectedModules == Set(TimelineModule.allCases) ? nil : selectedModules
                        filter.types = selectedTypes == Set(TimelineEventType.allCases) ? nil : selectedTypes
                        dismiss()
                    }
                }
            }
        }
    }

    private func toggleModule(_ module: TimelineModule) {
        if selectedModules.contains(module) {
            selectedModules.remove(module)
        } else {
            selectedModules.insert(module)
        }
    }

    private func toggleType(_ type: TimelineEventType) {
        if selectedTypes.contains(type) {
            selectedTypes.remove(type)
        } else {
            selectedTypes.insert(type)
        }
    }
}
