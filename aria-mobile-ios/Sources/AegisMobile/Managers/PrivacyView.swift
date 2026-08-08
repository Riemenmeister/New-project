import SwiftUI

public struct PrivacyView: View {
    @Environment(PrivacyManager.self) private var privacy
    @Environment(AegisImportStore.self) private var importStore
    @Environment(AriaChatStore.self) private var chatStore
    @Environment(InterfaceShutdownStore.self) private var interfaceStore
    @Environment(AriaCoreStore.self) private var coreStore
    @Environment(NodeRPGStore.self) private var rpgStore
    @State private var showDeleteLog = false
    @State private var deleteType: DeletionType?
    @State private var deleteConfirmation = false

    public init() {}

    public var body: some View {
        List {
            Section(String(localized: "privacy.section.status")) {
                LabeledContent(String(localized: "privacy.lastscan"), value: privacy.lastPrivacyScan.map {
                    $0.formatted(date: .abbreviated, time: .shortened)
                } ?? String(localized: "privacy.lastscan.never"))

                Button(String(localized: "privacy.scan")) {
                    Task { await privacy.checkPermissions() }
                }
                .accessibilityHint(String(localized: "accessibility.privacy.scan.hint"))
            }

            Section(String(localized: "privacy.section.permissions")) {
                ForEach(privacy.permissions) { perm in
                    HStack {
                        Label(perm.description, systemImage: perm.type.icon)
                        Spacer()
                        Image(systemName: perm.granted ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundStyle(perm.granted ? .green : .red)
                            .accessibilityLabel(perm.granted ? String(localized: "common.granted") : String(localized: "common.denied"))
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(perm.description): \(perm.granted ? String(localized: "common.granted") : String(localized: "common.denied"))")
                    .accessibilityHint(perm.usage)
                }
            }

            Section(String(localized: "privacy.section.data")) {
                let summary = privacy.dataSummary(
                    importStore: importStore,
                    chatStore: chatStore,
                    interfaceStore: interfaceStore,
                    coreStore: coreStore,
                    rpgStore: rpgStore
                )

                LabeledContent(String(localized: "privacy.data.messages"), value: "\(summary.totalMessages)")
                LabeledContent(String(localized: "privacy.data.imports"), value: "\(summary.totalImports)")
                LabeledContent(String(localized: "privacy.data.hosts"), value: "\(summary.totalHosts)")
                LabeledContent(String(localized: "privacy.data.interfaces"), value: "\(summary.totalInterfaces)")
                LabeledContent(String(localized: "privacy.data.events"), value: "\(summary.totalCoreEvents)")
                LabeledContent(String(localized: "privacy.data.nodes"), value: "\(summary.totalNodes)")
                LabeledContent(String(localized: "privacy.data.images"), value: "\(summary.imagesInChat)")
                Divider()
                LabeledContent(String(localized: "privacy.data.total"), value: "\(summary.totalDataItems)")
            }

            Section(String(localized: "privacy.section.network")) {
                NetworkRow(label: String(localized: "privacy.network.access"), granted: false)
                NetworkRow(label: String(localized: "privacy.network.background"), granted: false)
                NetworkRow(label: String(localized: "privacy.network.thirdparty"), granted: false)
                NetworkRow(label: String(localized: "privacy.network.advertising"), granted: false)
                NetworkRow(label: String(localized: "privacy.network.analytics"), granted: false)
                NetworkRow(label: String(localized: "privacy.network.selling"), granted: false)
            }

            Section(String(localized: "privacy.section.retention")) {
                ForEach(privacy.dataRetentionPolicies) { policy in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(policy.dataType)
                            .font(.subheadline)
                            .fontWeight(.medium)
                        HStack {
                            Text(policy.retention)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(policy.location)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if policy.encryption {
                                Text(String(localized: "privacy.retention.encrypted"))
                                    .font(.caption)
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(policy.dataType), \(policy.retention), \(policy.location)")
                }
            }

            Section(String(localized: "privacy.section.deletion")) {
                Button(String(localized: "privacy.deletion.chat"), role: .destructive) {
                    deleteType = .chatHistory
                    deleteConfirmation = true
                }
                Button(String(localized: "privacy.deletion.imports"), role: .destructive) {
                    deleteType = .importData
                    deleteConfirmation = true
                }
                Button(String(localized: "privacy.deletion.interfaces"), role: .destructive) {
                    deleteType = .interfaceEntries
                    deleteConfirmation = true
                }
                Button(String(localized: "privacy.deletion.core"), role: .destructive) {
                    deleteType = .coreEvents
                    deleteConfirmation = true
                }
                Button(String(localized: "privacy.deletion.training"), role: .destructive) {
                    deleteType = .trainingData
                    deleteConfirmation = true
                }
                Button(String(localized: "privacy.deletion.all"), role: .destructive) {
                    deleteType = .allData
                    deleteConfirmation = true
                }

                Divider()

                Button(String(localized: "privacy.deletion.viewlog")) {
                    showDeleteLog = true
                }
            }

            if !privacy.deletionLog.isEmpty {
                Section(String(localized: "privacy.section.log")) {
                    ForEach(privacy.deletionLog.prefix(10)) { entry in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.type.label)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text(entry.details)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(entry.deletedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "privacy.title"))
        .sheet(isPresented: $showDeleteLog) {
            NavigationStack {
                List {
                    ForEach(privacy.deletionLog) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(entry.type.label)
                                    .font(.headline)
                                Spacer()
                                Text(entry.deletedAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(entry.details)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .navigationTitle(String(localized: "privacy.log.title"))
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(String(localized: "privacy.log.clear")) {
                            privacy.clearDeletionLog()
                            showDeleteLog = false
                        }
                    }
                }
            }
        }
        .alert(String(localized: "privacy.deletion.confirm.title"), isPresented: $deleteConfirmation) {
            Button(String(localized: "common.cancel"), role: .cancel) {}
            Button(String(localized: "privacy.deletion.confirm.yes"), role: .destructive) {
                if let type = deleteType {
                    performDeletion(type: type)
                }
            }
        } message: {
            Text(String(localized: "privacy.deletion.confirm.message"))
        }
    }

    private func performDeletion(type: DeletionType) {
        let details: String
        switch type {
        case .chatHistory:
            let count = chatStore.messages.count
            chat.reset()
            details = String(localized: "privacy.deletion.details.messages: \(count)")
        case .importData:
            let count = importStore.bundles.count
            importStore.resetLocalImports()
            details = String(localized: "privacy.deletion.details.bundles: \(count)")
        case .interfaceEntries:
            let count = interfaceStore.entries.count
            interfaceStore.resetDraft()
            details = String(localized: "privacy.deletion.details.interfaces: \(count)")
        case .coreEvents:
            let count = coreStore.interfaceEreignisse.count
            coreStore.clearInterfaceEvents()
            details = String(localized: "privacy.deletion.details.events: \(count)")
        case .trainingData:
            rpgStore.resetGame()
            details = String(localized: "privacy.deletion.details.training")
        case .allData:
            chat.reset()
            importStore.resetLocalImports()
            interfaceStore.resetDraft()
            coreStore.clearInterfaceEvents()
            rpgStore.resetGame()
            details = String(localized: "privacy.deletion.details.all")
        case .exportHistory:
            PersistenceHelper.remove(forKey: "aegis_export_history_v1")
            details = String(localized: "privacy.deletion.details.export")
        case .searchHistory:
            PersistenceHelper.remove(forKey: "aegis_search_history_v1")
            PersistenceHelper.remove(forKey: "aegis_saved_searches_v1")
            details = String(localized: "privacy.deletion.details.search")
        case .analytics:
            PersistenceHelper.remove(forKey: "aegis_analytics_feature_usage_v1")
            PersistenceHelper.remove(forKey: "aegis_analytics_daily_activity_v1")
            PersistenceHelper.remove(forKey: "aegis_analytics_session_start_v1")
            details = String(localized: "privacy.deletion.details.analytics")
        }
        privacy.logDeletion(type: type, details: details)
    }
}

private struct NetworkRow: View {
    let label: String
    let granted: Bool

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Image(systemName: granted ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundStyle(granted ? .green : .red)
                .accessibilityLabel(granted ? String(localized: "common.yes") : String(localized: "common.no"))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(granted ? String(localized: "common.yes") : String(localized: "common.no"))")
    }
}
