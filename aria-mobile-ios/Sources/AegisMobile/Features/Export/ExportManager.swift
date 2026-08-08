import Foundation
import SwiftUI

@MainActor
@Observable
public final class ExportManager {
    public private(set) var lastExportDate: Date?
    public private(set) var lastExportModule: ExportModule?
    public private(set) var lastExportFormat: ExportFormat?
    public private(set) var exportHistory: [ExportHistoryEntry] = []
    public private(set) var isInProgress = false
    public private(set) var lastError: String?

    private let maxHistoryCount = 20
    private let historyKey = "aegis_export_history_v1"
    private let lastExportDateKey = "aegis_export_last_date"

    public init() {
        loadHistory()
        lastExportDate = PersistenceHelper.object(forKey: lastExportDateKey)
    }

    // MARK: - Export

    public func export(
        module: ExportModule,
        format: ExportFormat,
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        tagManager: TagManager
    ) -> ExportResult {
        isInProgress = true
        lastError = nil

        let result: ExportResult

        switch format {
        case .csv:
            result = exportCSV(
                module: module,
                importStore: importStore,
                chatStore: chatStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore,
                tagManager: tagManager
            )
        case .json:
            result = exportJSON(
                module: module,
                importStore: importStore,
                chatStore: chatStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore,
                tagManager: tagManager
            )
        case .pdf:
            result = exportPDF(
                module: module,
                importStore: importStore,
                chatStore: chatStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore,
                tagManager: tagManager
            )
        }

        if let error = result.error {
            lastError = error
        } else {
            lastExportDate = Date()
            lastExportModule = module
            lastExportFormat = format
            PersistenceHelper.set(lastExportDate, forKey: lastExportDateKey)
            addToHistory(module: module, format: format, itemCount: result.itemCount)
        }

        isInProgress = false
        return result
    }

    // MARK: - CSV Export

    private func exportCSV(
        module: ExportModule,
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        tagManager: TagManager
    ) -> ExportResult {
        let content: String
        let itemCount: Int
        let fileName: String

        switch module {
        case .chat:
            content = chatStore.csvExport
            itemCount = chatStore.messages.count
            fileName = "aegis-chat-\(timestamp()).csv"
        case .imports:
            content = importStore.hostsCSVExport
            itemCount = importStore.totalHosts
            fileName = "aegis-imports-\(timestamp()).csv"
        case .interfaces:
            content = exportInterfacesCSV(interfaceStore: interfaceStore)
            itemCount = interfaceStore.entries.count
            fileName = "aegis-interfaces-\(timestamp()).csv"
        case .core:
            content = exportCoreCSV(coreStore: coreStore)
            itemCount = coreStore.interfaceEreignisse.count
            fileName = "aegis-core-\(timestamp()).csv"
        case .training:
            content = exportTrainingCSV(rpgStore: rpgStore)
            itemCount = rpgStore.nodes.count
            fileName = "aegis-training-\(timestamp()).csv"
        case .tags:
            content = tagsCSVExport(tagManager: tagManager)
            itemCount = tagManager.tags.count
            fileName = "aegis-tags-\(timestamp()).csv"
        case .all:
            content = exportAllCSV(
                importStore: importStore,
                chatStore: chatStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore
            )
            itemCount = totalItemCount(
                importStore: importStore,
                chatStore: chatStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore,
                tagManager: tagManager
            )
            fileName = "aegis-all-\(timestamp()).csv"
        }

        return saveToFile(content: content, fileName: fileName, itemCount: itemCount)
    }

    // MARK: - JSON Export

    private func exportJSON(
        module: ExportModule,
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        tagManager: TagManager
    ) -> ExportResult {
        let content: String
        let itemCount: Int
        let fileName: String

        switch module {
        case .chat:
            content = chatStore.jsonExport
            itemCount = chatStore.messages.count
            fileName = "aegis-chat-\(timestamp()).json"
        case .imports:
            content = importStore.jsonExport
            itemCount = importStore.totalHosts
            fileName = "aegis-imports-\(timestamp()).json"
        case .interfaces:
            content = exportInterfacesJSON(interfaceStore: interfaceStore)
            itemCount = interfaceStore.entries.count
            fileName = "aegis-interfaces-\(timestamp()).json"
        case .core:
            content = exportCoreJSON(coreStore: coreStore)
            itemCount = coreStore.interfaceEreignisse.count
            fileName = "aegis-core-\(timestamp()).json"
        case .training:
            content = exportTrainingJSON(rpgStore: rpgStore)
            itemCount = rpgStore.nodes.count
            fileName = "aegis-training-\(timestamp()).json"
        case .tags:
            content = tagsJSONExport(tagManager: tagManager)
            itemCount = tagManager.tags.count
            fileName = "aegis-tags-\(timestamp()).json"
        case .all:
            content = exportAllJSON(
                importStore: importStore,
                chatStore: chatStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore
            )
            itemCount = totalItemCount(
                importStore: importStore,
                chatStore: chatStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore,
                tagManager: tagManager
            )
            fileName = "aegis-all-\(timestamp()).json"
        }

        return saveToFile(content: content, fileName: fileName, itemCount: itemCount)
    }

    // MARK: - PDF Export

    private func exportPDF(
        module: ExportModule,
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        tagManager: TagManager
    ) -> ExportResult {
        let data = PDFExporter.generateReport(
            module: module,
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore,
            tagManager: tagManager
        )
        let itemCount = module == .all ? totalItemCount(
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore,
            tagManager: tagManager
        ) : moduleItemCount(
            module: module,
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore,
            tagManager: tagManager
        )
        let fileName = "aegis-report-\(timestamp()).pdf"
        return saveDataToFile(data: data, fileName: fileName, itemCount: itemCount)
    }

    // MARK: - CSV Helpers

    private func tagsCSVExport(tagManager: TagManager) -> String {
        var lines: [String] = []
        lines.append("id,name,color,createdAt")
        let formatter = ISO8601DateFormatter()
        for tag in tagManager.tags {
            lines.append([
                tag.id,
                tag.name,
                tag.color.rawValue,
                formatter.string(from: tag.createdAt),
            ].joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private func exportInterfacesCSV(interfaceStore: InterfaceShutdownStore) -> String {
        var lines: [String] = []
        lines.append("id,toolName,kind,status,notes,createdAt")
        let formatter = ISO8601DateFormatter()
        for entry in interfaceStore.entries {
            let escapedNotes = entry.notes.replacingOccurrences(of: "\"", with: "\"\"")
            lines.append([
                entry.id.uuidString,
                entry.toolName,
                entry.kind.rawValue,
                entry.status.label,
                "\"\(escapedNotes)\"",
                formatter.string(from: entry.createdAt),
            ].joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private func exportCoreCSV(coreStore: AriaCoreStore) -> String {
        var lines: [String] = []
        lines.append("tool,verbindung,status,notiz,zeitstempel")
        for event in coreStore.interfaceEreignisse {
            let escapedNotiz = event.notiz.replacingOccurrences(of: "\"", with: "\"\"")
            lines.append([
                event.tool,
                event.verbindung.rawValue,
                event.status,
                "\"\(escapedNotiz)\"",
                event.zeitstempel,
            ].joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private func exportTrainingCSV(rpgStore: NodeRPGStore) -> String {
        var lines: [String] = []
        lines.append("id,coordinate,role,strength,resonance,drift")
        for node in rpgStore.nodes {
            lines.append([
                "\(node.id)",
                node.coordinate,
                node.role,
                "\(node.strength)",
                "\(node.resonance)",
                "\(node.drift)",
            ].joined(separator: ","))
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private func exportAllCSV(
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore
    ) -> String {
        var sections: [String] = []
        sections.append(String(localized: "export.all.header"))
        sections.append("# \(Date().formatted())")
        sections.append("")
        sections.append("## \(String(localized: "export.all.chat \(chatStore.messages.count)"))")
        sections.append(chatStore.csvExport)
        sections.append("## \(String(localized: "export.all.imports \(importStore.totalHosts)"))")
        sections.append(importStore.hostsCSVExport)
        sections.append("## \(String(localized: "export.all.interfaces \(interfaceStore.entries.count)"))")
        sections.append(exportInterfacesCSV(interfaceStore: interfaceStore))
        sections.append("## \(String(localized: "export.all.core \(coreStore.interfaceEreignisse.count)"))")
        sections.append(exportCoreCSV(coreStore: coreStore))
        sections.append("## \(String(localized: "export.all.training \(rpgStore.nodes.count)"))")
        sections.append(exportTrainingCSV(rpgStore: rpgStore))
        return sections.joined(separator: "\n")
    }

    // MARK: - JSON Helpers

    private func tagsJSONExport(tagManager: TagManager) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        encoder.dateEncodingStrategy = .iso8601
        let state: [String: Any] = [
            "tags": tagManager.tags.map { ["id": $0.id, "name": $0.name, "color": $0.color.rawValue, "createdAt": $0.createdAt] },
            "itemTags": tagManager.itemTags.mapValues { $0.map { ["id": $0.id, "name": $0.name, "color": $0.color.rawValue] } },
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: state, options: [.sortedKeys, .prettyPrinted]),
              let json = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return json
    }

    private func exportInterfacesJSON(interfaceStore: InterfaceShutdownStore) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(interfaceStore.entries),
              let json = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return json
    }

    private func exportCoreJSON(coreStore: AriaCoreStore) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(coreStore.interfaceEreignisse),
              let json = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return json
    }

    private func exportTrainingJSON(rpgStore: NodeRPGStore) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        let state: [String: Any] = [
            "nodes": rpgStore.nodes.map { ["id": $0.id, "coordinate": $0.coordinate, "role": $0.role, "strength": $0.strength, "resonance": $0.resonance, "drift": $0.drift] },
            "energy": rpgStore.energy,
            "insight": rpgStore.insight,
            "totalTrainingActions": rpgStore.totalTrainingActions,
            "totalRestCycles": rpgStore.totalRestCycles,
            "log": rpgStore.log,
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: state, options: [.sortedKeys, .prettyPrinted]),
              let json = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return json
    }

    private func exportAllJSON(
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore
    ) -> String {
        let state: [String: Any] = [
            "appName": "AEGIS Mobile",
            "exportDate": ISO8601DateFormatter().string(from: Date()),
            "chat": (try? JSONSerialization.jsonObject(with: Data(chatStore.jsonExport.utf8))) ?? [],
            "imports": (try? JSONSerialization.jsonObject(with: Data(importStore.jsonExport.utf8))) ?? [],
            "interfaces": (try? JSONSerialization.jsonObject(with: Data(exportInterfacesJSON(interfaceStore: interfaceStore).utf8))) ?? [],
            "core": (try? JSONSerialization.jsonObject(with: Data(exportCoreJSON(coreStore: coreStore).utf8))) ?? [],
            "training": (try? JSONSerialization.jsonObject(with: Data(exportTrainingJSON(rpgStore: rpgStore).utf8))) ?? [:],
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: state, options: [.sortedKeys, .prettyPrinted]),
              let json = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return json
    }

    // MARK: - History

    private func addToHistory(module: ExportModule, format: ExportFormat, itemCount: Int) {
        let entry = ExportHistoryEntry(
            module: module,
            format: format,
            itemCount: itemCount,
            exportedAt: Date()
        )
        exportHistory.insert(entry, at: 0)
        if exportHistory.count > maxHistoryCount {
            exportHistory = Array(exportHistory.prefix(maxHistoryCount))
        }
        saveHistory()
    }

    public func clearHistory() {
        exportHistory.removeAll()
        saveHistory()
    }

    private func loadHistory() {
        exportHistory = PersistenceHelper.loadOrDefault([ExportHistoryEntry].self, forKey: historyKey, defaultValue: [])
    }

    private func saveHistory() {
        PersistenceHelper.save(exportHistory, forKey: historyKey)
    }

    // MARK: - Helpers

    private func saveToFile(content: String, fileName: String, itemCount: Int) -> ExportResult {
        guard let data = content.data(using: .utf8) else {
            return ExportResult(fileURL: nil, itemCount: itemCount, error: String(localized: "export.error.encode"))
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: url, options: .atomic)
            return ExportResult(fileURL: url, itemCount: itemCount, error: nil)
        } catch {
            return ExportResult(fileURL: nil, itemCount: itemCount, error: error.localizedDescription)
        }
    }

    private func saveDataToFile(data: Data, fileName: String, itemCount: Int) -> ExportResult {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: url, options: .atomic)
            return ExportResult(fileURL: url, itemCount: itemCount, error: nil)
        } catch {
            return ExportResult(fileURL: nil, itemCount: itemCount, error: error.localizedDescription)
        }
    }

    private func totalItemCount(
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        tagManager: TagManager
    ) -> Int {
        chatStore.messages.count + importStore.totalHosts + interfaceStore.entries.count + coreStore.interfaceEreignisse.count + rpgStore.nodes.count + tagManager.tags.count
    }

    private func moduleItemCount(
        module: ExportModule,
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        tagManager: TagManager
    ) -> Int {
        switch module {
        case .chat: chatStore.messages.count
        case .imports: importStore.totalHosts
        case .interfaces: interfaceStore.entries.count
        case .core: coreStore.interfaceEreignisse.count
        case .training: rpgStore.nodes.count
        case .tags: tagManager.tags.count
        case .all: totalItemCount(importStore: importStore, chatStore: chatStore, interfaceStore: interfaceStore, coreStore: coreStore, rpgStore: rpgStore, tagManager: tagManager)
        }
    }

    private func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm"
        return formatter.string(from: Date())
    }
}
