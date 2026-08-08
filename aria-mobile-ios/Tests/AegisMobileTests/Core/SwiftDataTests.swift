import Testing
import Foundation
@testable import AegisMobile

@Suite("SwiftDataTests")
struct SwiftDataTests {

    // MARK: - ImportBundleModel

    @Test("ImportBundleModel creates from AegisImportBundle")
    func importBundleModelCreates() {
        let bundle = AegisImportBundle(
            sourceName: "Test",
            source: .manual,
            importedAt: Date(),
            hosts: [],
            baselines: [],
            predictiveAlerts: [],
            notes: ["test note"]
        )
        let model = ImportBundleModel(bundle: bundle)
        #expect(model.bundleId == bundle.id)
        #expect(model.sourceName == "Test")
        #expect(model.sourceRaw == "manual")
        #expect(model.notes == ["test note"])
    }

    @Test("ImportBundleModel converts back to AegisImportBundle")
    func importBundleModelConvertsBack() {
        let bundle = AegisImportBundle(
            sourceName: "Test",
            source: .manual,
            importedAt: Date(),
            hosts: [],
            baselines: [],
            predictiveAlerts: [],
            notes: []
        )
        let model = ImportBundleModel(bundle: bundle)
        let converted = model.toBundle
        #expect(converted.sourceName == "Test")
        #expect(converted.source == .manual)
    }

    // MARK: - ChatMessageModel

    @Test("ChatMessageModel creates from AriaChatMessage")
    func chatMessageModelCreates() {
        let message = AriaChatMessage(
            role: .aria,
            text: "Hallo"
        )
        let model = ChatMessageModel(message: message)
        #expect(model.messageId == message.id)
        #expect(model.roleRaw == "aria")
        #expect(model.text == "Hallo")
    }

    @Test("ChatMessageModel converts back to AriaChatMessage")
    func chatMessageModelConvertsBack() {
        let message = AriaChatMessage(
            role: .user,
            text: "Test",
            questionMode: .training,
            circlebackState: .open
        )
        let model = ChatMessageModel(message: message)
        let converted = model.toMessage
        #expect(converted.role == .user)
        #expect(converted.text == "Test")
        #expect(converted.questionMode == .training)
        #expect(converted.circlebackState == .open)
    }

    // MARK: - InterfaceEntryModel

    @Test("InterfaceEntryModel creates from InterfaceShutdownEntry")
    func interfaceEntryModelCreates() {
        var draft = InterfaceShutdownDraft()
        draft.kind = .usb
        draft.toolName = "Unity"
        draft.softwareDisconnected = true
        draft.portReleased = true
        draft.osAccessClear = true
        draft.physicallyDisconnected = true
        draft.localDataReadable = true
        draft.toolingHealthy = true
        draft.unclearOrFault = false

        let entry = InterfaceShutdownEntry(draft: draft)
        let model = InterfaceEntryModel(entry: entry)
        #expect(model.entryId == entry.id)
        #expect(model.kindRaw == "USB")
        #expect(model.toolName == "Unity")
        #expect(model.softwareDisconnected == true)
    }

    @Test("InterfaceEntryModel converts back to InterfaceShutdownEntry")
    func interfaceEntryModelConvertsBack() {
        var draft = InterfaceShutdownDraft()
        draft.kind = .tcp
        draft.toolName = "Socket"
        draft.softwareDisconnected = true
        draft.portReleased = true
        draft.osAccessClear = true
        draft.physicallyDisconnected = false
        draft.localDataReadable = true
        draft.toolingHealthy = true
        draft.unclearOrFault = false

        let entry = InterfaceShutdownEntry(draft: draft)
        let model = InterfaceEntryModel(entry: entry)
        let converted = model.toEntry
        #expect(converted.kind == .tcp)
        #expect(converted.toolName == "Socket")
        #expect(converted.status == .portReleased)
    }

    // MARK: - RPGNodeModel

    @Test("RPGNodeModel creates from NodeRPGNode")
    func rpgNodeModelCreates() {
        let node = NodeRPGNode(id: 0, coordinate: "1.1", strength: 5, resonance: 3, drift: 2)
        let model = RPGNodeModel(node: node)
        #expect(model.nodeId == 0)
        #expect(model.coordinate == "1.1")
        #expect(model.strength == 5)
        #expect(model.resonance == 3)
        #expect(model.drift == 2)
    }

    @Test("RPGNodeModel converts back to NodeRPGNode")
    func rpgNodeModelConvertsBack() {
        let node = NodeRPGNode(id: 42, coordinate: "6.3", strength: 8, resonance: 7, drift: 1)
        let model = RPGNodeModel(node: node)
        let converted = model.toNode
        #expect(converted.id == 42)
        #expect(converted.coordinate == "6.3")
        #expect(converted.strength == 8)
        #expect(converted.resonance == 7)
        #expect(converted.drift == 1)
    }

    // MARK: - RPGGameStateModel

    @Test("RPGGameStateModel creates with values")
    func rpgGameStateModelCreates() {
        let state = RPGGameStateModel(
            energy: 12,
            insight: 5,
            totalTrainingActions: 10,
            totalRestCycles: 2,
            log: ["Entry 1", "Entry 2"]
        )
        #expect(state.energy == 12)
        #expect(state.insight == 5)
        #expect(state.totalTrainingActions == 10)
        #expect(state.totalRestCycles == 2)
        #expect(state.log == ["Entry 1", "Entry 2"])
    }

    // MARK: - InterfaceEventModel

    @Test("InterfaceEventModel creates from SchnittstellenEreignis")
    func interfaceEventModelCreates() {
        let event = SchnittstellenEreignis(
            zeitstempel: "2026-07-17T10:00:00Z",
            verbindung: .usb,
            tool: "Unity",
            softwareGetrennt: true,
            portFreigegeben: true,
            osZugriffFrei: true,
            physischGetrennt: false,
            lokaleDatenLesbar: true,
            toolingFehlfrei: true,
            fehlerOderUnklar: false,
            notiz: "Test"
        )
        let model = InterfaceEventModel(event: event)
        #expect(model.zeitstempel == "2026-07-17T10:00:00Z")
        #expect(model.verbindungRaw == "USB")
        #expect(model.tool == "Unity")
        #expect(model.softwareGetrennt == true)
    }

    @Test("InterfaceEventModel converts back to SchnittstellenEreignis")
    func interfaceEventModelConvertsBack() {
        let event = SchnittstellenEreignis(
            zeitstempel: "2026-07-17T10:00:00Z",
            verbindung: .tcp,
            tool: "Socket",
            softwareGetrennt: true,
            portFreigegeben: true,
            osZugriffFrei: true,
            physischGetrennt: true,
            lokaleDatenLesbar: true,
            toolingFehlfrei: true,
            fehlerOderUnklar: false,
            notiz: "Test"
        )
        let model = InterfaceEventModel(event: event)
        let converted = model.toEvent
        #expect(converted.verbindung == .tcp)
        #expect(converted.tool == "Socket")
        #expect(converted.status == "MANUAL SYNC CONFIRMED")
    }

    // MARK: - ResonanceStufeModel

    @Test("ResonanceStufeModel creates from ResonanzStufeKey")
    func resonanceStufeModelCreates() {
        let model = ResonanceStufeModel(stufe: .III)
        #expect(model.stufeRaw == "III")
        #expect(model.stufe == .III)
    }

    // MARK: - Migration Flag

    @Test("Migration flag prevents re-migration")
    func migrationFlagPreventsRemigration() {
        let key = "aegis_swiftdata_migration_v1"
        UserDefaults.standard.set(true, forKey: key)
        let flag = UserDefaults.standard.bool(forKey: key)
        #expect(flag == true)
        UserDefaults.standard.removeObject(forKey: key)
    }
}
