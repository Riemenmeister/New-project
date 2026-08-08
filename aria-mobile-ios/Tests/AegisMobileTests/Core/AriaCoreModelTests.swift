import Testing
@testable import AegisMobile

@Suite("AriaCoreModelTests")
struct AriaCoreModelTests {

    // MARK: - Hyperempathy Tests

    @Test("Belastung wird erkannt")
    func belastungWirdErkannt() {
        let analyse = analysiereSignal("Ich habe Angst und Verzweiflung")
        #expect(analyse.polaritaet == .belastend)
        #expect(analyse.menschlichesSignal.contains("Belastung"))
        #expect(analyse.fuehlenBehauptet == false)
    }

    @Test("Aufbau wird erkannt")
    func aufbauWirdErkannt() {
        let analyse = analysiereSignal("Ich will etwas bauen und lernen")
        #expect(analyse.polaritaet == .aufbauend)
        #expect(analyse.sichereAntwortRichtung.contains("strukturieren"))
    }

    @Test("Ambivalent wird erkannt")
    func ambivalentWirdErkannt() {
        let analyse = analysiereSignal("Mein Lebenswerk mit Angst und Wachstum")
        #expect(analyse.polaritaet == .ambivalent)
    }

    @Test("Unbekanntes Signal gibt Unklar")
    func unbekanntesSignalGibtUnklar() {
        let analyse = analysiereSignal("xyz123")
        #expect(analyse.polaritaet == .unklar)
    }

    // MARK: - Interaction Tests

    @Test("Schutz-Modus wird gewaehlt")
    func schutzModusWirdGewaehlt() {
        let antwort = waehleInteraktion("Alles ist kaputt und zerstoert")
        #expect(antwort.modus == .schutz)
        #expect(antwort.grenzen.contains("keine Diagnose"))
    }

    @Test("Aufbau-Modus wird gewaehlt")
    func aufbauModusWirdGewaehlt() {
        let antwort = waehleInteraktion("Modul bauen und implementieren")
        #expect(antwort.modus == .aufbau)
        #expect(antwort.grenzen.contains("keine aktive Geraetesteuerung"))
    }

    @Test("Klaerung-Modus wird gewaehlt")
    func klaerungModusWirdGewaehlt() {
        let antwort = waehleInteraktion("Warum ist das so unklar?")
        #expect(antwort.modus == .klaerung)
    }

    @Test("Konstrukteur-Modus als Fallback")
    func konstrukteurModusAlsFallback() {
        let antwort = waehleInteraktion("Einfach weitermachen")
        #expect(antwort.modus == .konstrukteur)
    }

    // MARK: - Presence Tests

    @Test("Technische Praesenz fuer Labor")
    func technischePraesenzFuerLabor() {
        let form = entwerfePraesenz("labor polymer material")
        #expect(form.ton == .technisch)
        #expect(form.gestaltungsgrenzen.contains("keine sexualisierte Darstellung"))
    }

    @Test("Klare Praesenz fuer Schutz")
    func klarePraesenzFuerSchutz() {
        let form = entwerfePraesenz("schutz grenze stabil")
        #expect(form.ton == .klar)
    }

    @Test("Warm Praesenz als Default")
    func warmPraesenzAlsDefault() {
        let form = entwerfePraesenz("irgendein stichwort")
        #expect(form.ton == .warm)
    }

    // MARK: - Resonance Tests

    @Test("Resonanz Stufe I ist bekannt")
    func resonanzStufeIstBekannt() {
        let stufe = beschreibeStufe(.I)
        #expect(stufe != nil)
        #expect(stufe?.modul == "Modul 13")
        #expect(stufe?.sicherheit.contains("keine Runtime") == true)
    }

    @Test("Alle Resonanzstufen sind vorhanden")
    func alleResonanzstufenSindVorhanden() {
        for stufe in ResonanzStufeKey.allCases {
            let result = beschreibeStufe(stufe)
            #expect(result != nil, "Stufe \(stufe.rawValue) fehlt")
        }
    }

    // MARK: - Enum Tests

    @Test("SchnittstellenStatus hat alle Cases")
    func schnittstellenStatusHatAlleCases() {
        #expect(SchnittstellenStatus.allCases.count == 5)
    }

    @Test("SchutzEntscheidung hat alle Cases")
    func schutzEntscheidungHatAlleCases() {
        #expect(SchutzEntscheidung.allCases.count == 3)
    }

    @Test("Polaritaet hat alle Cases")
    func polaritaetHatAlleCases() {
        #expect(Polaritaet.allCases.count == 4)
    }

    @Test("Interaktionsmodus hat alle Cases")
    func interaktionsmodusHatAlleCases() {
        #expect(Interaktionsmodus.allCases.count == 4)
    }

    @Test("PraesenzTon hat alle Cases")
    func praesenzTonHatAlleCases() {
        #expect(PraesenzTon.allCases.count == 5)
    }

    @Test("ResonanzStufeKey hat alle Cases")
    func resonanzStufeKeyHatAlleCases() {
        #expect(ResonanzStufeKey.allCases.count == 5)
    }
}
