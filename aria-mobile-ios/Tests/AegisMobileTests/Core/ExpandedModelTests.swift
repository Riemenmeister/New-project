import Testing
import Foundation
@testable import AegisMobile

@Suite("ExpandedModelTests")
struct ExpandedModelTests {

    // MARK: - HostSnapshot

    @Test("HostSnapshot id is hostname-timestamp combination")
    func hostSnapshotIdIsCombination() {
        let host = HostSnapshot(hostname: "web01", timestamp: "2026-01-01", score: 90, errors: 0, warnings: 1, durationMs: 50, severity: .ok)
        #expect(host.id == "web01-2026-01-01")
    }

    @Test("HostSnapshot id uniqueness for different timestamps")
    func hostSnapshotIdUniqueness() {
        let h1 = HostSnapshot(hostname: "web01", timestamp: "2026-01-01", score: 90, errors: 0, warnings: 1, durationMs: 50, severity: .ok)
        let h2 = HostSnapshot(hostname: "web01", timestamp: "2026-01-02", score: 85, errors: 1, warnings: 0, durationMs: 60, severity: .warning)
        #expect(h1.id != h2.id)
    }

    @Test("HostSnapshot codable round-trip")
    func hostSnapshotCodableRoundTrip() throws {
        let original = HostSnapshot(hostname: "db01", timestamp: "2026-07-17T10:30:00Z", score: 75, errors: 2, warnings: 3, durationMs: 120, severity: .warning)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(HostSnapshot.self, from: data)
        #expect(decoded.hostname == "db01")
        #expect(decoded.score == 75)
        #expect(decoded.severity == .warning)
    }

    @Test("HostSnapshot decoder with overall_status fallback")
    func hostSnapshotDecoderOverallStatusFallback() throws {
        let json = #"{"hostname":"x","timestamp":"t","score":10,"errors":0,"warnings":0,"duration_ms":10,"overall_status":"critical"}"#
        let data = json.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(HostSnapshot.self, from: data)
        #expect(decoded.severity == .critical)
    }

    @Test("HostSnapshot decoder with empty JSON")
    func hostSnapshotDecoderEmptyJson() throws {
        let data = "{}".data(using: .utf8)!
        let decoded = try JSONDecoder().decode(HostSnapshot.self, from: data)
        #expect(decoded.hostname == "UNKLAR")
        #expect(decoded.score == 0)
    }

    // MARK: - BaselineSnapshot

    @Test("BaselineSnapshot codable round-trip")
    func baselineSnapshotCodableRoundTrip() throws {
        let original = BaselineSnapshot(hostname: "web01", avgScore: 88.5, stdScore: 5.2, avgErrors: 0.3, stdErrors: 0.5, avgWarnings: 1.2, stdWarnings: 0.8, runsCount: 10, ready: true)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(BaselineSnapshot.self, from: data)
        #expect(decoded.hostname == "web01")
        #expect(decoded.avgScore == 88.5)
        #expect(decoded.ready == true)
        #expect(decoded.runsCount == 10)
    }

    // MARK: - PredictiveAlert

    @Test("PredictiveAlert codable round-trip")
    func predictiveAlertCodableRoundTrip() throws {
        let original = PredictiveAlert(hostname: "web01", eventTimestamp: "2026-07-17", severity: .warning, type: "score_slope", message: "Score dropping", scoreSlope: -2.5, warningSlope: 1.0, flags: ["declining"])
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(PredictiveAlert.self, from: data)
        #expect(decoded.hostname == "web01")
        #expect(decoded.message == "Score dropping")
        #expect(decoded.flags == ["declining"])
    }

    @Test("PredictiveAlert id is composite")
    func predictiveAlertIdIsComposite() {
        let alert = PredictiveAlert(hostname: "a", eventTimestamp: "t", severity: .ok, type: "x", message: "m", scoreSlope: 0, warningSlope: 0, flags: [])
        #expect(alert.id == "a-t-x")
    }

    // MARK: - AegisImportBundle

    @Test("AegisImportBundle is Hashable")
    func aegisImportBundleIsHashable() {
        let b1 = AegisImportBundle(sourceName: "Test", source: .manual, importedAt: Date(), hosts: [], baselines: [], predictiveAlerts: [], notes: [])
        let b2 = AegisImportBundle(sourceName: "Test", source: .manual, importedAt: b1.importedAt, hosts: [], baselines: [], predictiveAlerts: [], notes: [])
        var set = Set<AegisImportBundle>()
        set.insert(b1)
        set.insert(b2)
        #expect(set.count == 1)
    }

    // MARK: - InterfaceShutdownDraft

    @Test("InterfaceShutdownDraft default values")
    func interfaceShutdownDraftDefaults() {
        let draft = InterfaceShutdownDraft()
        #expect(draft.kind == .usb)
        #expect(draft.toolName.isEmpty)
        #expect(draft.softwareDisconnected == false)
        #expect(draft.status == .pending)
    }

    @Test("InterfaceShutdownDraft reset clears all fields")
    func interfaceShutdownDraftResetClearsFields() {
        var draft = InterfaceShutdownDraft()
        draft.toolName = "MyTool"
        draft.softwareDisconnected = true
        draft.portReleased = true
        draft.notes = "Some notes"
        draft.reset()
        #expect(draft.toolName.isEmpty)
        #expect(draft.softwareDisconnected == false)
        #expect(draft.portReleased == false)
        #expect(draft.notes.isEmpty)
    }

    @Test("InterfaceShutdownDraft status intermediate states")
    func interfaceShutdownDraftStatusIntermediate() {
        var draft = InterfaceShutdownDraft()
        #expect(draft.status == .pending)

        draft.softwareDisconnected = true
        #expect(draft.status == .softwareDisconnected)

        draft.portReleased = true
        draft.osAccessClear = true
        #expect(draft.status == .portReleased)

        draft.physicallyDisconnected = true
        #expect(draft.status == .physicalDisconnected)

        draft.localDataReadable = true
        draft.toolingHealthy = true
        #expect(draft.status == .manualConfirmed)
    }

    @Test("InterfaceShutdownDraft fault overrides all states")
    func interfaceShutdownDraftFaultOverrides() {
        var draft = InterfaceShutdownDraft()
        draft.softwareDisconnected = true
        draft.portReleased = true
        draft.osAccessClear = true
        draft.physicallyDisconnected = true
        draft.localDataReadable = true
        draft.toolingHealthy = true
        draft.unclearOrFault = true
        #expect(draft.status == .fault)
    }

    @Test("InterfaceShutdownDraft partial states: port released but os not clear")
    func interfaceShutdownDraftPartialStates() {
        var draft = InterfaceShutdownDraft()
        draft.softwareDisconnected = true
        draft.portReleased = true
        draft.osAccessClear = false
        #expect(draft.status == .softwareDisconnected)

        draft.osAccessClear = true
        draft.physicallyDisconnected = false
        #expect(draft.status == .portReleased)
    }

    // MARK: - InterfaceShutdownEntry

    @Test("InterfaceShutdownEntry trims tool and notes")
    func interfaceShutdownEntryTrims() {
        var draft = InterfaceShutdownDraft()
        draft.toolName = "  MyTool  "
        draft.notes = "  Some notes  "
        let entry = InterfaceShutdownEntry(draft: draft)
        #expect(entry.toolName == "MyTool")
        #expect(entry.notes == "Some notes")
    }

    @Test("InterfaceShutdownEntry analytics payload uses snake_case")
    func interfaceShutdownEntryAnalyticsPayloadSnakeCase() throws {
        var draft = InterfaceShutdownDraft()
        draft.kind = .serial
        draft.toolName = "TestTool"
        let entry = InterfaceShutdownEntry(draft: draft)
        let payload = entry.analyticsPayload
        let data = try JSONEncoder().encode(payload)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        #expect(json["verbindung"] != nil)
        #expect(json["software_getrennt"] != nil)
        #expect(json["port_freigegeben"] != nil)
    }

    @Test("InterfaceShutdownEntry with non-USB kind")
    func interfaceShutdownEntryNonUsbKind() {
        var draft = InterfaceShutdownDraft()
        draft.kind = .tcp
        draft.toolName = "RemoteTool"
        let entry = InterfaceShutdownEntry(draft: draft)
        #expect(entry.kind == .tcp)
    }

    // MARK: - SchnittstellenEreignis

    @Test("SchnittstellenEreignis status intermediate states")
    func schnittstellenEreignisStatusIntermediate() throws {
        let json = #"{"zeitstempel":"t","verbindung":"usb","tool":"T","software_getrennt":true,"port_freigegeben":false,"os_zugriff_frei":false,"physisch_getrennt":false,"lokale_daten_lesbar":true,"tooling_fehlfrei":true,"fehler_oder_unklar":false,"notiz":""}"#
        let data = json.data(using: .utf8)!
        let event = try JSONDecoder().decode(SchnittstellenEreignis.self, from: data)
        #expect(event.status == "SOFTWARE DISCONNECTED")
    }

    @Test("SchnittstellenEreignis status port released")
    func schnittstellenEreignisStatusPortReleased() throws {
        let json = #"{"zeitstempel":"t","verbindung":"usb","tool":"T","software_getrennt":true,"port_freigegeben":true,"os_zugriff_frei":true,"physisch_getrennt":false,"lokale_daten_lesbar":true,"tooling_fehlfrei":true,"fehler_oder_unklar":false,"notiz":""}"#
        let data = json.data(using: .utf8)!
        let event = try JSONDecoder().decode(SchnittstellenEreignis.self, from: data)
        #expect(event.status == "PORT RELEASED")
    }

    @Test("SchnittstellenEreignis status physical disconnected")
    func schnittstellenEreignisStatusPhysicalDisconnected() throws {
        let json = #"{"zeitstempel":"t","verbindung":"usb","tool":"T","software_getrennt":true,"port_freigegeben":true,"os_zugriff_frei":true,"physisch_getrennt":true,"lokale_daten_lesbar":false,"tooling_fehlfrei":true,"fehler_oder_unklar":false,"notiz":""}"#
        let data = json.data(using: .utf8)!
        let event = try JSONDecoder().decode(SchnittstellenEreignis.self, from: data)
        #expect(event.status == "PHYSICAL DISCONNECTED")
    }

    @Test("SchnittstellenEreignis manuellBestaetigt")
    func schnittstellenEreignisManuellBestaetigt() throws {
        let json = #"{"zeitstempel":"t","verbindung":"usb","tool":"T","software_getrennt":true,"port_freigegeben":true,"os_zugriff_frei":true,"physisch_getrennt":true,"lokale_daten_lesbar":true,"tooling_fehlfrei":true,"fehler_oder_unklar":false,"notiz":""}"#
        let data = json.data(using: .utf8)!
        let event = try JSONDecoder().decode(SchnittstellenEreignis.self, from: data)
        #expect(event.manuellBestaetigt == true)
    }

    // MARK: - AriaChatMessage

    @Test("AriaChatMessage hasImage false when no data")
    func ariaChatMessageHasImageFalse() {
        let msg = AriaChatMessage(role: .user, text: "Hello")
        #expect(msg.hasImage == false)
    }

    @Test("AriaChatMessage hasImage true with data")
    func ariaChatMessageHasImageTrue() {
        let msg = AriaChatMessage(role: .user, text: "Hello", imageData: Data([0xFF, 0xD8]))
        #expect(msg.hasImage == true)
    }

    @Test("AriaChatMessage circlebackState none has empty label")
    func ariaChatMessageCirclebackNoneLabel() {
        let state = AriaCirclebackState.none
        #expect(state.label.isEmpty)
    }

    @Test("AriaChatMessage updatingCirclebackState preserves other fields")
    func ariaChatMessageUpdatingPreservesFields() {
        let original = AriaChatMessage(role: .user, text: "Test", questionMode: .training)
        let updated = original.updatingCirclebackState(.resolved)
        #expect(updated.text == "Test")
        #expect(updated.questionMode == .training)
        #expect(updated.circlebackState == .resolved)
        #expect(original.circlebackState == .open)
    }

    // MARK: - InterfaceShutdownAnalyticsPayload

    @Test("InterfaceShutdownAnalyticsPayload formatter produces valid ISO8601")
    func interfaceShutdownAnalyticsPayloadFormatter() {
        let payload = InterfaceShutdownAnalyticsPayload(
            zeitstempel: ISO8601DateFormatter().string(from: Date()),
            verbindung: "usb",
            tool: "Test",
            softwareGetrennt: true,
            portFreigegeben: false,
            osZugriffFrei: false,
            physischGetrennt: false,
            lokaleDatenLesbar: false,
            toolingFehlfrei: false,
            fehlerOderUnklar: false,
            notiz: ""
        )
        #expect(!payload.zeitstempel.isEmpty)
    }
}
