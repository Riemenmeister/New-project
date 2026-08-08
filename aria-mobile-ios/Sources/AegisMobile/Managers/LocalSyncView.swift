import SwiftUI

public struct LocalSyncView: View {
    @Environment(LocalSyncManager.self) private var syncManager
    @State private var showSettings = false
    @State private var showHistory = false

    public init() {}

    public var body: some View {
        List {
            // MARK: - Status
            Section(String(localized: "sync.section.status")) {
                LabeledContent(String(localized: "sync.device"), value: syncManager.deviceName)
                LabeledContent(String(localized: "sync.connected"), value: "\(syncManager.connectedPeers.count)")
                LabeledContent(String(localized: "sync.discovered"), value: "\(syncManager.discoveredPeers.count)")
                if let lastSync = syncManager.lastSyncDate {
                    LabeledContent(String(localized: "sync.lastsync"), value: lastSync.formatted())
                }
            }

            // MARK: - Controls
            Section(String(localized: "sync.section.controls")) {
                HStack {
                    Button {
                        if syncManager.isBrowsing {
                            syncManager.stopBrowsing()
                        } else {
                            syncManager.startBrowsing()
                        }
                    } label: {
                        Label(
                            syncManager.isBrowsing ? String(localized: "sync.stopsearch") : String(localized: "sync.startsearch"),
                            systemImage: syncManager.isBrowsing ? "stop.circle" : "magnifyingglass"
                        )
                    }
                    .accessibilityHint(String(localized: "accessibility.sync.browse.hint"))

                    Spacer()

                    Button {
                        if syncManager.isAdvertising {
                            syncManager.stopAdvertising()
                        } else {
                            syncManager.startAdvertising()
                        }
                    } label: {
                        Label(
                            syncManager.isAdvertising ? String(localized: "sync.stopadvertising") : String(localized: "sync.startadvertising"),
                            systemImage: syncManager.isAdvertising ? "stop.circle" : "antenna.radiowaves.left.and.right"
                        )
                    }
                    .accessibilityHint(String(localized: "accessibility.sync.advertise.hint"))
                }

                if !syncManager.connectedPeers.isEmpty {
                    Button {
                        Task { await syncManager.syncAll() }
                    } label: {
                        Label(String(localized: "sync.syncall"), systemImage: "arrow.triangle.2.circlepath")
                    }
                    .disabled(syncManager.isSyncing)
                    .accessibilityHint(String(localized: "accessibility.sync.syncall.hint"))
                }

                if syncManager.isSyncing {
                    ProgressView(String(localized: "sync.progress"), value: syncManager.syncProgress, total: 1.0)
                }
            }

            // MARK: - Discovered Devices
            if !syncManager.discoveredPeers.isEmpty {
                Section(String(localized: "sync.section.discovered")) {
                    ForEach(syncManager.discoveredPeers) { peer in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(peer.name)
                                    .font(.headline)
                                Text(peer.lastSeen.formatted(.relative(presentation: .named)))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button(String(localized: "sync.connect")) {
                                syncManager.connect(to: peer)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            .accessibilityHint(String(localized: "accessibility.sync.connect.hint"))
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("\(peer.name), \(peer.isConnected ? String(localized: "sync.connected") : String(localized: "sync.discovered"))")
                    }
                }
            }

            // MARK: - Connected Devices
            if !syncManager.connectedPeers.isEmpty {
                Section(String(localized: "sync.section.connected")) {
                    ForEach(syncManager.connectedPeers) { peer in
                        HStack {
                            Label(peer.name, systemImage: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                            Spacer()
                            Button(String(localized: "sync.sync")) {
                                Task { await syncManager.syncWith(peer) }
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            .disabled(syncManager.isSyncing)
                            .accessibilityHint(String(localized: "accessibility.sync.syncpeer.hint"))
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("\(peer.name), \(String(localized: "sync.connected"))")
                    }

                    Button(String(localized: "sync.disconnectall"), role: .destructive) {
                        syncManager.disconnectAll()
                    }
                    .accessibilityHint(String(localized: "accessibility.sync.disconnect.hint"))
                }
            }

            // MARK: - Module Selection
            Section(String(localized: "sync.section.modules")) {
                ForEach(SyncModule.allCases) { module in
                    Toggle(isOn: Binding(
                        get: { syncManager.enabledModules.contains(module) },
                        set: { enabled in
                            if enabled {
                                syncManager.enabledModules.insert(module)
                            } else {
                                syncManager.enabledModules.remove(module)
                            }
                        }
                    )) {
                        Label(module.label, systemImage: module.icon)
                    }
                    .accessibilityHint(String(localized: "accessibility.sync.module.hint"))
                }
            }

            // MARK: - Settings
            Section(String(localized: "sync.section.settings")) {
                NavigationLink {
                    SyncSettingsView()
                } label: {
                    Label(String(localized: "sync.settings"), systemImage: "gearshape")
                }
                .accessibilityHint(String(localized: "accessibility.sync.settings.hint"))
            }

            // MARK: - History
            Section(String(localized: "sync.section.history")) {
                if syncManager.syncHistory.isEmpty {
                    Text(String(localized: "sync.noHistory"))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(syncManager.syncHistory.suffix(10).reversed()) { entry in
                        SyncHistoryRow(entry: entry)
                    }
                }
            }

            // MARK: - Stats
            Section(String(localized: "sync.section.stats")) {
                LabeledContent(String(localized: "sync.totalsyncs"), value: "\(syncManager.syncHistory.count)")
                LabeledContent(String(localized: "sync.totalitems"), value: "\(syncManager.totalSyncedItems)")
                LabeledContent(String(localized: "sync.totalconflicts"), value: "\(syncManager.totalConflicts)")
                LabeledContent(String(localized: "sync.autosync"), value: syncManager.autoSyncEnabled ? String(localized: "common.active") : String(localized: "common.inactive"))
            }
        }
        .navigationTitle(String(localized: "sync.title"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    syncManager.startBrowsing()
                    syncManager.startAdvertising()
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
                .accessibilityLabel(String(localized: "accessibility.sync.refresh"))
            }
        }
    }
}

// MARK: - Sync History Row

private struct SyncHistoryRow: View {
    let entry: SyncHistoryEntry

    var body: some View {
        HStack {
            Image(systemName: entry.direction.icon)
                .foregroundStyle(entry.success ? .green : .red)
                .frame(width: 20)
            VStack(alignment: .leading) {
                Text(entry.peerName)
                    .font(.headline)
                Text(entry.timestamp.formatted(.relative(presentation: .named)))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text("\(entry.itemCount) \(String(localized: "sync.items"))")
                    .font(.caption)
                if entry.conflicts > 0 {
                    Text("\(entry.conflicts) \(String(localized: "sync.conflicts"))")
                        .font(.caption)
                        .foregroundStyle(.orange)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(entry.peerName), \(entry.direction.label), \(entry.itemCount) \(String(localized: "sync.items")), \(entry.success ? String(localized: "common.success") : String(localized: "common.failed"))")
    }
}

// MARK: - Sync Settings View

private struct SyncSettingsView: View {
    @Environment(LocalSyncManager.self) private var syncManager

    var body: some View {
        List {
            Section(String(localized: "sync.settings.conflict")) {
                ForEach(ConflictResolution.allCases) { strategy in
                    Button {
                        syncManager.conflictResolution = strategy
                    } label: {
                        HStack {
                            Label(strategy.label, systemImage: strategy.icon)
                            Spacer()
                            if syncManager.conflictResolution == strategy {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                    .foregroundStyle(.primary)
                    .accessibilityHint(String(localized: "accessibility.sync.conflict.hint"))
                }
            }

            Section(String(localized: "sync.settings.auto")) {
                Toggle(String(localized: "sync.autosync.enable"), isOn: Binding(
                    get: { syncManager.autoSyncEnabled },
                    set: { enabled in
                        if enabled {
                            syncManager.startAutoSync()
                        } else {
                            syncManager.stopAutoSync()
                        }
                    }
                ))
                .accessibilityHint(String(localized: "accessibility.sync.autosync.hint"))

                if syncManager.autoSyncEnabled {
                    Picker(String(localized: "sync.autosync.interval"), selection: $syncManager.autoSyncInterval) {
                        Text("1 \(String(localized: "common.minute"))").tag(TimeInterval(60))
                        Text("5 \(String(localized: "common.minutes"))").tag(TimeInterval(300))
                        Text("15 \(String(localized: "common.minutes"))").tag(TimeInterval(900))
                        Text("30 \(String(localized: "common.minutes"))").tag(TimeInterval(1800))
                        Text("1 \(String(localized: "common.hour"))").tag(TimeInterval(3600))
                    }
                    .accessibilityHint(String(localized: "accessibility.sync.interval.hint"))
                }
            }

            Section(String(localized: "sync.settings.info")) {
                LabeledContent(String(localized: "sync.service"), value: "aegis-sync")
                LabeledContent(String(localized: "sync.transport"), value: "MultipeerConnectivity")
                LabeledContent(String(localized: "sync.encryption"), value: String(localized: "sync.encryption.required"))
                LabeledContent(String(localized: "sync.network"), value: String(localized: "sync.network.local"))
            }
        }
        .navigationTitle(String(localized: "sync.settings.title"))
    }
}
