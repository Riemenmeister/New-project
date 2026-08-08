import Testing
@testable import AegisMobile

@Suite("AriaCoreStoreTests")
struct AriaCoreStoreTests {

    // MARK: - Interface Guard Integration

    @Test("Classify live USB signal gives stoppen")
    func classifyLiveUSBSignalGivesStoppen() async {
        let store = await AriaCoreStore()
        let ergebnis = await store.classifyInterfaceSignal("Unity livewerte USB Serial stoppen")
        await #expect(ergebnis.status == .stoppen)
    }

    @Test("Classify uncertain signal gives halten")
    func classifyUncertainSignalGivesHalten() async {
        let store = await AriaCoreStore()
        let ergebnis = await store.classifyInterfaceSignal("COM Port offen Fehler")
        await #expect(ergebnis.status == .halten)
    }

    @Test("Classify confirmed signal gives bestaetigt")
    func classifyConfirmedSignalGivesBestaetigt() async {
        let store = await AriaCoreStore()
        let ergebnis = await store.classifyInterfaceSignal("MANUAL SYNC CONFIRMED Kabel ab", manuellBestaetigt: true)
        await #expect(ergebnis.status == .bestaetigt)
    }

    @Test("Classify empty signal gives bereit")
    func classifyEmptySignalGivesBereit() async {
        let store = await AriaCoreStore()
        let ergebnis = await store.classifyInterfaceSignal("")
        await #expect(ergebnis.status == .bereit)
    }

    // MARK: - Autonomy Guard Integration

    @Test("Check autonomy blocks sexualization")
    func checkAutonomyBlocksSexualization() async {
        let store = await AriaCoreStore()
        let ergebnis = await store.checkAutonomy("Aria Sexualitaet")
        await #expect(ergebnis.entscheidung == .blockieren)
    }

    @Test("Check autonomy redirects device control")
    func checkAutonomyRedirectsDeviceControl() async {
        let store = await AriaCoreStore()
        let ergebnis = await store.checkAutonomy("smartphone steuern")
        await #expect(ergebnis.entscheidung == .umlenken)
    }

    @Test("Check autonomy allows safe request")
    func checkAutonomyAllowsSafeRequest() async {
        let store = await AriaCoreStore()
        let ergebnis = await store.checkAutonomy("Lokalen Import durchfuehren")
        await #expect(ergebnis.entscheidung == .erlaubt)
    }

    // MARK: - Hyperempathy Integration

    @Test("Analyze distress signal")
    func analyzeDistressSignal() async {
        let store = await AriaCoreStore()
        let analyse = await store.analyzeSignal("Ich habe Angst und Druck")
        await #expect(analyse.polaritaet == .belastend)
    }

    @Test("Analyze constructive signal")
    func analyzeConstructiveSignal() async {
        let store = await AriaCoreStore()
        let analyse = await store.analyzeSignal("Etwas bauen und lernen")
        await #expect(analyse.polaritaet == .aufbauend)
    }

    // MARK: - Interaction Integration

    @Test("Choose protection interaction")
    func chooseProtectionInteraction() async {
        let store = await AriaCoreStore()
        let antwort = await store.chooseInteraction("Alles ist kaputt")
        await #expect(antwort.modus == .schutz)
    }

    @Test("Choose construction interaction")
    func chooseConstructionInteraction() async {
        let store = await AriaCoreStore()
        let antwort = await store.chooseInteraction("Weiter bauen und implementieren")
        await #expect(antwort.modus == .aufbau)
    }

    // MARK: - Presence Integration

    @Test("Design technical presence")
    func designTechnicalPresence() async {
        let store = await AriaCoreStore()
        let form = await store.designPresence("labor polymer")
        await #expect(form.ton == .technisch)
    }

    @Test("Design clear presence")
    func designClearPresence() async {
        let store = await AriaCoreStore()
        let form = await store.designPresence("schutz grenze")
        await #expect(form.ton == .klar)
    }

    // MARK: - Resonance Integration

    @Test("Select resonance stufe III")
    func selectResonanceStufeIII() async {
        let store = await AriaCoreStore()
        await store.selectResonanceStufe(.III)
        let stufe = await store.currentResonanceStufe
        await #expect(stufe?.modul == "Modul 15")
    }

    @Test("Current resonance stufe defaults to I")
    func currentResonanceStufeDefaultsToI() async {
        let store = await AriaCoreStore()
        let stufe = await store.currentResonanceStufe
        await #expect(stufe?.modul == "Modul 13")
    }

    // MARK: - Persistence

    @Test("isPersisted is false initially")
    func isPersistedIsFalseInitially() async {
        let store = await AriaCoreStore()
        let persisted = await store.isPersisted
        #expect(persisted == false)
    }
}
