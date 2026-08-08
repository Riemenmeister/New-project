import Testing
import Foundation
@testable import AegisMobile

@Suite("Export Fixes Tests")
struct ExportFixesTests {
    
    @Test("Tags module item count via TagManager")
    @MainActor
    func tagsItemCount() {
        let tagManager = TagManager()
        tagManager.createTag(name: "Test", color: .red)
        #expect(tagManager.tags.count == 1)
    }
    
    @Test("ExportManager accepts tagManager parameter")
    @MainActor
    func exportManagerWithTagManager() {
        let manager = ExportManager()
        let tagManager = TagManager()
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
    }
    
    @Test("Export tags as JSON")
    @MainActor
    func exportTagsJSON() {
        let manager = ExportManager()
        let tagManager = TagManager()
        tagManager.createTag(name: "Important", color: .red)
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
    
    @Test("PDF export returns valid PDF data")
    func pdfExportReturnsData() {
        let data = PDFExporter.generateReport(
            module: .all,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: TagManager()
        )
        #expect(!data.isEmpty)
        let header = String(data: data.prefix(5), encoding: .utf8)
        #expect(header == "%PDF-")
    }
    
    @Test("PDF export chat module returns valid data")
    func pdfExportChat() {
        let data = PDFExporter.generateReport(
            module: .chat,
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore(),
            tagManager: TagManager()
        )
        #expect(!data.isEmpty)
        let header = String(data: data.prefix(5), encoding: .utf8)
        #expect(header == "%PDF-")
    }
}
