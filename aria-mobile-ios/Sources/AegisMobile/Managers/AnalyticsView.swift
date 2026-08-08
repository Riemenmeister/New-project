import SwiftUI

public struct AnalyticsView: View {
    @Environment(AegisImportStore.self) private var importStore
    @Environment(AriaChatStore.self) private var chatStore
    @Environment(InterfaceShutdownStore.self) private var interfaceStore
    @Environment(AriaCoreStore.self) private var coreStore
    @Environment(NodeRPGStore.self) private var rpgStore

    @State private var analyticsManager = AnalyticsManager()
    @State private var storageAnalyzer = StorageAnalyzer()

    public init() {}

    public var body: some View {
        List {
            // MARK: - Session Info
            Section(String(localized: "analytics.section.session")) {
                LabeledContent(String(localized: "analytics.session.duration"), value: analyticsManager.formattedSessionDuration)
                LabeledContent(String(localized: "analytics.session.total"), value: "\(analyticsManager.totalSessions)")
                LabeledContent(String(localized: "analytics.session.launches"), value: "\(analyticsManager.appLaunchCount)")
                if let lastLaunch = analyticsManager.lastLaunchDate {
                    LabeledContent(String(localized: "analytics.session.lastlaunch"), value: lastLaunch.formatted(.relative(presentation: .named)))
                }
            }

            // MARK: - Weekly Activity
            Section(String(localized: "analytics.section.weekly")) {
                ActivityRow(icon: "magnifyingglass", label: String(localized: "analytics.weekly.searches"), value: analyticsManager.weeklySearches, color: .blue)
                ActivityRow(icon: "square.and.arrow.up", label: String(localized: "analytics.weekly.exports"), value: analyticsManager.weeklyExports, color: .green)
                ActivityRow(icon: "tray.and.arrow.down", label: String(localized: "analytics.weekly.imports"), value: analyticsManager.weeklyImports, color: .orange)
                ActivityRow(icon: "sparkles", label: String(localized: "analytics.weekly.trainings"), value: analyticsManager.weeklyTrainings, color: .purple)
                ActivityRow(icon: "bubble.left.and.bubble.right", label: String(localized: "analytics.weekly.chats"), value: analyticsManager.weeklyChats, color: .teal)
            }

            // MARK: - Feature Usage
            Section(String(localized: "analytics.section.features")) {
                if analyticsManager.featureUsage.isEmpty {
                    Text(String(localized: "analytics.features.empty"))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(sortedFeatureUsage) { entry in
                        HStack {
                            Image(systemName: entry.feature.icon)
                                .foregroundStyle(.secondary)
                                .frame(width: 24)
                            Text(entry.feature.label)
                            Spacer()
                            Text("\(entry.count)x")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            // MARK: - Storage Breakdown
            Section(String(localized: "analytics.section.storage")) {
                Button {
                    storageAnalyzer.analyze(
                        importStore: importStore,
                        chatStore: chatStore,
                        interfaceStore: interfaceStore,
                        coreStore: coreStore,
                        rpgStore: rpgStore
                    )
                } label: {
                    HStack {
                        Label(String(localized: "analytics.storage.analyze"), systemImage: "InternalDrive")
                        Spacer()
                        if storageAnalyzer.lastAnalysisDate != nil {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        }
                    }
                }

                if !storageAnalyzer.moduleStorage.isEmpty {
                    LabeledContent(String(localized: "analytics.storage.total"), value: storageAnalyzer.formattedSize(storageAnalyzer.totalStorageBytes))

                    ForEach(storageAnalyzer.moduleStorage) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(entry.module.label)
                                    .font(.headline)
                                Spacer()
                                Text(storageAnalyzer.formattedSize(entry.byteSize))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            if entry.itemCount > 0 {
                                Text("\(entry.itemCount) \(entry.itemLabel)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(Color.secondary.opacity(0.1))
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(Color(entry.module.color))
                                        .frame(width: geo.size.width * storageAnalyzer.percentage(of: entry) / 100)
                                }
                            }
                            .frame(height: 4)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }

            // MARK: - Data Summary
            Section(String(localized: "analytics.section.summary")) {
                SummaryRow(label: String(localized: "analytics.summary.messages"), value: "\(chatStore.messages.count)")
                SummaryRow(label: String(localized: "analytics.summary.hosts"), value: "\(importStore.totalHosts)")
                SummaryRow(label: String(localized: "analytics.summary.alerts"), value: "\(importStore.totalAlerts)")
                SummaryRow(label: String(localized: "analytics.summary.interfaces"), value: "\(interfaceStore.entries.count)")
                SummaryRow(label: String(localized: "analytics.summary.coreevents"), value: "\(coreStore.interfaceEreignisse.count)")
                SummaryRow(label: String(localized: "analytics.summary.nodes"), value: "\(rpgStore.nodes.count)")
                SummaryRow(label: String(localized: "analytics.summary.fortified"), value: "\(rpgStore.fortifiedCount)")
            }
        }
        .navigationTitle(String(localized: "analytics.title"))
        .accessibilityElement(children: .contain)
    }

    private var sortedFeatureUsage: [FeatureUsageEntry] {
        analyticsManager.featureUsage.sorted { $0.count > $1.count }
    }
}

// MARK: - Activity Row

private struct ActivityRow: View {
    let icon: String
    let label: String
    let value: Int
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            Text(label)
            Spacer()
            Text("\(value)")
                .font(.headline)
                .foregroundStyle(color)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Summary Row

private struct SummaryRow: View {
    let label: String
    let value: String

    var body: some View {
        LabeledContent(label, value: value)
    }
}
