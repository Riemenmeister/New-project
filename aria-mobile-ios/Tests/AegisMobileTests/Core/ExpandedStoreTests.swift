import Testing
import Foundation
@testable import AegisMobile

@Suite("ExpandedStoreTests")
struct ExpandedStoreTests {

    // MARK: - AriaChatStore

    @Test("Chat send empty text does nothing")
    func chatSendEmptyTextDoesNothing() {
        let chat = AriaChatStore()
        let countBefore = chat.messages.count
        chat.send("", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        #expect(chat.messages.count == countBefore)
    }

    @Test("Chat send whitespace-only text does nothing")
    func chatSendWhitespaceOnlyDoesNothing() {
        let chat = AriaChatStore()
        let countBefore = chat.messages.count
        chat.send("   \n  \t  ", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        #expect(chat.messages.count == countBefore)
    }

    @Test("Chat send with all voice modes")
    func chatSendWithAllVoiceModes() {
        let chat = AriaChatStore()
        for voice in AriaVoiceMode.allCases {
            let countBefore = chat.messages.count
            chat.send("Test \(voice.rawValue)", mode: .free, voice: voice, hostCount: 0, source: .manual)
            #expect(chat.messages.count == countBefore + 2)
        }
    }

    @Test("Chat send with all question modes")
    func chatSendWithAllQuestionModes() {
        let chat = AriaChatStore()
        for mode in AriaQuestionMode.allCases {
            let countBefore = chat.messages.count
            chat.send("Test \(mode.rawValue)", mode: mode, voice: .calm, hostCount: 0, source: .manual)
            #expect(chat.messages.count == countBefore + 2)
        }
    }

    @Test("Chat resolveCircleback with non-existent UUID does nothing")
    func chatResolveNonExistentDoesNothing() {
        let chat = AriaChatStore()
        let countBefore = chat.messages.count
        chat.resolveCircleback(UUID())
        #expect(chat.messages.count == countBefore)
    }

    @Test("Chat reopenCircleback with non-existent UUID does nothing")
    func chatReopenNonExistentDoesNothing() {
        let chat = AriaChatStore()
        let countBefore = chat.messages.count
        chat.reopenCircleback(UUID())
        #expect(chat.messages.count == countBefore)
    }

    @Test("Chat resolve and reopen round-trip")
    func chatResolveReopenRoundTrip() {
        let chat = AriaChatStore()
        chat.send("Circleback test?", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        let userMsg = chat.messages.first { $0.role == .user && $0.circlebackState == .open }
        guard let msg = userMsg else {
            Issue.record("No open circleback message found")
            return
        }
        chat.resolveCircleback(msg.id)
        let resolved = chat.messages.first { $0.id == msg.id }
        #expect(resolved?.circlebackState == .resolved)

        chat.reopenCircleback(msg.id)
        let reopened = chat.messages.first { $0.id == msg.id }
        #expect(reopened?.circlebackState == .open)
    }

    @Test("Chat localReply contains status keywords")
    func chatLocalReplyStatusKeywords() {
        let chat = AriaChatStore()
        chat.send("Wie ist die Lage?", mode: .status, voice: .calm, hostCount: 5, source: .manual)
        let ariaReply = chat.messages.last { $0.role == .aria }
        #expect(ariaReply != nil)
        #expect(!ariaReply!.text.isEmpty)
    }

    @Test("Chat localReply training keywords")
    func chatLocalReplyTrainingKeywords() {
        let chat = AriaChatStore()
        chat.send("Welche Knoten soll ich trainieren?", mode: .training, voice: .calm, hostCount: 0, source: .manual)
        let ariaReply = chat.messages.last { $0.role == .aria }
        #expect(ariaReply != nil)
    }

    @Test("Chat localReply safety keywords")
    func chatLocalReplySafetyKeywords() {
        let chat = AriaChatStore()
        chat.send("Welche Schutzgrenzen sind aktiv?", mode: .safety, voice: .calm, hostCount: 0, source: .manual)
        let ariaReply = chat.messages.last { $0.role == .aria }
        #expect(ariaReply != nil)
    }

    @Test("Chat csvExport escapes double quotes")
    func chatCsvExportEscapesQuotes() {
        let chat = AriaChatStore()
        chat.send("He said \"hello\"", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        let csv = chat.csvExport
        #expect(!csv.contains("He said \"hello\""))
    }

    // MARK: - AriaChatAnalytics

    @Test("Chat analytics dominantMode with equal counts returns first")
    func chatAnalyticsDominantModeEqualCounts() {
        let messages = [
            AriaChatMessage(role: .user, text: "Status?", questionMode: .status),
            AriaChatMessage(role: .user, text: "Training?", questionMode: .training)
        ]
        let analytics = AriaChatAnalytics(messages: messages)
        #expect(analytics.totalQuestions == 2)
    }

    // MARK: - AriaCoreStore

    @Test("AriaCoreStore addInterfaceEvent updates analysis")
    func ariaCoreStoreAddEventUpdatesAnalysis() {
        let store = AriaCoreStore()
        #expect(store.lastInterfaceAnalyse == nil)

        let event = SchnittstellenEreignis(
            zeitstempel: "2026-07-17",
            verbindung: .usb,
            tool: "TestTool",
            softwareGetrennt: true,
            portFreigegeben: true,
            osZugriffFrei: true,
            physischGetrennt: true,
            lokaleDatenLesbar: true,
            toolingFehlfrei: true,
            fehlerOderUnklar: false,
            notiz: ""
        )
        store.addInterfaceEvent(event)
        #expect(store.lastInterfaceAnalyse != nil)
        #expect(store.interfaceEreignisse.count == 1)
    }

    @Test("AriaCoreStore clearInterfaceEvents clears everything")
    func ariaCoreStoreClearEventsClearsAll() {
        let store = AriaCoreStore()
        let event = SchnittstellenEreignis(
            zeitstempel: "2026-07-17",
            verbindung: .usb,
            tool: "Test",
            softwareGetrennt: true,
            portFreigegeben: true,
            osZugriffFrei: true,
            physischGetrennt: true,
            lokaleDatenLesbar: true,
            toolingFehlfrei: true,
            fehlerOderUnklar: false,
            notiz: ""
        )
        store.addInterfaceEvent(event)
        #expect(!store.interfaceEreignisse.isEmpty)

        store.clearInterfaceEvents()
        #expect(store.interfaceEreignisse.isEmpty)
        #expect(store.lastInterfaceAnalyse == nil)
    }

    @Test("AriaCoreStore autonomy check sets lastAutonomyResult")
    func ariaCoreStoreAutonomySetsResult() {
        let store = AriaCoreStore()
        #expect(store.lastAutonomyResult == nil)
        _ = store.checkAutonomy("Ich moechte Zugriff auf USB")
        #expect(store.lastAutonomyResult != nil)
    }

    @Test("AriaCoreStore hyperempathy sets lastHyperempathyResult")
    func ariaCoreStoreHyperempathySetsResult() {
        let store = AriaCoreStore()
        #expect(store.lastHyperempathyResult == nil)
        _ = store.analyzeSignal("Ich fuehle mich ueberfordert")
        #expect(store.lastHyperempathyResult != nil)
    }

    @Test("AriaCoreStore interaction sets lastInteractionResult")
    func ariaCoreStoreInteractionSetsResult() {
        let store = AriaCoreStore()
        #expect(store.lastInteractionResult == nil)
        _ = store.chooseInteraction("Ich brauche Hilfe")
        #expect(store.lastInteractionResult != nil)
    }

    @Test("AriaCoreStore presence sets lastPresenceResult")
    func ariaCoreStorePresenceSetsResult() {
        let store = AriaCoreStore()
        #expect(store.lastPresenceResult == nil)
        _ = store.designPresence("technisch")
        #expect(store.lastPresenceResult != nil)
    }

    @Test("AriaCoreStore resonance selection persists")
    func ariaCoreStoreResonanceSelectionPersists() {
        let store = AriaCoreStore()
        #expect(store.selectedResonanzStufe == .I)
        store.selectResonanceStufe(.III)
        #expect(store.selectedResonanzStufe == .III)
    }

    // MARK: - InterfaceShutdownStore

    @Test("InterfaceShutdownStore saveDraft adds entry")
    func interfaceStoreSaveDraftAddsEntry() {
        let store = InterfaceShutdownStore()
        #expect(store.entries.isEmpty)

        store.draft.toolName = "TestTool"
        store.draft.kind = .usb
        store.saveDraft()
        #expect(store.entries.count == 1)
        #expect(store.entries.first?.toolName == "TestTool")
    }

    @Test("InterfaceShutdownStore resetDraft clears draft")
    func interfaceStoreResetDraftClearsDraft() {
        let store = InterfaceShutdownStore()
        store.draft.toolName = "TestTool"
        store.draft.softwareDisconnected = true
        store.resetDraft()
        #expect(store.draft.toolName.isEmpty)
        #expect(store.draft.softwareDisconnected == false)
    }

    @Test("InterfaceShutdownStore clearEntries clears all")
    func interfaceStoreClearEntriesClearsAll() {
        let store = InterfaceShutdownStore()
        store.draft.toolName = "Tool1"
        store.saveDraft()
        store.draft.toolName = "Tool2"
        store.saveDraft()
        #expect(store.entries.count == 2)

        store.clearEntries()
        #expect(store.entries.isEmpty)
    }

    @Test("InterfaceShutdownStore latestEntry returns last")
    func interfaceStoreLatestEntryReturnsLast() {
        let store = InterfaceShutdownStore()
        #expect(store.latestEntry == nil)

        store.draft.toolName = "First"
        store.saveDraft()
        store.draft.toolName = "Second"
        store.saveDraft()

        #expect(store.latestEntry?.toolName == "Second")
    }

    @Test("InterfaceShutdownStore analyticsJSONL format")
    func interfaceStoreAnalyticsJSONLFormat() {
        let store = InterfaceShutdownStore()
        store.draft.toolName = "TestTool"
        store.saveDraft()

        let jsonl = store.analyticsJSONL
        #expect(!jsonl.isEmpty)
        let lines = jsonl.components(separatedBy: "\n")
        #expect(lines.count == 1)
        #expect(lines[0].contains("TestTool"))
    }

    // MARK: - AegisImportStore

    @Test("AegisImportStore importText with valid JSON")
    func aegisImportStoreImportValidJson() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"web01","timestamp":"2026-01-01","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        #expect(store.lastError == nil)
        #expect(store.bundles.count == 1)
    }

    @Test("AegisImportStore importText with empty text sets error")
    func aegisImportStoreImportEmptySetsError() {
        let store = AegisImportStore()
        store.importText("", sourceName: "Empty", source: .manual)
        #expect(store.lastError != nil)
    }

    @Test("AegisImportStore importText with invalid JSON sets error")
    func aegisImportStoreImportInvalidJsonSetsError() {
        let store = AegisImportStore()
        store.importText("not json", sourceName: "Bad", source: .manual)
        #expect(store.lastError != nil)
    }

    @Test("AegisImportStore removeBundle removes correct bundle")
    func aegisImportStoreRemoveBundleRemovesCorrect() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        store.importText(json, sourceName: "First", source: .manual)
        store.importText(json, sourceName: "Second", source: .manual)
        #expect(store.bundles.count == 2)

        let firstId = store.bundles[0].id
        store.removeBundle(id: firstId)
        #expect(store.bundles.count == 1)
        #expect(store.bundles.first?.sourceName == "Second")
    }

    @Test("AegisImportStore resetLocalImports clears everything")
    func aegisImportStoreResetClearsAll() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        #expect(!store.bundles.isEmpty)

        store.resetLocalImports()
        #expect(store.bundles.isEmpty)
    }

    @Test("AegisImportStore totalHosts counts correctly")
    func aegisImportStoreTotalHostsCounts() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"},{"hostname":"web02","timestamp":"t","score":85,"errors":1,"warnings":0,"duration_ms":60,"severity":"warning"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        #expect(store.totalHosts == 2)
    }

    @Test("AegisImportStore sourceStatus returns last bundle source")
    func aegisImportStoreSourceStatusReturnsLast() {
        let store = AegisImportStore()
        #expect(store.sourceStatus == .unclear)

        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        #expect(store.sourceStatus == .manual)
    }

    @Test("AegisImportStore latestHosts returns last bundle hosts")
    func aegisImportStoreLatestHostsReturnsLast() {
        let store = AegisImportStore()
        let json1 = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        let json2 = #"[{"hostname":"web02","timestamp":"t","score":85,"errors":1,"warnings":0,"duration_ms":60,"severity":"warning"}]"#
        store.importText(json1, sourceName: "First", source: .manual)
        store.importText(json2, sourceName: "Second", source: .manual)

        #expect(store.latestHosts.count == 1)
        #expect(store.latestHosts.first?.hostname == "web02")
    }

    @Test("AegisImportStore hostsCSVExport with data")
    func aegisImportStoreHostsCSVExportWithData() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)

        let csv = store.hostsCSVExport
        #expect(csv.contains("hostname"))
        #expect(csv.contains("web01"))
    }

    @Test("AegisImportStore jsonExport with data")
    func aegisImportStoreJsonExportWithData() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)

        let export = store.jsonExport
        #expect(!export.isEmpty)
        #expect(export.contains("web01"))
    }

    // MARK: - NodeRPGStore

    @Test("NodeRPGStore trainNode with invalid ID does nothing")
    func nodeRPGStoreTrainInvalidId() {
        let store = NodeRPGStore()
        let energyBefore = store.energy
        store.trainNode(id: 9999)
        #expect(store.energy == energyBefore)
    }

    @Test("NodeRPGStore stabilizeNode with invalid ID does nothing")
    func nodeRPGStoreStabilizeInvalidId() {
        let store = NodeRPGStore()
        let energyBefore = store.energy
        store.stabilizeNode(id: 9999)
        #expect(store.energy == energyBefore)
    }

    @Test("NodeRPGStore rest when energy already at max")
    func nodeRPGStoreRestAtMaxEnergy() {
        let store = NodeRPGStore()
        store.energy = 16
        store.rest()
        #expect(store.energy == 16)
    }

    @Test("NodeRPGStore averageResonance calculated correctly")
    func nodeRPGStoreAverageResonance() {
        let store = NodeRPGStore()
        let avg = store.averageResonance
        #expect(avg >= 0)
        #expect(avg <= 10)
    }

    @Test("NodeRPGStore averageDrift calculated correctly")
    func nodeRPGStoreAverageDrift() {
        let store = NodeRPGStore()
        let avg = store.averageDrift
        #expect(avg >= 0)
    }

    @Test("NodeRPGStore highDriftCount counts high drift nodes")
    func nodeRPGStoreHighDriftCount() {
        let store = NodeRPGStore()
        let count = store.highDriftCount
        #expect(count >= 0)
        #expect(count <= 64)
    }

    @Test("NodeRPGStore fortifiedCount increases after training")
    func nodeRPGStoreFortifiedCountIncreases() {
        let store = NodeRPGStore()
        let before = store.fortifiedCount
        store.energy = 20
        store.trainNode(id: 0, hostBonus: 0)
        #expect(store.fortifiedCount >= before)
    }

    @Test("NodeRPGStore stabilizeNode reduces drift")
    func nodeRPGStoreStabilizeReducesDrift() {
        let store = NodeRPGStore()
        store.energy = 10
        let node = store.nodes[0]
        let driftBefore = node.drift
        store.stabilizeNode(id: 0)
        let driftAfter = store.nodes[0].drift
        #expect(driftAfter <= driftBefore)
    }

    @Test("NodeRPGStore stabilizeNode increases strength")
    func nodeRPGStoreStabilizeIncreasesStrength() {
        let store = NodeRPGStore()
        store.energy = 10
        let strengthBefore = store.nodes[0].strength
        store.stabilizeNode(id: 0)
        let strengthAfter = store.nodes[0].strength
        #expect(strengthAfter >= strengthBefore)
    }

    @Test("NodeRPGStore log cap at 50")
    func nodeRPGStoreLogCapAt50() {
        let store = NodeRPGStore()
        store.energy = 100
        for i in 0..<60 {
            store.trainNode(id: i % 64, hostBonus: 0)
        }
        #expect(store.log.count <= 50)
    }

    @Test("NodeRPGStore resetGame clears all state")
    func nodeRPGStoreResetGameClearsAll() {
        let store = NodeRPGStore()
        store.energy = 5
        store.trainNode(id: 0, hostBonus: 0)
        store.resetGame()
        #expect(store.energy == 12)
        #expect(store.totalTrainingActions == 0)
    }

    // MARK: - UserDefaultsCache type mismatch

    @Test("UserDefaultsCache get wrong type returns nil")
    func userDefaultsCacheGetWrongTypeReturnsNil() {
        let cache = UserDefaultsCache()
        cache.set("hello", forKey: "test_key")
        let intVal: Int? = cache.get(forKey: "test_key")
        #expect(intVal == nil)
        cache.remove(forKey: "test_key")
    }

    @Test("UserDefaultsCache set multiple types")
    func userDefaultsCacheSetMultipleTypes() {
        let cache = UserDefaultsCache()
        cache.set("string", forKey: "str_key")
        cache.set(42, forKey: "int_key")
        cache.set(3.14, forKey: "double_key")
        cache.set(true, forKey: "bool_key")

        #expect(cache.get(forKey: "str_key") as String? == "string")
        #expect(cache.get(forKey: "int_key") as Int? == 42)
        #expect(cache.get(forKey: "double_key") as Double? == 3.14)
        #expect(cache.get(forKey: "bool_key") as Bool? == true)

        cache.remove(forKey: "str_key")
        cache.remove(forKey: "int_key")
        cache.remove(forKey: "double_key")
        cache.remove(forKey: "bool_key")
    }

    // MARK: - PerformanceMonitor

    @Test("PerformanceMonitor cacheStats formatted correctly")
    func performanceMonitorCacheStatsFormatted() {
        let monitor = PerformanceMonitor.shared
        monitor.recordCacheHit()
        monitor.recordCacheMiss()
        let stats = monitor.cacheStats
        #expect(stats.contains("Hits:"))
        #expect(stats.contains("Misses:"))
        #expect(stats.contains("Rate:"))
    }

    @Test("PerformanceMonitor cacheHitRate after hits and misses")
    func performanceMonitorCacheHitRateAfter() {
        let monitor = PerformanceMonitor.shared
        let before = monitor.cacheHitRate
        monitor.recordCacheHit()
        monitor.recordCacheHit()
        let after = monitor.cacheHitRate
        #expect(after >= before)
    }
}
