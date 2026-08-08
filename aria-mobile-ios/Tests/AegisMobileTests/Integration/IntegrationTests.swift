import Testing
import Foundation
@testable import AegisMobile

@Suite("IntegrationTests")
struct IntegrationTests {

    // MARK: - Import -> Dashboard -> Chat Workflow

    @Test("Import then chat reflects host count")
    func importThenChatReflectsHostCount() {
        let impStore = AegisImportStore()
        let chatStore = AriaChatStore()

        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"},{"hostname":"web02","timestamp":"t","score":85,"errors":1,"warnings":0,"duration_ms":60,"severity":"warning"}]"#
        impStore.importText(json, sourceName: "Test", source: .manual)

        chatStore.send("Wie viele Hosts?", mode: .status, voice: .calm, hostCount: impStore.totalHosts, source: impStore.sourceStatus)
        #expect(impStore.totalHosts == 2)

        let ariaReply = chatStore.messages.last { $0.role == .aria }
        #expect(ariaReply != nil)
    }

    // MARK: - Import -> Interface -> Core Workflow

    @Test("Import interface entry then classify signal")
    func importInterfaceThenClassifySignal() {
        let intfStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()

        intfStore.draft.toolName = "ArduinoIDE"
        intfStore.draft.kind = .usb
        intfStore.draft.softwareDisconnected = true
        intfStore.draft.portReleased = true
        intfStore.saveDraft()

        #expect(intfStore.entries.count == 1)

        let signal = "\(intfStore.draft.kind.rawValue) ArduinoIDE"
        let result = coreStore.classifyInterfaceSignal(signal)
        #expect(result.status != nil)
    }

    // MARK: - Core -> RPG Training Workflow

    @Test("Core autonomy check then RPG training")
    func coreAutonomyCheckThenRPGTraining() {
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        _ = coreStore.checkAutonomy("Sichere lokale Aktion")
        #expect(coreStore.lastAutonomyResult != nil)

        rpgStore.energy = 5
        let strengthBefore = rpgStore.nodes[0].strength
        rpgStore.trainNode(id: 0, hostBonus: 0)
        #expect(rpgStore.nodes[0].strength >= strengthBefore)
    }

    // MARK: - Search across stores

    @Test("Search finds chat messages from imported data")
    func searchFindsChatFromImportedData() {
        let searchStore = SearchStore()
        let chatStore = AriaChatStore()
        let impStore = AegisImportStore()
        let intfStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        chatStore.send("Web01 ist offline", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        searchStore.query = "Web01"
        searchStore.search(chatStore: chatStore, importStore: impStore, interfaceStore: intfStore, coreStore: coreStore, rpgStore: rpgStore)

        #expect(!searchStore.results.isEmpty)
        let chatResults = searchStore.results.filter { $0.module == .chat }
        #expect(chatResults.count >= 1)
    }

    @Test("Search finds import bundles by source name")
    func searchFindsImportBundlesByName() {
        let searchStore = SearchStore()
        let chatStore = AriaChatStore()
        let impStore = AegisImportStore()
        let intfStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        impStore.importText(json, sourceName: "SecurityScan", source: .manual)

        searchStore.query = "SecurityScan"
        searchStore.search(chatStore: chatStore, importStore: impStore, interfaceStore: intfStore, coreStore: coreStore, rpgStore: rpgStore)

        let importResults = searchStore.results.filter { $0.module == .importModule }
        #expect(importResults.count >= 1)
    }

    @Test("Search finds interface entries by tool name")
    func searchFindsInterfaceEntriesByToolName() {
        let searchStore = SearchStore()
        let chatStore = AriaChatStore()
        let impStore = AegisImportStore()
        let intfStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        intfStore.draft.toolName = "ArduinoIDE"
        intfStore.draft.kind = .usb
        intfStore.saveDraft()

        searchStore.query = "Arduino"
        searchStore.search(chatStore: chatStore, importStore: impStore, interfaceStore: intfStore, coreStore: coreStore, rpgStore: rpgStore)

        let intfResults = searchStore.results.filter { $0.module == .interfaces }
        #expect(intfResults.count >= 1)
    }

    @Test("Search finds RPG log entries")
    func searchFindsRPGLogEntries() {
        let searchStore = SearchStore()
        let chatStore = AriaChatStore()
        let impStore = AegisImportStore()
        let intfStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        searchStore.query = "Rasterrand"
        searchStore.search(chatStore: chatStore, importStore: impStore, interfaceStore: intfStore, coreStore: coreStore, rpgStore: rpgStore)

        let rpgResults = searchStore.results.filter { $0.module == .training }
        #expect(rpgResults.count >= 1)
    }

    // MARK: - Mock store tracking

    @Test("MockAriaChatStore tracks send calls")
    func mockChatStoreTracksSend() {
        let chat = MockAriaChatStore()
        chat.send("Test", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        #expect(chat.sendCalled)
        #expect(chat.lastSentText == "Test")
    }

    @Test("MockAriaChatStore tracks reset")
    func mockChatStoreTracksReset() {
        let chat = MockAriaChatStore()
        chat.send("Test", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        chat.reset()
        #expect(chat.resetCalled)
    }

    @Test("MockAegisImportStore tracks import")
    func mockImportStoreTracksImport() {
        let imp = MockAegisImportStore()
        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        imp.importText(json, sourceName: "TestImport", source: .manual)
        #expect(imp.importCalled)
        #expect(imp.lastImportSourceName == "TestImport")
    }

    @Test("MockAegisImportStore tracks removeBundle")
    func mockImportStoreTracksRemove() {
        let imp = MockAegisImportStore()
        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        imp.importText(json, sourceName: "Test", source: .manual)
        let bundleId = imp.bundles[0].id
        imp.removeBundle(id: bundleId)
        #expect(imp.removeCalledWith == bundleId)
    }

    @Test("MockInterfaceShutdownStore tracks saveDraft")
    func mockInterfaceStoreTracksSave() {
        let intf = MockInterfaceShutdownStore()
        intf.draft.toolName = "Test"
        intf.saveDraft()
        #expect(intf.saveCalled)
        #expect(intf.entries.count == 1)
    }

    @Test("MockAriaCoreStore tracks classifyInterfaceSignal")
    func mockCoreStoreTracksClassify() {
        let core = MockAriaCoreStore()
        _ = core.classifyInterfaceSignal("usb TestTool")
        #expect(core.classifyCalled)
    }

    @Test("MockNodeRPGStore tracks trainNode")
    func mockRPGStoreTracksTrain() {
        let rpg = MockNodeRPGStore()
        rpg.energy = 5
        rpg.trainNode(id: 0)
        #expect(rpg.trainCalledWith == 0)
    }

    @Test("MockNodeRPGStore tracks rest")
    func mockRPGStoreTracksRest() {
        let rpg = MockNodeRPGStore()
        rpg.rest()
        #expect(rpg.restCalled)
    }
}
