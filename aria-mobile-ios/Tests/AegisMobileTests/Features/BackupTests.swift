import Testing
import Foundation
@testable import AegisMobile

@Suite("BackupArchive Tests")
struct BackupArchiveTests {

    @Test("Default archive is empty")
    func emptyArchive() {
        let archive = BackupArchive.empty
        #expect(archive.importBundles.isEmpty)
        #expect(archive.chatMessages.isEmpty)
        #expect(archive.interfaceEntries.isEmpty)
        #expect(archive.coreEvents.isEmpty)
        #expect(archive.rpgNodes == NodeRPGNode.startingGrid)
        #expect(archive.totalEntries == 64)
    }

    @Test("Archive with data has correct totalEntries")
    func archiveWithData() {
        let archive = BackupArchive(
            importBundles: [.mock],
            chatMessages: [.mock],
            interfaceEntries: [.mock],
            coreEvents: [.mock],
            rpgNodes: [NodeRPGNode(id: 0, coordinate: "A1")]
        )
        #expect(archive.totalEntries == 4)
    }

    @Test("Archive summary shows all types")
    func archiveSummary() {
        let archive = BackupArchive(
            importBundles: [.mock],
            chatMessages: [.mock],
            interfaceEntries: [.mock],
            coreEvents: [.mock]
        )
        let summary = archive.summary
        #expect(summary.contains("1"))
    }

    @Test("Archive summary empty for no data")
    func archiveSummaryEmpty() {
        let archive = BackupArchive()
        let summary = archive.summary
        #expect(summary == String(localized: "backup.summary.empty"))
    }

    @Test("Archive codable roundtrip")
    func codableRoundtrip() throws {
        let archive = BackupArchive(
            importBundles: [.mock],
            chatMessages: [.mock],
            interfaceEntries: [.mock],
            coreEvents: [.mock],
            coreResonanceStufe: .III,
            rpgNodes: [NodeRPGNode(id: 0, coordinate: "A1", strength: 5)],
            rpgEnergy: 10,
            rpgInsight: 3,
            rpgLog: ["Test log entry"],
            rpgTotalTrainingActions: 5,
            rpgTotalRestCycles: 2,
            onboardingComplete: true,
            selectedLanguage: "en"
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(archive)

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode(BackupArchive.self, from: data)

        #expect(decoded.importBundles.count == 1)
        #expect(decoded.chatMessages.count == 1)
        #expect(decoded.interfaceEntries.count == 1)
        #expect(decoded.coreEvents.count == 1)
        #expect(decoded.coreResonanceStufe == .III)
        #expect(decoded.rpgNodes.count == 1)
        #expect(decoded.rpgNodes[0].strength == 5)
        #expect(decoded.rpgEnergy == 10)
        #expect(decoded.rpgInsight == 3)
        #expect(decoded.rpgLog == ["Test log entry"])
        #expect(decoded.rpgTotalTrainingActions == 5)
        #expect(decoded.rpgTotalRestCycles == 2)
        #expect(decoded.onboardingComplete == true)
        #expect(decoded.selectedLanguage == "en")
    }

    @Test("Archive version is 1.0")
    func archiveVersion() {
        let archive = BackupArchive()
        #expect(archive.version == "1.0")
    }

    @Test("Archive has appName")
    func archiveAppName() {
        let archive = BackupArchive()
        #expect(archive.appName == "AEGIS Mobile")
    }
}

@Suite("BackupManager Tests")
struct BackupManagerTests {

    @Test("Create archive from stores")
    @MainActor
    func createArchive() {
        let manager = BackupManager()
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        let archive = manager.createArchive(
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore,
            onboardingComplete: true,
            selectedLanguage: "de"
        )

        #expect(archive.appName == "AEGIS Mobile")
        #expect(archive.version == "1.0")
        #expect(archive.onboardingComplete == true)
        #expect(archive.selectedLanguage == "de")
    }

    @Test("Export to data succeeds")
    @MainActor
    func exportToData() throws {
        let manager = BackupManager()
        let archive = BackupArchive(
            chatMessages: [.mock],
            rpgNodes: [NodeRPGNode(id: 0, coordinate: "A1")]
        )
        let data = try manager.exportToData(archive)
        #expect(!data.isEmpty)
    }

    @Test("Export to temp file creates file")
    @MainActor
    func exportToTempFile() throws {
        let manager = BackupManager()
        let archive = BackupArchive(chatMessages: [.mock])
        let url = try manager.exportToTempFile(archive)
        #expect(FileManager.default.fileExists(atPath: url.path))
        #expect(url.pathExtension == "aegis")
        #expect(manager.lastBackupDate != nil)
        #expect(manager.lastBackupEntryCount > 0)
    }

    @Test("Import from data succeeds")
    @MainActor
    func importFromData() throws {
        let manager = BackupManager()
        let archive = BackupArchive(
            importBundles: [.mock],
            chatMessages: [.mock],
            interfaceEntries: [.mock],
            coreEvents: [.mock],
            coreResonanceStufe: .II,
            rpgNodes: [NodeRPGNode(id: 0, coordinate: "A1", strength: 7)],
            rpgEnergy: 14,
            onboardingComplete: true,
            selectedLanguage: "en"
        )

        let data = try manager.exportToData(archive)
        let imported = try manager.importFromData(data)

        #expect(imported.importBundles.count == 1)
        #expect(imported.chatMessages.count == 1)
        #expect(imported.interfaceEntries.count == 1)
        #expect(imported.coreEvents.count == 1)
        #expect(imported.coreResonanceStufe == .II)
        #expect(imported.rpgNodes[0].strength == 7)
        #expect(imported.rpgEnergy == 14)
        #expect(imported.onboardingComplete == true)
        #expect(imported.selectedLanguage == "en")
    }

    @Test("Import empty data throws")
    @MainActor
    func importEmptyData() {
        let manager = BackupManager()
        #expect(throws: BackupError.emptyData) {
            _ = try manager.importFromData(Data())
        }
    }

    @Test("Import invalid data throws")
    @MainActor
    func importInvalidData() {
        let manager = BackupManager()
        let invalidData = "not json".data(using: .utf8)!
        #expect(throws: DecodingError.self) {
            _ = try manager.importFromData(invalidData)
        }
    }

    @Test("Validate empty archive shows warning")
    @MainActor
    func validateEmptyArchive() {
        let manager = BackupManager()
        let archive = BackupArchive()
        let issues = manager.validateArchive(archive)
        #expect(issues.contains { $0.isWarning })
    }

    @Test("Validate archive with invalid energy")
    @MainActor
    func validateInvalidEnergy() {
        let manager = BackupManager()
        let archive = BackupArchive(rpgEnergy: -5)
        let issues = manager.validateArchive(archive)
        #expect(issues.contains { $0 == .invalidEnergy })
    }

    @Test("Validate archive with invalid node strength")
    @MainActor
    func validateInvalidNodeStrength() {
        let manager = BackupManager()
        let node = NodeRPGNode(id: 0, coordinate: "A1", strength: 15)
        let archive = BackupArchive(rpgNodes: [node])
        let issues = manager.validateArchive(archive)
        #expect(issues.contains { $0 == .invalidNodeStrength(0) })
    }

    @Test("Validate good archive shows no issues")
    @MainActor
    func validateGoodArchive() {
        let manager = BackupManager()
        let archive = BackupArchive(rpgEnergy: 12)
        let issues = manager.validateArchive(archive)
        #expect(issues.isEmpty)
    }

    @Test("Restore populates all stores")
    @MainActor
    func restorePopulatesStores() {
        let manager = BackupManager()
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        let archive = BackupArchive(
            importBundles: [.mock],
            chatMessages: [.mock],
            interfaceEntries: [.mock],
            coreEvents: [.mock],
            coreResonanceStufe: .IV,
            rpgNodes: [NodeRPGNode(id: 0, coordinate: "A1", strength: 8)],
            rpgEnergy: 10,
            rpgInsight: 5,
            rpgLog: ["Restored log"],
            rpgTotalTrainingActions: 3,
            rpgTotalRestCycles: 1
        )

        manager.restore(
            archive,
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore
        )

        #expect(interfaceStore.entries.count == 1)
        #expect(coreStore.interfaceEreignisse.count == 1)
        #expect(coreStore.selectedResonanzStufe == .IV)
        #expect(rpgStore.nodes.count == 1)
        #expect(rpgStore.nodes[0].strength == 8)
        #expect(rpgStore.energy == 10)
        #expect(rpgStore.insight == 5)
        #expect(rpgStore.log == ["Restored log"])
        #expect(rpgStore.totalTrainingActions == 3)
        #expect(rpgStore.totalRestCycles == 1)
        #expect(manager.lastRestoreDate != nil)
    }

    @Test("BackupValidationIssue descriptions are localized")
    func validationDescriptions() {
        let empty = BackupValidationIssue.emptyArchive
        let energy = BackupValidationIssue.invalidEnergy
        let node = BackupValidationIssue.invalidNodeStrength(5)

        #expect(!empty.description.isEmpty)
        #expect(!energy.description.isEmpty)
        #expect(!node.description.isEmpty)
        #expect(empty.id == "emptyArchive")
        #expect(energy.id == "invalidEnergy")
        #expect(node.id == "node_5")
    }

    @Test("BackupError descriptions are localized")
    func errorDescriptions() {
        #expect(!BackupError.emptyData.localizedDescription.isEmpty)
        #expect(!BackupError.invalidArchive.localizedDescription.isEmpty)
        #expect(!BackupError.encodingFailed.localizedDescription.isEmpty)
        #expect(!BackupError.fileNotFound.localizedDescription.isEmpty)
    }
}

// MARK: - Mock Data

private extension AegisImportBundle {
    static let mock = AegisImportBundle(
        sourceName: "Test Source",
        source: .manual,
        hosts: [HostSnapshot.mock],
        predictiveAlerts: [PredictiveAlert.mock]
    )
}

private extension HostSnapshot {
    static let mock = HostSnapshot(
        hostname: "test-host",
        timestamp: "2026-01-01T00:00:00Z",
        score: 85,
        errors: 1,
        warnings: 2,
        durationMs: 150,
        severity: .normal
    )
}

private extension PredictiveAlert {
    static let mock = PredictiveAlert(
        id: UUID(),
        message: "Test alert",
        severity: .notice,
        predictedAt: Date(),
        source: "test"
    )
}

private extension AriaChatMessage {
    static let mock = AriaChatMessage(
        role: .user,
        text: "Test message"
    )
}

private extension InterfaceShutdownEntry {
    static let mock: InterfaceShutdownEntry = {
        var draft = InterfaceShutdownDraft()
        draft.kind = .usb
        draft.toolName = "Test Tool"
        draft.softwareDisconnected = true
        draft.portReleased = true
        draft.osAccessClear = true
        draft.physicallyDisconnected = true
        draft.localDataReadable = true
        draft.toolingHealthy = true
        draft.notes = "Test entry"
        return InterfaceShutdownEntry(draft: draft)
    }()
}

private extension SchnittstellenEreignis {
    static let mock = SchnittstellenEreignis(
        zeitstempel: "2026-01-01T00:00:00Z",
        verbindung: .usb,
        tool: "Test",
        softwareGetrennt: true,
        portFreigegeben: true,
        osZugriffFrei: true,
        physischGetrennt: true,
        lokaleDatenLesbar: true,
        toolingFehlfrei: true,
        fehlerOderUnklar: false,
        notiz: "Test"
    )
}
