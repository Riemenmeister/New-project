import Foundation
import Observation

@MainActor
@Observable
public final class StorageAnalyzer {
    public private(set) var moduleStorage: [ModuleStorageEntry] = []
    public private(set) var totalStorageBytes: Int = 0
    public private(set) var lastAnalysisDate: Date?

    private let analysisKey = "aegis_storage_analysis_v1"

    public init() {
        lastAnalysisDate = PersistenceHelper.object(forKey: "\(analysisKey)_last")
    }

    // MARK: - Analysis

    public func analyze(
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore
    ) {
        moduleStorage = []
        totalStorageBytes = 0

        let chatSize = estimateSize(of: chatStore.messages)
        let importSize = estimateSize(of: importStore.bundles)
        let interfaceSize = estimateSize(of: interfaceStore.entries)
        let coreSize = estimateSize(of: coreStore.interfaceEreignisse)
        let rpgSize = estimateSize(of: rpgStore.nodes) + estimateSize(of: rpgStore.log)
        let configSize = estimateConfigSize()

        moduleStorage = [
            ModuleStorageEntry(
                module: .chat,
                byteSize: chatSize,
                itemCount: chatStore.messages.count,
                itemLabel: String(localized: "analytics.storage.messages")
            ),
            ModuleStorageEntry(
                module: .imports,
                byteSize: importSize,
                itemCount: importStore.totalHosts,
                itemLabel: String(localized: "analytics.storage.hosts")
            ),
            ModuleStorageEntry(
                module: .interfaces,
                byteSize: interfaceSize,
                itemCount: interfaceStore.entries.count,
                itemLabel: String(localized: "analytics.storage.entries")
            ),
            ModuleStorageEntry(
                module: .core,
                byteSize: coreSize,
                itemCount: coreStore.interfaceEreignisse.count,
                itemLabel: String(localized: "analytics.storage.events")
            ),
            ModuleStorageEntry(
                module: .training,
                byteSize: rpgSize,
                itemCount: rpgStore.nodes.count,
                itemLabel: String(localized: "analytics.storage.nodes")
            ),
            ModuleStorageEntry(
                module: .config,
                byteSize: configSize,
                itemCount: 0,
                itemLabel: String(localized: "analytics.storage.config")
            ),
        ]

        totalStorageBytes = moduleStorage.reduce(0) { $0 + $1.byteSize }
        lastAnalysisDate = Date()
        PersistenceHelper.set(lastAnalysisDate, forKey: "\(analysisKey)_last")
    }

    // MARK: - Formatting

    public func formattedSize(_ bytes: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }

    public func percentage(of entry: ModuleStorageEntry) -> Double {
        guard totalStorageBytes > 0 else { return 0 }
        return Double(entry.byteSize) / Double(totalStorageBytes) * 100
    }

    // MARK: - Helpers

    private func estimateSize<T: Encodable>(of array: [T]) -> Int {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        guard let data = try? encoder.encode(array) else { return 0 }
        return data.count
    }

    private func estimateSize<T: Encodable>(of object: T) -> Int {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        guard let data = try? encoder.encode(object) else { return 0 }
        return data.count
    }

    private func estimateConfigSize() -> Int {
        var size = 0
        let keys = [
            "aegis_theme_color_scheme", "aegis_theme_accent_color",
            "aegis_theme_high_contrast", "aegis_theme_font_scale",
            "aegis_help_last_tip_date", "aegis_help_tip_index",
            "aegis_notification_preferences", "aegis_backup_last_date",
            "aegis_dashboard_config_v1",
        ]
        for key in keys {
            if let data = UserDefaults.standard.data(forKey: key) {
                size += data.count
            }
        }
        return size
    }
}


