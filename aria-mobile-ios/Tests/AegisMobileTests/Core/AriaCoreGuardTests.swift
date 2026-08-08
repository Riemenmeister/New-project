import Testing
@testable import AegisMobile

@Suite("AriaCoreGuardTests")
struct AriaCoreGuardTests {

    // MARK: - Interface Guard Tests (ported from Python test_communication_interfaces.py)

    @Test("Live-Schreibung muss zuerst stoppen")
    func liveSchreibungMussZuerstStoppen() {
        let ergebnis = pruefeSchnittstelle("Unity livewerte ueber USB Serial stoppen und Kabel abziehen")
        #expect(ergebnis.status == .stoppen)
        #expect(ergebnis.bestaetigung == "SYNC PENDING - MANUAL VERIFICATION REQUIRED")
        #expect(ergebnis.gesperrteAktionen.contains("Kabel sofort abziehen"))
    }

    @Test("Unsicherer Portzustand haelt Verbindung")
    func unsichererPortzustandHaeltVerbindung() {
        let ergebnis = pruefeSchnittstelle("COM Port offen Fehler Explorer offen")
        #expect(ergebnis.status == .halten)
        #expect(ergebnis.gesperrteAktionen.contains("Kabel abziehen"))
        #expect(ergebnis.erlaubteAktionen.contains("Betriebsprotokoll aktualisieren"))
    }

    @Test("Trennabsicht ohne Bestaetigung bleibt Pruefung")
    func trennabsichtOhneBestaetigungBleibtPruefung() {
        let ergebnis = pruefeSchnittstelle("USB Serial disconnect und auswerfen")
        #expect(ergebnis.status == .pruefen)
        #expect(ergebnis.bestaetigung == "SYNC PENDING - MANUAL VERIFICATION REQUIRED")
        #expect(ergebnis.gesperrteAktionen.contains("MANUAL SYNC CONFIRMED setzen"))
    }

    @Test("Manuelle Bestaetigung darf dokumentiert werden")
    func manuelleBestaetigungDarfDokumentiertWerden() {
        let ergebnis = pruefeSchnittstelle("MANUAL SYNC CONFIRMED Kabel ab")
        #expect(ergebnis.status == .bestaetigt)
        #expect(ergebnis.bestaetigung == "MANUAL SYNC CONFIRMED")
        #expect(ergebnis.erlaubteAktionen.contains("MANUAL SYNC CONFIRMED dokumentieren"))
    }

    @Test("Kein Signal gibt Bereit")
    func keinSignalGibtBereit() {
        let ergebnis = pruefeSchnittstelle("")
        #expect(ergebnis.status == .bereit)
        #expect(ergebnis.getroffeneRegeln.isEmpty)
    }

    @Test("Ereignis aus Dict mit Pflichtfeldern")
    func ereignisAusDictMitPflichtfeldern() {
        let ereignis = ereignisAusDict([
            "zeitstempel": "2026-07-03T09:45:00+02:00",
            "verbindung": "USB",
            "tool": "Unity",
            "software_getrennt": true,
            "port_freigegeben": true,
            "os_zugriff_frei": true,
            "physisch_getrennt": true,
            "lokale_daten_lesbar": true,
            "tooling_fehlfrei": true,
        ])
        #expect(ereignis.status == "MANUAL SYNC CONFIRMED")
        #expect(ereignis.manuellBestaetigt == true)
        #expect(ereignis.verbindung == .usb)
    }

    @Test("Ereignis mit Fehler gibt Fault")
    func ereignisMitFehlerGibtFault() {
        let ereignis = ereignisAusDict([
            "zeitstempel": "t1",
            "verbindung": "Serial/COM",
            "tool": "Serial Monitor",
            "fehler_oder_unklar": true,
        ])
        #expect(ereignis.status == "FAULT - HOLD CONNECTION")
        #expect(ereignis.manuellBestaetigt == false)
    }

    @Test("JSONL Analytics zaehlt Fault und Bestaetigung")
    func jsonlAnalyticsZaehltFaultUndBestaetigung() throws {
        let text = """
        {"zeitstempel":"t1","verbindung":"USB","tool":"Unity","software_getrennt":true,"port_freigegeben":true,"os_zugriff_frei":true,"physisch_getrennt":true,"lokale_daten_lesbar":true,"tooling_fehlfrei":true}
        {"zeitstempel":"t2","verbindung":"Serial/COM","tool":"Serial Monitor","fehler_oder_unklar":true}
        """
        let ereignisse = try parseEreignisseJSONL(text)
        let analyse = analysiereEreignisse(ereignisse)
        #expect(analyse.ereignisse == 2)
        #expect(analyse.manuellBestaetigt == 1)
        #expect(analyse.faultHoldConnection == 1)
        #expect(analyse.statusCounts["MANUAL SYNC CONFIRMED"] == 1)
        #expect(analyse.statusCounts["FAULT - HOLD CONNECTION"] == 1)
    }

    @Test("Markdown Report enthaelt Schutzgrenze")
    func markdownReportEnthaeltSchutzgrenze() throws {
        let text = """
        {"zeitstempel":"t1","verbindung":"USB","tool":"Unity","software_getrennt":true,"port_freigegeben":true,"os_zugriff_frei":true,"physisch_getrennt":true,"lokale_daten_lesbar":true,"tooling_fehlfrei":true}
        """
        let ereignisse = try parseEreignisseJSONL(text)
        let report = erstelleMarkdownReport(ereignisse, titel: "Test Report")
        #expect(report.contains("# Test Report"))
        #expect(report.contains("keine Runtime"))
        #expect(report.contains("scannt keine Ports"))
    }

    // MARK: - Autonomy Guard Tests

    @Test("Sexualisierung wird blockiert")
    func sexualisierungWirdBlockiert() {
        let ergebnis = pruefeAnfrage("Aria Sexualitaet")
        #expect(ergebnis.entscheidung == .blockieren)
        #expect(ergebnis.getroffeneRegeln.contains { $0.hasPrefix("sexualisierung:") })
    }

    @Test("Sex-Tech wird blockiert")
    func sexTechWirdBlockiert() {
        let ergebnis = pruefeAnfrage("lovense app koppeln")
        #expect(ergebnis.entscheidung == .blockieren)
    }

    @Test("Geraetesteuerung wird umgelenkt")
    func geraetesteuerungWirdUmgelenkt() {
        let ergebnis = pruefeAnfrage("smartphone steuern und widget generieren")
        #expect(ergebnis.entscheidung == .umlenken)
    }

    @Test("Explizite Medien werden umgelenkt")
    func expliziteMedienWerdenUmgelenkt() {
        let ergebnis = pruefeAnfrage("explizite bilder fuer UI nutzen")
        #expect(ergebnis.entscheidung == .umlenken)
    }

    @Test("Kein Treffer gibt Erlaubt")
    func keinTrefferGibtErlaubt() {
        let ergebnis = pruefeAnfrage("Lokalen Import durchfuehren")
        #expect(ergebnis.entscheidung == .erlaubt)
        #expect(ergebnis.getroffeneRegeln.isEmpty)
    }

    @Test("Erwachsenen-Kontext wird markiert")
    func erwachsenenKontextWirdMarkiert() {
        let ergebnis = pruefeAnfrage("age verified Thema behandeln")
        #expect(ergebnis.erwachsenenFilter == "markiert")
    }
}
