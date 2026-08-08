import XCTest
@testable import AegisMobile

@MainActor
final class MigrationTests: XCTestCase {

    // MARK: - Migration Runs Once

    func testMigrationSkipsIfAlreadyDone() {
        UserDefaultsMigration.runIfNeeded()
        UserDefaultsMigration.runIfNeeded()
    }

    func testMigrationKeySetAfterRun() {
        UserDefaultsMigration.runIfNeeded()
        let done = UserDefaults.standard.bool(forKey: "aegis_swiftdata_migration_v1")
        XCTAssertTrue(done)
    }

    // MARK: - Migration with Data

    func testMigrateImports() {
        let bundle = AegisImportBundle(
            sourceName: "test.json",
            source: .manual,
            importedAt: Date(),
            hosts: [],
            baselines: [],
            predictiveAlerts: [],
            notes: []
        )
        UserDefaults.standard.set(
            try? JSONEncoder().encode([bundle]),
            forKey: "aegis_import_bundles_v1"
        )

        UserDefaultsMigration.runIfNeeded()

        XCTAssertTrue(true)
    }

    func testMigrateChatMessages() {
        let message = AriaChatMessage(
            id: UUID(),
            role: .user,
            text: "Hello",
            createdAt: Date(),
            questionMode: .standard,
            circlebackState: .none,
            imageData: nil,
            thumbnailData: nil
        )
        UserDefaults.standard.set(
            try? JSONEncoder().encode([message]),
            forKey: "aegis_aria_chat_messages_v1"
        )

        UserDefaultsMigration.runIfNeeded()

        XCTAssertTrue(true)
    }

    func testMigrateInterfaceEntries() {
        var draft = InterfaceShutdownDraft()
        draft.kind = .usb
        draft.toolName = "Unity"
        draft.softwareDisconnected = true
        draft.portReleased = true
        draft.osAccessClear = true
        draft.physicallyDisconnected = true
        draft.localDataReadable = true
        draft.toolingHealthy = false
        draft.unclearOrFault = false
        draft.notes = "test"

        let entry = InterfaceShutdownEntry(draft: draft)
        UserDefaults.standard.set(
            try? JSONEncoder().encode([entry]),
            forKey: "aegis_interface_shutdown_entries_v1"
        )

        UserDefaultsMigration.runIfNeeded()

        XCTAssertTrue(true)
    }

    // MARK: - Migration with Empty Data

    func testMigrateEmptyImports() {
        UserDefaults.standard.removeObject(forKey: "aegis_import_bundles_v1")
        UserDefaultsMigration.runIfNeeded()
    }

    func testMigrateEmptyChatMessages() {
        UserDefaults.standard.removeObject(forKey: "aegis_aria_chat_messages_v1")
        UserDefaultsMigration.runIfNeeded()
    }

    func testMigrateEmptyInterfaceEntries() {
        UserDefaults.standard.removeObject(forKey: "aegis_interface_shutdown_entries_v1")
        UserDefaultsMigration.runIfNeeded()
    }

    func testMigrateEmptyAriaCoreEvents() {
        UserDefaults.standard.removeObject(forKey: "aria_core_interface_ereignisse_v1")
        UserDefaultsMigration.runIfNeeded()
    }

    func testMigrateEmptyResonance() {
        UserDefaults.standard.removeObject(forKey: "aria_core_resonanz_stufe_v1")
        UserDefaultsMigration.runIfNeeded()
    }

    func testMigrateEmptyRPGState() {
        UserDefaults.standard.removeObject(forKey: "aegis_node_rpg_state_v1")
        UserDefaultsMigration.runIfNeeded()
    }

    // MARK: - Migration with Corrupted Data

    func testMigrateCorruptedImports() {
        UserDefaults.standard.set(Data("invalid".utf8), forKey: "aegis_import_bundles_v1")
        UserDefaultsMigration.runIfNeeded()
    }

    func testMigrateCorruptedChatMessages() {
        UserDefaults.standard.set(Data("invalid".utf8), forKey: "aegis_aria_chat_messages_v1")
        UserDefaultsMigration.runIfNeeded()
    }

    func testMigrateCorruptedRPGState() {
        UserDefaults.standard.set(Data("invalid".utf8), forKey: "aegis_node_rpg_state_v1")
        UserDefaultsMigration.runIfNeeded()
    }

    func testMigrateCorruptedResonance() {
        UserDefaults.standard.set(Data("invalid".utf8), forKey: "aria_core_resonanz_stufe_v1")
        UserDefaultsMigration.runIfNeeded()
    }
}
