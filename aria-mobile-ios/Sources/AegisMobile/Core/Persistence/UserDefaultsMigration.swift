import Foundation

public enum UserDefaultsMigration {
    private static let migrationKey = "aegis_swiftdata_migration_v1"

    public static func runIfNeeded() {
        guard !PersistenceHelper.bool(forKey: migrationKey) else { return }

        migrateImports()
        migrateChatMessages()
        migrateInterfaceEntries()
        migrateAriaCoreEvents()
        migrateAriaCoreResonance()
        migrateRPGState()

        PersistenceHelper.set(true, forKey: migrationKey)
        print("[Migration] UserDefaults → SwiftData abgeschlossen.")
    }

    // MARK: - Import Bundles

    private static func migrateImports() {
        let key = "aegis_import_bundles_v1"
        guard let bundles: [AegisImportBundle] = PersistenceHelper.load([AegisImportBundle].self, forKey: key),
              !bundles.isEmpty else { return }

        print("[Migration] \(bundles.count) Import-Bundles migriert.")

        for bundle in bundles {
            let _ = ImportBundleModel(bundle: bundle)
        }
    }

    // MARK: - Chat Messages

    private static func migrateChatMessages() {
        let key = "aegis_aria_chat_messages_v1"
        guard let messages: [AriaChatMessage] = PersistenceHelper.load([AriaChatMessage].self, forKey: key),
              !messages.isEmpty else { return }

        print("[Migration] \(messages.count) Chat-Nachrichten migriert.")

        for message in messages {
            let _ = ChatMessageModel(message: message)
        }
    }

    // MARK: - Interface Entries

    private static func migrateInterfaceEntries() {
        let key = "aegis_interface_shutdown_entries_v1"
        guard let entries: [InterfaceShutdownEntry] = PersistenceHelper.load([InterfaceShutdownEntry].self, forKey: key),
              !entries.isEmpty else { return }

        print("[Migration] \(entries.count) Schnittstellen-Eintraege migriert.")

        for entry in entries {
            let _ = InterfaceEntryModel(entry: entry)
        }
    }

    // MARK: - Aria Core Events

    private static func migrateAriaCoreEvents() {
        let key = "aria_core_interface_ereignisse_v1"
        guard let events: [SchnittstellenEreignis] = PersistenceHelper.load([SchnittstellenEreignis].self, forKey: key),
              !events.isEmpty else { return }

        print("[Migration] \(events.count) Aria Core Ereignisse migriert.")

        for event in events {
            let _ = InterfaceEventModel(event: event)
        }
    }

    // MARK: - Aria Core Resonance

    private static func migrateAriaCoreResonance() {
        let key = "aria_core_resonanz_stufe_v1"
        guard let stufe: ResonanzStufeKey = PersistenceHelper.load(ResonanzStufeKey.self, forKey: key) else { return }

        print("[Migration] Resonanzstufe \(stufe.rawValue) migriert.")

        let _ = ResonanceStufeModel(stufe: stufe)
    }

    // MARK: - RPG State

    private static func migrateRPGState() {
        let key = "aegis_node_rpg_state_v1"
        guard let data = UserDefaults.standard.data(forKey: key) else { return }

        struct SaveState: Codable {
            let nodes: [NodeRPGNode]
            let energy: Int
            let insight: Int
            let log: [String]
            let totalTrainingActions: Int
            let totalRestCycles: Int
        }

        guard let state = try? JSONDecoder().decode(SaveState.self, from: data) else { return }

        print("[Migration] \(state.nodes.count) RPG-Knoten migriert.")

        for node in state.nodes {
            let _ = RPGNodeModel(node: node)
        }

        let _ = RPGGameStateModel(
            energy: state.energy,
            insight: state.insight,
            totalTrainingActions: state.totalTrainingActions,
            totalRestCycles: state.totalRestCycles,
            log: state.log
        )
    }
}
