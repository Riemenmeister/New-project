import Testing
@testable import AegisMobile

@Suite("UnifiedDashboardTests")
struct UnifiedDashboardTests {

    // MARK: - Import Store Stats

    @Test("Import store starts empty")
    func importStoreStartsEmpty() async {
        let store = await AegisImportStore()
        #expect(store.bundles.isEmpty)
        #expect(store.totalHosts == 0)
        #expect(store.totalAlerts == 0)
    }

    @Test("Import store isPersisted returns false when empty")
    func importStoreIsPersistedFalseWhenEmpty() async {
        let store = await AegisImportStore()
        #expect(store.isPersisted == false)
    }

    // MARK: - Chat Store Stats

    @Test("Chat store has seed messages")
    func chatStoreHasSeedMessages() async {
        let store = await AriaChatStore()
        #expect(store.messages.count >= 1)
    }

    @Test("Chat analytics returns valid data")
    func chatAnalyticsReturnsValidData() async {
        let store = await AriaChatStore()
        let analytics = await store.analytics
        #expect(analytics.totalQuestions >= 0)
        #expect(analytics.openQuestions >= 0)
        #expect(analytics.resolvedQuestions >= 0)
    }

    // MARK: - Interface Store Stats

    @Test("Interface store starts empty")
    func interfaceStoreStartsEmpty() async {
        let store = await InterfaceShutdownStore()
        #expect(store.entries.isEmpty)
    }

    @Test("Interface store isPersisted returns false when empty")
    func interfaceStoreIsPersistedFalseWhenEmpty() async {
        let store = await InterfaceShutdownStore()
        #expect(store.isPersisted == false)
    }

    // MARK: - Aria Core Store Stats

    @Test("Core store starts with default resonance")
    func coreStoreStartsWithDefaultResonance() async {
        let store = await AriaCoreStore()
        #expect(store.selectedResonanzStufe == .I)
    }

    @Test("Core store autonomy check returns valid result")
    func coreStoreAutonomyCheckReturnsValidResult() async {
        let store = await AriaCoreStore()
        let result = await store.checkAutonomy("Test")
        #expect(result.entscheidung == .erlaubt)
    }

    @Test("Core store hyperempathy returns valid polarity")
    func coreStoreHyperempathyReturnsValidPolarity() async {
        let store = await AriaCoreStore()
        let result = await store.analyzeSignal("Das ist schoen")
        #expect(result.polaritaet == .aufbauend || result.polaritaet == .unklar)
    }

    // MARK: - RPG Store Stats

    @Test("RPG store starts with default values")
    func rpgStoreStartsWithDefaultValues() async {
        let store = await NodeRPGStore()
        #expect(store.energy >= 0)
        #expect(store.totalTrainingActions == 0)
        #expect(store.nodes.count == 64)
    }

    @Test("RPG store fortified count is valid")
    func rpgStoreFortifiedCountIsValid() async {
        let store = await NodeRPGStore()
        #expect(store.fortifiedCount >= 0)
        #expect(store.fortifiedCount <= 64)
    }

    // MARK: - Export Availability

    @Test("Chat CSV export is non-empty")
    func chatCSVExportIsNonEmpty() async {
        let store = await AriaChatStore()
        let csv = await store.csvExport
        #expect(!csv.isEmpty)
        #expect(csv.contains("id,role,text"))
    }

    @Test("Import hosts CSV export header correct")
    func importHostsCSVExportHeaderCorrect() async {
        let store = await AegisImportStore()
        let csv = await store.hostsCSVExport
        #expect(csv.contains("bundle,source,hostname"))
    }
}
