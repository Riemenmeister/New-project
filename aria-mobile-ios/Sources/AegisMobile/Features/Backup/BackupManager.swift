import Foundation
import SwiftUI

@MainActor
@Observable
public final class BackupManager {
    public private(set) var lastBackupDate: Date?
    public private(set) var lastRestoreDate: Date?
    public private(set) var lastBackupEntryCount: Int = 0
    public private(set) var isInProgress = false
    public private(set) var lastError: String?

    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    public init() {
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601
        loadMetadata()
    }

    // MARK: - Export

    public func createArchive(
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        onboardingComplete: Bool,
        selectedLanguage: String
    ) -> BackupArchive {
        BackupArchive(
            importBundles: importStore.bundles,
            chatMessages: chatStore.messages,
            interfaceEntries: interfaceStore.entries,
            coreEvents: coreStore.interfaceEreignisse,
            coreResonanceStufe: coreStore.selectedResonanzStufe,
            rpgNodes: rpgStore.nodes,
            rpgEnergy: rpgStore.energy,
            rpgInsight: rpgStore.insight,
            rpgLog: rpgStore.log,
            rpgTotalTrainingActions: rpgStore.totalTrainingActions,
            rpgTotalRestCycles: rpgStore.totalRestCycles,
            onboardingComplete: onboardingComplete,
            selectedLanguage: selectedLanguage
        )
    }

    public func exportToData(_ archive: BackupArchive) throws -> Data {
        try encoder.encode(archive)
    }

    public func exportToTempFile(_ archive: BackupArchive) throws -> URL {
        let data = try exportToData(archive)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm"
        let timestamp = formatter.string(from: Date())
        let fileName = "aegis-backup-\(timestamp).aegis"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        try data.write(to: url, options: .atomic)
        lastBackupDate = Date()
        lastBackupEntryCount = archive.totalEntries
        saveMetadata()
        return url
    }

    // MARK: - Import

    public func importFromData(_ data: Data) throws -> BackupArchive {
        guard !data.isEmpty else {
            throw BackupError.emptyData
        }
        let archive = try decoder.decode(BackupArchive.self, from: data)
        guard archive.appName == "AEGIS Mobile" else {
            throw BackupError.invalidArchive
        }
        return archive
    }

    public func importFromURL(_ url: URL) throws -> BackupArchive {
        let data = try Data(contentsOf: url)
        return try importFromData(data)
    }

    public func restore(
        _ archive: BackupArchive,
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore
    ) {
        isInProgress = true
        lastError = nil

        // Restore imports
        importStore.restoreBundles(archive.importBundles)

        // Restore chat
        chatStore.restoreMessages(archive.chatMessages)

        // Restore interface entries
        interfaceStore.restoreEntries(archive.interfaceEntries)

        // Restore core events
        coreStore.clearInterfaceEvents()
        for event in archive.coreEvents {
            coreStore.addInterfaceEvent(event)
        }

        // Restore resonance
        coreStore.selectResonanceStufe(archive.coreResonanceStufe)

        // Restore RPG
        rpgStore.nodes = archive.rpgNodes
        rpgStore.energy = archive.rpgEnergy
        rpgStore.insight = archive.rpgInsight
        rpgStore.log = archive.rpgLog
        rpgStore.totalTrainingActions = archive.rpgTotalTrainingActions
        rpgStore.totalRestCycles = archive.rpgTotalRestCycles

        // Restore app settings
        PersistenceHelper.set(archive.onboardingComplete, forKey: "aegis_onboarding_complete")
        PersistenceHelper.set(archive.selectedLanguage, forKey: "aegis_selected_language")

        lastRestoreDate = Date()
        saveMetadata()
        isInProgress = false
    }

    // MARK: - Validation

    public func validateArchive(_ archive: BackupArchive) -> [BackupValidationIssue] {
        var issues: [BackupValidationIssue] = []

        if archive.importBundles.isEmpty &&
            archive.chatMessages.isEmpty &&
            archive.interfaceEntries.isEmpty &&
            archive.coreEvents.isEmpty {
            issues.append(.emptyArchive)
        }

        if archive.rpgEnergy < 0 || archive.rpgEnergy > 16 {
            issues.append(.invalidEnergy)
        }

        for node in archive.rpgNodes {
            if node.strength < 0 || node.strength > 10 {
                issues.append(.invalidNodeStrength(node.id))
            }
        }

        return issues
    }

    // MARK: - Metadata

    private func saveMetadata() {
        PersistenceHelper.set(lastBackupDate, forKey: "aegis_backup_last_date")
        PersistenceHelper.set(lastBackupEntryCount, forKey: "aegis_backup_last_entries")
        PersistenceHelper.set(lastRestoreDate, forKey: "aegis_backup_last_restore")
    }

    private func loadMetadata() {
        lastBackupDate = PersistenceHelper.object(forKey: "aegis_backup_last_date")
        lastBackupEntryCount = PersistenceHelper.integer(forKey: "aegis_backup_last_entries")
        lastRestoreDate = PersistenceHelper.object(forKey: "aegis_backup_last_restore")
    }
}

// MARK: - Errors

public enum BackupError: LocalizedError {
    case emptyData
    case invalidArchive
    case encodingFailed
    case fileNotFound

    public var errorDescription: String? {
        switch self {
        case .emptyData: String(localized: "backup.error.emptydata")
        case .invalidArchive: String(localized: "backup.error.invalidarchive")
        case .encodingFailed: String(localized: "backup.error.encodingfailed")
        case .fileNotFound: String(localized: "backup.error.filenotfound")
        }
    }
}

// MARK: - Validation Issues

public enum BackupValidationIssue: Identifiable {
    case emptyArchive
    case invalidEnergy
    case invalidNodeStrength(Int)

    public var id: String {
        switch self {
        case .emptyArchive: "emptyArchive"
        case .invalidEnergy: "invalidEnergy"
        case .invalidNodeStrength(let id): "node_\(id)"
        }
    }

    public var description: String {
        switch self {
        case .emptyArchive: String(localized: "backup.validation.empty")
        case .invalidEnergy: String(localized: "backup.validation.energy")
        case .invalidNodeStrength(let id): String(localized: "backup.validation.node.\(id)")
        }
    }

    public var isWarning: Bool {
        switch self {
        case .emptyArchive: true
        case .invalidEnergy: false
        case .invalidNodeStrength: false
        }
    }
}
