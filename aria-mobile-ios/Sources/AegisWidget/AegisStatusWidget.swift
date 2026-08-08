import WidgetKit
import SwiftUI

// MARK: - Timeline Entry

public struct AegisStatusEntry: TimelineEntry {
    public let date: Date
    public let status: WidgetSystemStatus
    public let stats: WidgetQuickStats

    public init(date: Date = Date(), status: WidgetSystemStatus = WidgetSystemStatus(), stats: WidgetQuickStats = WidgetQuickStats()) {
        self.date = date
        self.status = status
        self.stats = stats
    }
}

// MARK: - Timeline Provider

public struct AegisStatusProvider: TimelineProvider {
    public func placeholder(in context: Context) -> AegisStatusEntry {
        AegisStatusEntry()
    }

    public func getSnapshot(in context: Context, completion: @escaping @Sendable (AegisStatusEntry) -> Void) {
        let entry = AegisStatusEntry(
            status: WidgetDataStore.loadSystemStatus(),
            stats: WidgetDataStore.loadQuickStats()
        )
        completion(entry)
    }

    public func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<AegisStatusEntry>) -> Void) {
        let entry = AegisStatusEntry(
            status: WidgetDataStore.loadSystemStatus(),
            stats: WidgetDataStore.loadQuickStats()
        )

        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

// MARK: - Widget Entry View

public struct AegisStatusEntryView: View {
    let entry: AegisStatusEntry
    @Environment(\.widgetFamily) var family

    public init(entry: AegisStatusEntry) {
        self.entry = entry
    }

    public var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        case .systemLarge:
            largeView
        default:
            smallView
        }
    }

    // MARK: - Small Widget

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Image(systemName: "shield.checkered")
                    .foregroundStyle(statusColor)
                Spacer()
                Text("AEGIS")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Text(entry.status.statusLabel)
                .font(.headline)
                .foregroundStyle(statusColor)

            Spacer()

            HStack {
                StatItem(value: "\(entry.stats.totalHosts)", label: String(localized: "widget.hosts"))
                Spacer()
                StatItem(value: "\(entry.stats.totalAlerts)", label: String(localized: "widget.alerts"))
            }
        }
        .padding()
    }

    // MARK: - Medium Widget

    private var mediumView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "shield.checkered")
                    .foregroundStyle(statusColor)
                Text("AEGIS Mobile")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                Text(entry.status.statusLabel)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(statusColor.opacity(0.15))
                    .clipShape(Capsule())
            }

            Divider()

            HStack(spacing: 12) {
                StatBox(value: "\(entry.status.importCount)", label: String(localized: "widget.imports"), icon: "tray.and.arrow.down")
                StatBox(value: "\(entry.status.messageCount)", label: String(localized: "widget.messages"), icon: "bubble.left")
                StatBox(value: "\(entry.status.eventCount)", label: String(localized: "widget.events"), icon: "cable.connector")
                StatBox(value: "\(entry.stats.fortifiedNodes)", label: String(localized: "widget.fortified"), icon: "sparkles")
            }

            if entry.stats.openCirclebacks > 0 {
                HStack {
                    Image(systemName: "arrow.clockwise")
                        .font(.caption2)
                    Text("\(entry.stats.openCirclebacks) \(String(localized: "widget.open"))")
                        .font(.caption2)
                }
                .foregroundStyle(.orange)
            }
        }
        .padding()
    }

    // MARK: - Large Widget

    private var largeView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "shield.checkered")
                    .foregroundStyle(statusColor)
                    .font(.title3)
                Text("AEGIS Mobile")
                    .font(.headline)
                Spacer()
                Text(entry.status.statusLabel)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(statusColor.opacity(0.15))
                    .clipShape(Capsule())
            }

            Divider()

            Text(String(localized: "widget.systemstatus"))
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                StatBox(value: "\(entry.status.importCount)", label: String(localized: "widget.imports"), icon: "tray.and.arrow.down")
                StatBox(value: "\(entry.status.messageCount)", label: String(localized: "widget.messages"), icon: "bubble.left")
                StatBox(value: "\(entry.status.eventCount)", label: String(localized: "widget.events"), icon: "cable.connector")
            }

            HStack(spacing: 12) {
                StatBox(value: "\(entry.stats.totalHosts)", label: String(localized: "widget.hosts"), icon: "desktopcomputer")
                StatBox(value: "\(entry.stats.totalAlerts)", label: String(localized: "widget.alerts"), icon: "exclamationmark.triangle")
                StatBox(value: "\(entry.stats.fortifiedNodes)", label: String(localized: "widget.fortified"), icon: "sparkles")
            }

            Divider()

            HStack {
                Text(String(localized: "widget.avgstrength"))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(String(format: "%.1f", entry.stats.avgStrength))
                    .font(.caption)
                    .fontWeight(.medium)
            }

            if entry.stats.openCirclebacks > 0 {
                HStack {
                    Image(systemName: "arrow.clockwise")
                        .font(.caption2)
                    Text("\(entry.stats.openCirclebacks) \(String(localized: "widget.circlebacks"))")
                        .font(.caption2)
                }
                .foregroundStyle(.orange)
            }

            Spacer()
        }
        .padding()
    }

    // MARK: - Helpers

    private var statusColor: Color {
        switch entry.status.statusColor {
        case "red": return .red
        case "yellow": return .yellow
        default: return .green
        }
    }
}

// MARK: - Stat Components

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

private struct StatBox: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Widget Configuration

public struct AegisStatusWidget: Widget {
    let kind: String = "AegisStatusWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AegisStatusProvider()) { entry in
            AegisStatusEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName(String(localized: "widget.displayname"))
        .description(String(localized: "widget.description"))
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
