import Foundation
import MultipeerConnectivity

// MARK: - LocalSyncManager

@MainActor
public final class LocalSyncManager: NSObject, ObservableObject {
    private let serviceType = "aegis-sync"
    private let deviceName: String
    private let deviceId: String

    private var peer: MCPeerID
    private var session: MCSession
    private var advertiser: MCNearbyServiceAdvertiser?
    private var browser: MCNearbyServiceBrowser?

    @Published public var discoveredPeers: [SyncPeer] = []
    @Published public var connectedPeers: [SyncPeer] = []
    @Published public var isAdvertising = false
    @Published public var isBrowsing = false
    @Published public var isSyncing = false
    @Published public var lastSyncDate: Date?
    @Published public var syncProgress: Double = 0
    @Published public var conflictResolution: ConflictResolution = .keepRemote
    @Published public var enabledModules: Set<SyncModule> = Set(SyncModule.allCases)
    @Published public var syncHistory: [SyncHistoryEntry] = []
    @Published public var pendingConflicts: [SyncConflict] = []
    @Published public var autoSyncEnabled = false
    @Published public var autoSyncInterval: TimeInterval = 300 // 5 minutes
    @Published public var totalSyncedItems = 0
    @Published public var totalConflicts = 0

    private var autoSyncTimer: Timer?

    public init(deviceName: String = UIDevice.current.name) {
        self.deviceName = deviceName
        self.deviceId = UserDefaults.standard.string(forKey: "aegis_device_id") ?? {
            let id = UUID().uuidString
            UserDefaults.standard.set(id, forKey: "aegis_device_id")
            return id
        }()
        self.peer = MCPeerID(displayName: deviceName)
        self.session = MCSession(peer: peer, securityIdentity: nil, encryptionPreference: .required)
        super.init()
        self.session.delegate = self
        loadHistory()
    }

    // MARK: - Advertising

    public func startAdvertising() {
        advertiser = MCNearbyServiceAdvertiser(peer: peer, discoveryInfo: nil, serviceType: serviceType)
        advertiser?.delegate = self
        advertiser?.startAdvertisingPeer()
        isAdvertising = true
    }

    public func stopAdvertising() {
        advertiser?.stopAdvertisingPeer()
        advertiser = nil
        isAdvertising = false
    }

    // MARK: - Browsing

    public func startBrowsing() {
        browser = MCNearbyServiceBrowser(peer: peer, serviceType: serviceType)
        browser?.delegate = self
        browser?.startBrowsingForPeers()
        isBrowsing = true
    }

    public func stopBrowsing() {
        browser?.stopBrowsingForPeers()
        browser = nil
        isBrowsing = false
        discoveredPeers.removeAll()
    }

    // MARK: - Connection

    public func connect(to syncPeer: SyncPeer) {
        browser?.invitePeer(syncPeer.id, to: session, withContext: nil, timeout: 30)
    }

    public func disconnectAll() {
        session.disconnect()
        connectedPeers.removeAll()
    }

    // MARK: - Sync

    public func syncAll() async {
        guard !connectedPeers.isEmpty else { return }
        isSyncing = true
        syncProgress = 0

        var history = syncHistory
        var syncedCount = 0
        var conflictCount = 0

        for (index, peer) in connectedPeers.enumerated() {
            let payload = createPayload()
            if let data = try? JSONEncoder().encode(payload) {
                do {
                    try session.send(data, toPeers: [peer.id], with: .reliable)
                    syncedCount += 1
                    let entry = SyncHistoryEntry(
                        timestamp: Date(),
                        peerName: peer.name,
                        direction: .send,
                        modules: Array(enabledModules),
                        itemCount: enabledModules.count,
                        conflicts: 0,
                        success: true
                    )
                    history.append(entry)
                } catch {
                    let entry = SyncHistoryEntry(
                        timestamp: Date(),
                        peerName: peer.name,
                        direction: .send,
                        modules: Array(enabledModules),
                        itemCount: 0,
                        conflicts: 0,
                        success: false
                    )
                    history.append(entry)
                }
            }
            syncProgress = Double(index + 1) / Double(connectedPeers.count)
        }

        syncHistory = history
        saveHistory()
        totalSyncedItems = syncedCount
        totalConflicts = conflictCount
        lastSyncDate = Date()
        isSyncing = false
    }

    public func syncWith(_ syncPeer: SyncPeer) async {
        isSyncing = true
        syncProgress = 0

        let payload = createPayload()
        if let data = try? JSONEncoder().encode(payload) {
            do {
                try session.send(data, toPeers: [syncPeer.id], with: .reliable)
                let entry = SyncHistoryEntry(
                    timestamp: Date(),
                    peerName: syncPeer.name,
                    direction: .send,
                    modules: Array(enabledModules),
                    itemCount: enabledModules.count,
                    conflicts: 0,
                    success: true
                )
                syncHistory.append(entry)
                lastSyncDate = Date()
            } catch {
                let entry = SyncHistoryEntry(
                    timestamp: Date(),
                    peerName: syncPeer.name,
                    direction: .send,
                    modules: Array(enabledModules),
                    itemCount: 0,
                    conflicts: 0,
                    success: false
                )
                syncHistory.append(entry)
            }
        }

        syncProgress = 1.0
        saveHistory()
        isSyncing = false
    }

    // MARK: - Auto Sync

    public func startAutoSync() {
        autoSyncTimer?.invalidate()
        autoSyncEnabled = true
        autoSyncTimer = Timer.scheduledTimer(withTimeInterval: autoSyncInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self, !self.connectedPeers.isEmpty else { return }
                await self.syncAll()
            }
        }
    }

    public func stopAutoSync() {
        autoSyncEnabled = false
        autoSyncTimer?.invalidate()
        autoSyncTimer = nil
    }

    // MARK: - Module Data

    public func prepareModuleData(_ stores: SyncableStores) -> [SyncModule: Data] {
        var modules: [SyncModule: Data] = [:]
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        if enabledModules.contains(.imports), let data = try? encoder.encode(stores.imports) {
            modules[.imports] = data
        }
        if enabledModules.contains(.chat), let data = try? encoder.encode(stores.chat) {
            modules[.chat] = data
        }
        if enabledModules.contains(.interfaces), let data = try? encoder.encode(stores.interfaces) {
            modules[.interfaces] = data
        }
        if enabledModules.contains(.core), let data = try? encoder.encode(stores.core) {
            modules[.core] = data
        }
        if enabledModules.contains(.tags), let data = try? encoder.encode(stores.tags) {
            modules[.tags] = data
        }

        return modules
    }

    public func applyPayload(_ payload: SyncPayload, stores: SyncableStores) {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        for (module, data) in payload.modules {
            switch module {
            case .imports:
                if let imports = try? decoder.decode([AegisImportBundle].self, from: data) {
                    stores.imports.merge(imports, strategy: conflictResolution)
                }
            case .chat:
                if let messages = try? decoder.decode([ChatMessage].self, from: data) {
                    stores.chat.merge(messages, strategy: conflictResolution)
                }
            case .interfaces:
                if let events = try? decoder.decode([InterfaceEvent].self, from: data) {
                    stores.interfaces.merge(events, strategy: conflictResolution)
                }
            case .core:
                if let events = try? decoder.decode([InterfaceEreignis].self, from: data) {
                    stores.core.merge(events, strategy: conflictResolution)
                }
            case .tags:
                if let tags = try? decoder.decode([AegisTag].self, from: data) {
                    stores.tags.merge(tags, strategy: conflictResolution)
                }
            default:
                break
            }
        }
    }

    // MARK: - Private

    private func createPayload() -> SyncPayload {
        SyncPayload(
            deviceId: deviceId,
            deviceName: deviceName,
            timestamp: Date(),
            version: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.8.14",
            modules: [:]
        )
    }

    private func loadHistory() {
        syncHistory = PersistenceHelper.load([SyncHistoryEntry].self, forKey: "aegis_sync_history") ?? []
    }

    private func saveHistory() {
        PersistenceHelper.save(Array(syncHistory.suffix(50)), forKey: "aegis_sync_history")
    }
}

// MARK: - MCSessionDelegate

extension LocalSyncManager: MCSessionDelegate {
    public func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        Task { @MainActor in
            switch state {
            case .notConnected:
                connectedPeers.removeAll { $0.id == peerID }
            case .connecting:
                break
            case .connected:
                let syncPeer = SyncPeer(id: peerID, name: peerID.displayName, isConnected: true, lastSeen: Date())
                if !connectedPeers.contains(where: { $0.id == peerID }) {
                    connectedPeers.append(syncPeer)
                }
            @unknown default:
                break
            }
        }
    }

    public func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        Task { @MainActor in
            if let payload = try? JSONDecoder().decode(SyncPayload.self, from: data) {
                lastSyncDate = Date()
                let entry = SyncHistoryEntry(
                    timestamp: Date(),
                    peerName: peerID.displayName,
                    direction: .receive,
                    modules: Array(payload.modules.keys),
                    itemCount: payload.modules.count,
                    conflicts: 0,
                    success: true
                )
                syncHistory.append(entry)
                saveHistory()
            }
        }
    }

    public func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    public func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    public func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}

// MARK: - MCNearbyServiceAdvertiserDelegate

extension LocalSyncManager: MCNearbyServiceAdvertiserDelegate {
    public func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, session)
    }

    public func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didNotStartAdvertisingPeer error: Error) {
        Task { @MainActor in
            isAdvertising = false
        }
    }
}

// MARK: - MCNearbyServiceBrowserDelegate

extension LocalSyncManager: MCNearbyServiceBrowserDelegate {
    public func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String: String]?) {
        Task { @MainActor in
            let syncPeer = SyncPeer(id: peerID, name: peerID.displayName, isConnected: false, lastSeen: Date())
            if !discoveredPeers.contains(where: { $0.id == peerID }) {
                discoveredPeers.append(syncPeer)
            }
        }
    }

    public func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        Task { @MainActor in
            discoveredPeers.removeAll { $0.id == peerID }
        }
    }

    public func browser(_ browser: MCNearbyServiceBrowser, didNotStartBrowsingForPeers error: Error) {
        Task { @MainActor in
            isBrowsing = false
        }
    }
}

