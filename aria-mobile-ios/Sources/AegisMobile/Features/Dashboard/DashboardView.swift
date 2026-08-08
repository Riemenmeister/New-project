import SwiftUI

public struct DashboardView: View {
    @Environment(AegisImportStore.self) private var store

    public init() {}

    public var body: some View {
        List {
            SafetyBanner(source: store.sourceStatus)

            if !store.bundles.isEmpty {
                SummaryHeader(store: store)
            }

            Section(String(localized: "dashboard.section.hosts")) {
                if store.latestHosts.isEmpty {
                    ContentUnavailableView(
                        String(localized: "dashboard.nohosts"),
                        systemImage: "tray",
                        description: Text(String(localized: "dashboard.nohosts.description"))
                    )
                } else {
                    ForEach(store.latestHosts) { host in
                        NavigationLink(value: host) {
                            HostCard(host: host, baseline: baseline(for: host))
                        }
                    }
                }
            }

            Section(String(localized: "dashboard.section.predictive")) {
                if store.latestPredictiveAlerts.isEmpty {
                    Text(String(localized: "dashboard.noalerts"))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(store.latestPredictiveAlerts) { alert in
                        PredictiveAlertRow(alert: alert)
                    }
                }
            }
        }
        .navigationTitle(String(localized: "dashboard.title"))
        .navigationDestination(for: HostSnapshot.self) { host in
            HostDetailView(host: host, baseline: baseline(for: host))
        }
    }

    private func baseline(for host: HostSnapshot) -> BaselineSnapshot? {
        store.latestBaselines.first { $0.hostname == host.hostname }
    }
}

private struct SummaryHeader: View {
    let store: AegisImportStore

    var body: some View {
        Section(String(localized: "dashboard.summary")) {
            HStack {
                StatTile(label: String(localized: "settings.imports"), value: "\(store.bundles.count)")
                StatTile(label: String(localized: "dashboard.section.hosts"), value: "\(store.totalHosts)")
                StatTile(label: String(localized: "dashboard.alerts"), value: "\(store.totalAlerts)")
            }
            if let lastImport = store.bundles.last {
                Text("\(String(localized: "dashboard.lastimport"))\(lastImport.sourceName)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct SafetyBanner: View {
    let source: AegisSource

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: source == .unclear ? "questionmark.shield" : "checkmark.shield")
                .foregroundStyle(source == .unclear ? .gray : .green)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(String(localized: "dashboard.passive"))
                    .font(.headline)
                Text("\(String(localized: "dashboard.source"))\(source.rawValue). \(String(localized: "dashboard.passive.description"))")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
    }
}

private struct HostCard: View {
    let host: HostSnapshot
    let baseline: BaselineSnapshot?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(host.hostname)
                    .font(.headline)
                Spacer()
                Text(host.severity.label)
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(host.severity.color.opacity(0.18), in: Capsule())
            }

            HStack {
                StatTile(label: String(localized: "dashboard.score"), value: "\(host.score)")
                StatTile(label: String(localized: "dashboard.errors"), value: "\(host.errors)", color: host.errors > 0 ? .red : .primary)
                StatTile(label: String(localized: "dashboard.warnings"), value: "\(host.warnings)", color: host.warnings > 0 ? .orange : .primary)
            }

            Text(baseline.map { "Baseline: \($0.avgScore, specifier: "%.1f") / Runs: \($0.runsCount)" } ?? String(localized: "dashboard.baseline.unclear"))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(host.hostname), \(host.severity.label), Score \(host.score)")
    }
}

private struct PredictiveAlertRow: View {
    let alert: PredictiveAlert

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(alert.hostname)
                    .font(.headline)
                Spacer()
                Text(alert.severity.label)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(alert.severity.color)
            }
            Text(alert.message)
                .font(.footnote)
                .foregroundStyle(.secondary)
            if !alert.flags.isEmpty {
                HStack {
                    ForEach(alert.flags, id: \.self) { flag in
                        Text(flag)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(.orange.opacity(0.15), in: Capsule())
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(alert.hostname), \(alert.severity.label), \(alert.message)")
    }
}

private struct HostDetailView: View {
    let host: HostSnapshot
    let baseline: BaselineSnapshot?

    var body: some View {
        List {
            Section(String(localized: "dashboard.currentrun")) {
                LabeledContent(String(localized: "dashboard.score"), value: "\(host.score)")
                LabeledContent(String(localized: "dashboard.errors"), value: "\(host.errors)")
                LabeledContent(String(localized: "dashboard.warningsfull"), value: "\(host.warnings)")
                LabeledContent(String(localized: "dashboard.duration"), value: "\(host.durationMs) ms")
                LabeledContent(String(localized: "dashboard.severity"), value: host.severity.label)
                LabeledContent(String(localized: "dashboard.time"), value: host.timestamp)
            }

            Section(String(localized: "dashboard.baseline")) {
                if let baseline {
                    LabeledContent(String(localized: "dashboard.ready"), value: baseline.ready ? String(localized: "dashboard.yes") : String(localized: "dashboard.learning"))
                    LabeledContent(String(localized: "dashboard.runs"), value: "\(baseline.runsCount)")
                    LabeledContent(String(localized: "dashboard.scoreavg"), value: String(format: "%.1f", baseline.avgScore))
                    LabeledContent(String(localized: "dashboard.scorestd"), value: String(format: "%.1f", baseline.stdScore))
                    LabeledContent(String(localized: "dashboard.errorsavg"), value: String(format: "%.1f", baseline.avgErrors))
                    LabeledContent(String(localized: "dashboard.warningsavg"), value: String(format: "%.1f", baseline.avgWarnings))
                } else {
                    Text(String(localized: "dashboard.nobaseline"))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(host.hostname)
    }
}
