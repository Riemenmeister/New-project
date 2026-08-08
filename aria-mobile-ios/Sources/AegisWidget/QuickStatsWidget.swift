import WidgetKit
import SwiftUI
import AppIntents

// MARK: - Quick Stats Widget (Small)

public struct QuickStatsWidget: Widget {
    let kind: String = "QuickStatsWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AegisStatusProvider()) { entry in
            QuickStatsEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName(String(localized: "widget.quickstats.name"))
        .description(String(localized: "widget.quickstats.description"))
        .supportedFamilies([.systemSmall, .accessoryRectangular])
    }
}

// MARK: - Interactive Quick Stats Widget

public struct InteractiveQuickStatsWidget: Widget {
    let kind: String = "InteractiveQuickStatsWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AegisStatusProvider()) { entry in
            InteractiveQuickStatsEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName(String(localized: "widget.interactive.name"))
        .description(String(localized: "widget.interactive.description"))
        .supportedFamilies([.systemMedium])
    }
}

public struct InteractiveQuickStatsEntryView: View {
    let entry: AegisStatusEntry

    public init(entry: AegisStatusEntry) {
        self.entry = entry
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "shield.checkered")
                    .font(.title3)
                    .foregroundStyle(.blue)
                Text("AEGIS Quick Actions")
                    .font(.caption)
                    .fontWeight(.semibold)
                Spacer()
            }

            HStack(spacing: 8) {
                WidgetActionButton(
                    title: String(localized: "widget.quickactions.dashboard"),
                    icon: "gauge.with.dots.needle.50percent",
                    intent: WidgetOpenDashboardIntent()
                )
                WidgetActionButton(
                    title: String(localized: "widget.quickactions.task"),
                    icon: "checkmark.circle",
                    intent: WidgetToggleTaskIntent()
                )
                WidgetActionButton(
                    title: String(localized: "widget.quickactions.export"),
                    icon: "square.and.arrow.up",
                    intent: WidgetQuickExportIntent(format: .csv)
                )
            }

            HStack(spacing: 12) {
                StatItem(value: "\(entry.stats.totalHosts)", label: String(localized: "widget.hosts"))
                StatItem(value: "\(entry.stats.fortifiedNodes)", label: String(localized: "widget.fortified"))
                StatItem(value: "\(entry.status.messageCount)", label: String(localized: "widget.messages"))
            }
        }
        .padding()
    }
}

// MARK: - Widget Action Button

private struct WidgetActionButton<AppIntentType: AppIntent>: View {
    let title: String
    let icon: String
    let intent: AppIntentType

    var body: some View {
        Button(intent: intent) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.caption2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Stat Item (reused)

private struct StatItem: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }
}

public struct QuickStatsEntryView: View {
    let entry: AegisStatusEntry
    @Environment(\.widgetFamily) var family

    public init(entry: AegisStatusEntry) {
        self.entry = entry
    }

    public var body: some View {
        if family == .accessoryRectangular {
            accessoryView
        } else {
            smallView
        }
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "shield.checkered")
                    .font(.title3)
                    .foregroundStyle(.blue)
                Spacer()
            }

            Text(String(localized: "widget.quickstats.title"))
                .font(.caption)
                .foregroundStyle(.secondary)

            Spacer()

            HStack(spacing: 8) {
                QuickStatItem(value: "\(entry.stats.totalHosts)", icon: "desktopcomputer")
                QuickStatItem(value: "\(entry.stats.fortifiedNodes)", icon: "sparkles")
                QuickStatItem(value: "\(entry.status.messageCount)", icon: "bubble.left")
            }
        }
        .padding()
    }

    private var accessoryView: some View {
        HStack(spacing: 4) {
            Image(systemName: "shield.checkered")
                .font(.caption2)
            Text("\(entry.stats.totalHosts)")
                .font(.caption2)
                .fontWeight(.bold)
            Text("/")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text("\(entry.stats.fortifiedNodes)")
                .font(.caption2)
                .fontWeight(.bold)
        }
    }
}

private struct QuickStatItem: View {
    let value: String
    let icon: String

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: icon)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
        }
        .frame(maxWidth: .infinity)
    }
}
