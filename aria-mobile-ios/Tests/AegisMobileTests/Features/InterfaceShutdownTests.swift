import XCTest
@testable import AegisMobile

@MainActor
final class InterfaceShutdownTests: XCTestCase {
    func testDraftStatusProgression() {
        var draft = InterfaceShutdownDraft()
        XCTAssertEqual(draft.status, .pending)

        draft.softwareDisconnected = true
        XCTAssertEqual(draft.status, .softwareDisconnected)

        draft.portReleased = true
        draft.osAccessClear = true
        XCTAssertEqual(draft.status, .portReleased)

        draft.physicallyDisconnected = true
        XCTAssertEqual(draft.status, .physicalDisconnected)

        draft.localDataReadable = true
        draft.toolingHealthy = true
        XCTAssertEqual(draft.status, .manualConfirmed)
        XCTAssertTrue(draft.canConfirm)
    }

    func testFaultOverridesManualConfirmation() {
        var draft = InterfaceShutdownDraft()
        draft.softwareDisconnected = true
        draft.portReleased = true
        draft.osAccessClear = true
        draft.physicallyDisconnected = true
        draft.localDataReadable = true
        draft.toolingHealthy = true
        draft.unclearOrFault = true

        XCTAssertEqual(draft.status, .fault)
        XCTAssertFalse(draft.canConfirm)
    }

    func testEntryTrimsToolAndNotes() {
        var draft = InterfaceShutdownDraft()
        draft.toolName = "  Unity  "
        draft.notes = "  Manuell bestaetigt  "

        let entry = InterfaceShutdownEntry(draft: draft)

        XCTAssertEqual(entry.toolName, "Unity")
        XCTAssertEqual(entry.notes, "Manuell bestaetigt")
    }

    func testAnalyticsPayloadUsesContractFieldNames() throws {
        var draft = InterfaceShutdownDraft()
        draft.kind = .usb
        draft.toolName = "Unity"
        draft.softwareDisconnected = true
        draft.portReleased = true
        draft.osAccessClear = true
        draft.physicallyDisconnected = true
        draft.localDataReadable = true
        draft.toolingHealthy = true
        draft.notes = "OK"

        let entry = InterfaceShutdownEntry(
            draft: draft,
            createdAt: Date(timeIntervalSince1970: 1_782_998_400)
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try encoder.encode(entry.analyticsPayload)
        let json = String(decoding: data, as: UTF8.self)

        XCTAssertTrue(json.contains("\"software_getrennt\":true"))
        XCTAssertTrue(json.contains("\"port_freigegeben\":true"))
        XCTAssertTrue(json.contains("\"os_zugriff_frei\":true"))
        XCTAssertTrue(json.contains("\"physisch_getrennt\":true"))
        XCTAssertTrue(json.contains("\"lokale_daten_lesbar\":true"))
        XCTAssertTrue(json.contains("\"tooling_fehlfrei\":true"))
        XCTAssertTrue(json.contains("\"fehler_oder_unklar\":false"))
        XCTAssertFalse(json.contains("softwareDisconnected"))
        XCTAssertFalse(json.contains("portReleased"))
    }

    // MARK: - Store Tests

    func testSaveDraft() {
        let store = InterfaceShutdownStore()
        var draft = InterfaceShutdownDraft()
        draft.softwareDisconnected = true
        draft.toolName = "Test"
        store.draft = draft

        store.saveDraft()

        XCTAssertEqual(store.entries.count, 1)
        XCTAssertEqual(store.entries.first?.toolName, "Test")
    }

    func testResetDraft() {
        let store = InterfaceShutdownStore()
        var draft = InterfaceShutdownDraft()
        draft.softwareDisconnected = true
        draft.notes = "test"
        store.draft = draft

        store.resetDraft()

        XCTAssertFalse(store.draft.softwareDisconnected)
        XCTAssertEqual(store.draft.notes, "")
    }

    func testClearEntries() {
        let store = InterfaceShutdownStore()
        store.saveDraft()
        store.saveDraft()
        XCTAssertEqual(store.entries.count, 2)

        store.clearEntries()
        XCTAssertEqual(store.entries.count, 0)
    }

    func testRestoreEntries() {
        let store = InterfaceShutdownStore()
        var draft1 = InterfaceShutdownDraft()
        draft1.kind = .usb
        draft1.toolName = "A"
        draft1.softwareDisconnected = true
        let entry1 = InterfaceShutdownEntry(draft: draft1)

        var draft2 = InterfaceShutdownDraft()
        draft2.kind = .tcp
        draft2.toolName = "B"
        draft2.softwareDisconnected = true
        draft2.portReleased = true
        draft2.osAccessClear = true
        let entry2 = InterfaceShutdownEntry(draft: draft2)

        store.restoreEntries([entry1, entry2])
        XCTAssertEqual(store.entries.count, 2)
        XCTAssertEqual(store.entries.first?.toolName, "A")
    }

    func testLatestEntry() {
        let store = InterfaceShutdownStore()
        XCTAssertNil(store.latestEntry)

        store.saveDraft()
        XCTAssertNotNil(store.latestEntry)
    }

    func testAnalyticsJSONL() {
        let store = InterfaceShutdownStore()
        store.saveDraft()
        let jsonl = store.analyticsJSONL
        XCTAssertFalse(jsonl.isEmpty)
    }

    func testDraftResetAfterSave() {
        let store = InterfaceShutdownStore()
        var draft = InterfaceShutdownDraft()
        draft.toolName = "ResetTest"
        draft.softwareDisconnected = true
        store.draft = draft

        store.saveDraft()

        XCTAssertEqual(store.draft.toolName, "")
        XCTAssertFalse(store.draft.softwareDisconnected)
    }

    func testDraftWithTCPKind() {
        var draft = InterfaceShutdownDraft()
        draft.kind = .tcp
        draft.softwareDisconnected = true

        XCTAssertEqual(draft.kind, .tcp)
        let entry = InterfaceShutdownEntry(draft: draft)
        XCTAssertEqual(entry.kind, .tcp)
    }

    func testDraftWithBluetoothKind() {
        var draft = InterfaceShutdownDraft()
        draft.kind = .bluetooth
        draft.softwareDisconnected = true

        XCTAssertEqual(draft.kind, .bluetooth)
        let entry = InterfaceShutdownEntry(draft: draft)
        XCTAssertEqual(entry.kind, .bluetooth)
    }

    func testDraftDefaultStatus() {
        let draft = InterfaceShutdownDraft()
        XCTAssertEqual(draft.status, .pending)
        XCTAssertFalse(draft.canConfirm)
    }
}
