import WidgetKit
import SwiftUI

// MARK: - Shield Status Widget (Lock Screen Circular)

public struct ShieldStatusWidget: Widget {
    let kind: String = "ShieldStatusWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AegisStatusProvider()) { entry in
            ShieldStatusEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName(String(localized: "widget.shield.name"))
        .description(String(localized: "widget.shield.description"))
        .supportedFamilies([.accessoryCircular])
    }
}

public struct ShieldStatusEntryView: View {
    let entry: AegisStatusEntry
    @Environment(\.widgetFamily) var family

    public init(entry: AegisStatusEntry) {
        self.entry = entry
    }

    public var body: some View {
        switch family {
        case .accessoryCircular:
            circularView
        default:
            circularView
        }
    }

    private var circularView: some View {
        ZStack {
            AccessoryWidgetBackground()
            progressRing
            Image(systemName: "shield.checkered")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(statusColor)
        }
    }

    private var progressRing: some View {
        let total = max(entry.stats.totalHosts + entry.stats.fortifiedNodes, 1)
        let progress = Double(entry.stats.fortifiedNodes) / Double(total)
        return Gauge(value: progress, in: 0...1) {}
            .gaugeStyle(.accessoryCircular)
            .tint(statusColor.gradient)
    }

    private var statusColor: Color {
        switch entry.status.statusColor {
        case "red": return .red
        case "yellow": return .yellow
        default: return .green
        }
    }
}

// MARK: - Aegis Inline Widget (Lock Screen)

public struct AegisInlineWidget: Widget {
    let kind: String = "AegisInlineWidget"

    public init() {}

    public var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AegisStatusProvider()) { entry in
            AegisInlineEntryView(entry: entry)
        }
        .configurationDisplayName(String(localized: "widget.inline.name"))
        .description(String(localized: "widget.inline.description"))
        .supportedFamilies([.accessoryInline])
    }
}

public struct AegisInlineEntryView: View {
    let entry: AegisStatusEntry

    public init(entry: AegisStatusEntry) {
        self.entry = entry
    }

    public var body: some View {
        Label(statusText, systemImage: "shield.checkered")
    }

    private var statusText: String {
        if entry.status.hasActiveSafety {
            return String(localized: "widget.lockscreen.active")
        }
        if entry.status.importCount == 0 && entry.status.messageCount == 0 {
            return String(localized: "widget.lockscreen.ready")
        }
        return "AEGIS — \(entry.stats.totalHosts) Hosts, \(entry.status.importCount) Imports"
    }
}
