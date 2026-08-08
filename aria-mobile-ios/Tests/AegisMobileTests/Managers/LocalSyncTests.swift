import XCTest
@testable import AegisMobile

@MainActor
final class LocalSyncTests: XCTestCase {

    // MARK: - LocalSyncManager

    func testLocalSyncManagerInitialization() {
        let manager = LocalSyncManager(deviceName: "Test Device")
        XCTAssertFalse(manager.discoveredPeers.isEmpty || manager.discoveredPeers.isEmpty) // just check init works
        XCTAssertFalse(manager.isAdvertising)
        XCTAssertFalse(manager.isBrowsing)
        XCTAssertFalse(manager.isSyncing)
        XCTAssertEqual(manager.conflictResolution, .keepRemote)
        XCTAssertEqual(manager.enabledModules, Set(SyncModule.allCases))
    }

    func testStartStopAdvertising() {
        let manager = LocalSyncManager(deviceName: "Test")
        manager.startAdvertising()
        XCTAssertTrue(manager.isAdvertising)
        manager.stopAdvertising()
        XCTAssertFalse(manager.isAdvertising)
    }

    func testStartStopBrowsing() {
        let manager = LocalSyncManager(deviceName: "Test")
        manager.startBrowsing()
        XCTAssertTrue(manager.isBrowsing)
        manager.stopBrowsing()
        XCTAssertFalse(manager.isBrowsing)
        XCTAssertTrue(manager.discoveredPeers.isEmpty)
    }

    func testAutoSyncStartStop() {
        let manager = LocalSyncManager(deviceName: "Test")
        manager.startAutoSync()
        XCTAssertTrue(manager.autoSyncEnabled)
        manager.stopAutoSync()
        XCTAssertFalse(manager.autoSyncEnabled)
    }

    func testModuleToggle() {
        let manager = LocalSyncManager(deviceName: "Test")
        manager.enabledModules.remove(.chat)
        XCTAssertFalse(manager.enabledModules.contains(.chat))
        manager.enabledModules.insert(.chat)
        XCTAssertTrue(manager.enabledModules.contains(.chat))
    }

    // MARK: - SyncPeer

    func testSyncPeerEquality() {
        let peerID = MCPeerID(displayName: "Test")
        let peer1 = SyncPeer(id: peerID, name: "Test", isConnected: true, lastSeen: Date())
        let peer2 = SyncPeer(id: peerID, name: "Test", isConnected: false, lastSeen: Date())
        XCTAssertEqual(peer1, peer2)
    }

    // MARK: - SyncConflict

    func testSyncConflictProperties() {
        let conflict = SyncConflict(module: .imports, localTimestamp: Date(), remoteTimestamp: Date().addingTimeInterval(60), localItemName: "Local", remoteItemName: "Remote")
        XCTAssertEqual(conflict.module, .imports)
        XCTAssertEqual(conflict.localItemName, "Local")
        XCTAssertEqual(conflict.remoteItemName, "Remote")
    }

    // MARK: - SyncHistoryEntry

    func testSyncHistoryEntryCodable() throws {
        let entry = SyncHistoryEntry(timestamp: Date(), peerName: "Peer", direction: .send, modules: [.imports, .chat], itemCount: 5, conflicts: 1, success: true)
        let data = try JSONEncoder().encode(entry)
        let decoded = try JSONDecoder().decode(SyncHistoryEntry.self, from: data)
        XCTAssertEqual(decoded.peerName, "Peer")
        XCTAssertEqual(decoded.itemCount, 5)
        XCTAssertTrue(decoded.success)
    }

    // MARK: - SyncDirection

    func testSyncDirectionLabels() {
        XCTAssertFalse(SyncDirection.send.label.isEmpty)
        XCTAssertFalse(SyncDirection.receive.label.isEmpty)
        XCTAssertFalse(SyncDirection.bidirectional.label.isEmpty)
    }

    func testSyncDirectionIcons() {
        XCTAssertEqual(SyncDirection.send.icon, "arrow.up.circle")
        XCTAssertEqual(SyncDirection.receive.icon, "arrow.down.circle")
        XCTAssertEqual(SyncDirection.bidirectional.icon, "arrow.left.arrow.right")
    }

    func testSyncDirectionAllCases() {
        XCTAssertEqual(SyncDirection.allCases.count, 3)
    }

    // MARK: - SyncModule

    func testSyncModuleLabels() {
        XCTAssertFalse(SyncModule.imports.label.isEmpty)
        XCTAssertFalse(SyncModule.chat.label.isEmpty)
        XCTAssertFalse(SyncModule.interfaces.label.isEmpty)
        XCTAssertFalse(SyncModule.core.label.isEmpty)
        XCTAssertFalse(SyncModule.training.label.isEmpty)
        XCTAssertFalse(SyncModule.tags.label.isEmpty)
        XCTAssertFalse(SyncModule.settings.label.isEmpty)
    }

    func testSyncModuleIcons() {
        XCTAssertFalse(SyncModule.imports.icon.isEmpty)
        XCTAssertFalse(SyncModule.chat.icon.isEmpty)
        XCTAssertFalse(SyncModule.interfaces.icon.isEmpty)
        XCTAssertFalse(SyncModule.core.icon.isEmpty)
        XCTAssertFalse(SyncModule.training.icon.isEmpty)
        XCTAssertFalse(SyncModule.tags.icon.isEmpty)
        XCTAssertFalse(SyncModule.settings.icon.isEmpty)
    }

    func testSyncModuleAllCases() {
        XCTAssertEqual(SyncModule.allCases.count, 7)
    }

    // MARK: - SyncPayload

    func testSyncPayloadCodable() throws {
        let payload = SyncPayload(deviceId: "device-1", deviceName: "iPhone", timestamp: Date(), version: "0.8.14", modules: [.imports: Data([0x01, 0x02])])
        let data = try JSONEncoder().encode(payload)
        let decoded = try JSONDecoder().decode(SyncPayload.self, from: data)
        XCTAssertEqual(decoded.deviceId, "device-1")
        XCTAssertEqual(decoded.deviceName, "iPhone")
        XCTAssertEqual(decoded.modules.count, 1)
    }

    // MARK: - ConflictResolution

    func testConflictResolutionLabels() {
        XCTAssertFalse(ConflictResolution.keepLocal.label.isEmpty)
        XCTAssertFalse(ConflictResolution.keepRemote.label.isEmpty)
        XCTAssertFalse(ConflictResolution.merge.label.isEmpty)
        XCTAssertFalse(ConflictResolution.askUser.label.isEmpty)
    }

    func testConflictResolutionIcons() {
        XCTAssertFalse(ConflictResolution.keepLocal.icon.isEmpty)
        XCTAssertFalse(ConflictResolution.keepRemote.icon.isEmpty)
        XCTAssertFalse(ConflictResolution.merge.icon.isEmpty)
        XCTAssertFalse(ConflictResolution.askUser.icon.isEmpty)
    }

    func testConflictResolutionAllCases() {
        XCTAssertEqual(ConflictResolution.allCases.count, 4)
    }

    // MARK: - SyncableStores

    func testSyncableStoresDefaults() {
        let stores = SyncableStores()
        XCTAssertTrue(stores.imports.isEmpty)
        XCTAssertTrue(stores.chat.isEmpty)
        XCTAssertTrue(stores.interfaces.isEmpty)
        XCTAssertTrue(stores.core.isEmpty)
        XCTAssertTrue(stores.tags.isEmpty)
    }

    // MARK: - Merge Extensions

    func testImportBundleMergeKeepLocal() {
        let local = [AegisImportBundle(sourceName: "Local")]
        let remote = [AegisImportBundle(sourceName: "Remote")]
        let merged = local.merge(remote, strategy: .keepLocal)
        XCTAssertEqual(merged.count, 1)
        XCTAssertEqual(merged.first?.sourceName, "Local")
    }

    func testImportBundleMergeKeepRemote() {
        let local = [AegisImportBundle(sourceName: "Local")]
        let remote = [AegisImportBundle(sourceName: "Remote")]
        let merged = local.merge(remote, strategy: .keepRemote)
        XCTAssertEqual(merged.count, 1)
        XCTAssertEqual(merged.first?.sourceName, "Remote")
    }

    func testImportBundleMergeMerge() {
        let local = [AegisImportBundle(sourceName: "Local")]
        let remote = [AegisImportBundle(sourceName: "Remote")]
        let merged = local.merge(remote, strategy: .merge)
        XCTAssertEqual(merged.count, 2)
    }

    func testImportBundleMergeDuplicate() {
        let bundle = AegisImportBundle(sourceName: "Same")
        let local = [bundle]
        let remote = [bundle]
        let merged = local.merge(remote, strategy: .merge)
        XCTAssertEqual(merged.count, 1)
    }

    func testChatMessageMergeKeepLocal() {
        let local = [ChatMessage(role: .user, content: "Local")]
        let remote = [ChatMessage(role: .user, content: "Remote")]
        let merged = local.merge(remote, strategy: .keepLocal)
        XCTAssertEqual(merged.count, 1)
        XCTAssertEqual(merged.first?.content, "Local")
    }

    func testChatMessageMergeMerge() {
        let local = [ChatMessage(role: .user, content: "Local")]
        let remote = [ChatMessage(role: .assistant, content: "Remote")]
        let merged = local.merge(remote, strategy: .merge)
        XCTAssertEqual(merged.count, 2)
    }

    func testInterfaceEventMergeKeepLocal() {
        let local = [InterfaceEvent(type: .shutdown, details: "Local")]
        let remote = [InterfaceEvent(type: .startup, details: "Remote")]
        let merged = local.merge(remote, strategy: .keepLocal)
        XCTAssertEqual(merged.count, 1)
    }

    func testInterfaceEventMergeMerge() {
        let local = [InterfaceEvent(type: .shutdown, details: "Local")]
        let remote = [InterfaceEvent(type: .startup, details: "Remote")]
        let merged = local.merge(remote, strategy: .merge)
        XCTAssertEqual(merged.count, 2)
    }

    func testInterfaceEreignisMergeKeepLocal() {
        let local = [InterfaceEreignis(interface: "eth0", typ: .down)]
        let remote = [InterfaceEreignis(interface: "wlan0", typ: .up)]
        let merged = local.merge(remote, strategy: .keepLocal)
        XCTAssertEqual(merged.count, 1)
    }

    func testInterfaceEreignisMergeMerge() {
        let local = [InterfaceEreignis(interface: "eth0", typ: .down)]
        let remote = [InterfaceEreignis(interface: "wlan0", typ: .up)]
        let merged = local.merge(remote, strategy: .merge)
        XCTAssertEqual(merged.count, 2)
    }

    func testAegisTagMergeKeepLocal() {
        let local = [AegisTag(name: "Local", color: .blue)]
        let remote = [AegisTag(name: "Remote", color: .red)]
        let merged = local.merge(remote, strategy: .keepLocal)
        XCTAssertEqual(merged.count, 1)
        XCTAssertEqual(merged.first?.name, "Local")
    }

    func testAegisTagMergeMerge() {
        let local = [AegisTag(name: "Local", color: .blue)]
        let remote = [AegisTag(name: "Remote", color: .red)]
        let merged = local.merge(remote, strategy: .merge)
        XCTAssertEqual(merged.count, 2)
    }
}
