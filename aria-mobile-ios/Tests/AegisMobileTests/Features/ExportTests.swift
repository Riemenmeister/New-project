import XCTest
@testable import AegisMobile

@MainActor
final class ExportTests: XCTestCase {

    // MARK: - ExportManager

    func testExportManagerInitialization() {
        let manager = ExportManager()
        XCTAssertFalse(manager.isInProgress)
        XCTAssertNil(manager.lastError)
    }

    func testExportCSVChat() {
        let manager = ExportManager()
        let chatStore = AriaChatStore()
        let result = manager.export(
            module: .chat,
            format: .csv,
            importStore: AegisImportStore(),
            chatStore: chatStore,
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: TagManager()
        )
        XCTAssertNotNil(result.fileURL)
        XCTAssertNil(result.error)
        XCTAssertTrue(result.itemCount > 0)
    }

    func testExportCSVImports() {
        let manager = ExportManager()
        let result = manager.export(
            module: .imports,
            format: .csv,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: TagManager()
        )
        XCTAssertNotNil(result.fileURL)
        XCTAssertNil(result.error)
    }

    func testExportJSONChat() {
        let manager = ExportManager()
        let result = manager.export(
            module: .chat,
            format: .json,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: TagManager()
        )
        XCTAssertNotNil(result.fileURL)
        XCTAssertNil(result.error)
    }

    func testExportPDFAll() {
        let manager = ExportManager()
        let result = manager.export(
            module: .all,
            format: .pdf,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: TagManager()
        )
        XCTAssertNotNil(result.fileURL)
        XCTAssertNil(result.error)
    }

    func testExportCSVTags() {
        let manager = ExportManager()
        let tagManager = TagManager()
        tagManager.createTag(name: "Test", color: .red)
        let result = manager.export(
            module: .tags,
            format: .csv,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: tagManager
        )
        XCTAssertNotNil(result.fileURL)
        XCTAssertNil(result.error)
        XCTAssertEqual(result.itemCount, 1)
    }

    func testExportJSONTags() {
        let manager = ExportManager()
        let tagManager = TagManager()
        tagManager.createTag(name: "Test", color: .blue)
        let result = manager.export(
            module: .tags,
            format: .json,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: tagManager
        )
        XCTAssertNotNil(result.fileURL)
        XCTAssertNil(result.error)
    }

    func testExportHistory() {
        let manager = ExportManager()
        manager.export(
            module: .chat,
            format: .csv,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: TagManager()
        )
        XCTAssertFalse(manager.exportHistory.isEmpty)
        XCTAssertNotNil(manager.lastExportDate)
    }

    func testClearExportHistory() {
        let manager = ExportManager()
        manager.clearHistory()
        XCTAssertTrue(manager.exportHistory.isEmpty)
    }

    // MARK: - PDFExporter

    func testPDFExporterChat() {
        let data = PDFExporter.generateReport(
            module: .chat,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: TagManager()
        )
        XCTAssertFalse(data.isEmpty)
        let header = String(data: data.prefix(5), encoding: .utf8)
        XCTAssertEqual(header, "%PDF-")
    }

    func testPDFExporterAll() {
        let data = PDFExporter.generateReport(
            module: .all,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: TagManager()
        )
        XCTAssertFalse(data.isEmpty)
        let header = String(data: data.prefix(5), encoding: .utf8)
        XCTAssertEqual(header, "%PDF-")
    }

    func testPDFExporterTags() {
        let tagManager = TagManager()
        tagManager.createTag(name: "Test", color: .green)
        let data = PDFExporter.generateReport(
            module: .tags,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: tagManager
        )
        XCTAssertFalse(data.isEmpty)
        let header = String(data: data.prefix(5), encoding: .utf8)
        XCTAssertEqual(header, "%PDF-")
    }

    // MARK: - ExportModule

    func testExportModuleLabels() {
        XCTAssertEqual(ExportModule.chat.label, String(localized: "tab.chat"))
        XCTAssertEqual(ExportModule.imports.label, String(localized: "tab.import"))
        XCTAssertEqual(ExportModule.interfaces.label, String(localized: "tab.interfaces"))
        XCTAssertEqual(ExportModule.core.label, String(localized: "tab.ariacore"))
        XCTAssertEqual(ExportModule.training.label, String(localized: "tab.training"))
        XCTAssertEqual(ExportModule.tags.label, String(localized: "exportmodule.tags"))
        XCTAssertEqual(ExportModule.all.label, String(localized: "export.module.all"))
    }

    func testExportModuleIcons() {
        XCTAssertEqual(ExportModule.chat.icon, "bubble.left.and.bubble.right")
        XCTAssertEqual(ExportModule.imports.icon, "tray.and.arrow.down")
        XCTAssertEqual(ExportModule.tags.icon, "tag")
        XCTAssertEqual(ExportModule.all.icon, "square.grid.2x2")
    }

    func testExportModuleAllCases() {
        XCTAssertEqual(ExportModule.allCases.count, 7)
    }

    // MARK: - ExportFormat

    func testExportFormatLabels() {
        XCTAssertEqual(ExportFormat.csv.label, "CSV")
        XCTAssertEqual(ExportFormat.json.label, "JSON")
        XCTAssertEqual(ExportFormat.pdf.label, "PDF")
    }

    func testExportFormatIcons() {
        XCTAssertEqual(ExportFormat.csv.icon, "doc.text")
        XCTAssertEqual(ExportFormat.json.icon, "doc.text")
        XCTAssertEqual(ExportFormat.pdf.icon, "doc.richtext")
    }

    func testExportFormatAllCases() {
        XCTAssertEqual(ExportFormat.allCases.count, 3)
    }

    // MARK: - ExportHistoryEntry

    func testExportHistoryEntryProperties() {
        let entry = ExportHistoryEntry(
            module: .chat,
            format: .csv,
            itemCount: 10,
            exportedAt: Date()
        )
        XCTAssertEqual(entry.module, .chat)
        XCTAssertEqual(entry.format, .csv)
        XCTAssertEqual(entry.itemCount, 10)
        XCTAssertNotNil(entry.id)
    }

    // MARK: - ExportResult

    func testExportResultProperties() {
        let result = ExportResult(fileURL: nil, itemCount: 5, error: "Test error")
        XCTAssertNil(result.fileURL)
        XCTAssertEqual(result.itemCount, 5)
        XCTAssertEqual(result.error, "Test error")
    }
}
