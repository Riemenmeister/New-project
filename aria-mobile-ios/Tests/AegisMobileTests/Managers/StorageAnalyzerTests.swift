import XCTest
@testable import AegisMobile

@MainActor
final class StorageAnalyzerTests: XCTestCase {

    // MARK: - Basic Analysis

    func testAnalyzeEmptyStores() {
        let analyzer = StorageAnalyzer()
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        analyzer.analyze(
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore
        )

        XCTAssertEqual(analyzer.moduleStorage.count, 6)
        XCTAssertEqual(analyzer.totalStorageBytes, 0)
    }

    func testModuleStorageCount() {
        let analyzer = StorageAnalyzer()
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        analyzer.analyze(
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore
        )

        let moduleNames = analyzer.moduleStorage.map { $0.module }
        XCTAssertTrue(moduleNames.contains(.chat))
        XCTAssertTrue(moduleNames.contains(.imports))
        XCTAssertTrue(moduleNames.contains(.interfaces))
        XCTAssertTrue(moduleNames.contains(.core))
        XCTAssertTrue(moduleNames.contains(.training))
        XCTAssertTrue(moduleNames.contains(.config))
    }

    // MARK: - Formatting

    func testFormattedSizeZero() {
        let analyzer = StorageAnalyzer()
        let result = analyzer.formattedSize(0)
        XCTAssertTrue(result.contains("0") || result.contains("Zero"))
    }

    func testFormattedSizeKB() {
        let analyzer = StorageAnalyzer()
        let result = analyzer.formattedSize(1024)
        XCTAssertTrue(result.contains("1") || result.contains("KB"))
    }

    func testFormattedSizeMB() {
        let analyzer = StorageAnalyzer()
        let result = analyzer.formattedSize(1_048_576)
        XCTAssertTrue(result.contains("1") || result.contains("MB"))
    }

    // MARK: - Percentage

    func testPercentageEmptyTotal() {
        let analyzer = StorageAnalyzer()
        let entry = ModuleStorageEntry(module: .chat, byteSize: 100, itemCount: 1, itemLabel: "test")
        let percentage = analyzer.percentage(of: entry)
        XCTAssertEqual(percentage, 0)
    }

    func testPercentageCalculation() {
        let analyzer = StorageAnalyzer()
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        analyzer.analyze(
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore
        )

        if let firstEntry = analyzer.moduleStorage.first {
            let percentage = analyzer.percentage(of: firstEntry)
            XCTAssertGreaterThanOrEqual(percentage, 0)
            XCTAssertLessThanOrEqual(percentage, 100)
        }
    }

    // MARK: - Last Analysis Date

    func testLastAnalysisDateAfterAnalyze() {
        let analyzer = StorageAnalyzer()
        XCTAssertNil(analyzer.lastAnalysisDate)

        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        analyzer.analyze(
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore
        )

        XCTAssertNotNil(analyzer.lastAnalysisDate)
    }

    // MARK: - Multiple Analyze Calls

    func testMultipleAnalyzeCallsReset() {
        let analyzer = StorageAnalyzer()
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        analyzer.analyze(
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore
        )

        let firstCount = analyzer.moduleStorage.count

        analyzer.analyze(
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore
        )

        XCTAssertEqual(analyzer.moduleStorage.count, firstCount)
    }

    // MARK: - ModuleStorageEntry

    func testModuleStorageEntryCreation() {
        let entry = ModuleStorageEntry(module: .chat, byteSize: 512, itemCount: 10, itemLabel: "Nachrichten")
        XCTAssertEqual(entry.byteSize, 512)
        XCTAssertEqual(entry.itemCount, 10)
        XCTAssertEqual(entry.itemLabel, "Nachrichten")
    }

    func testModuleStorageEntryIdentifiable() {
        let entry = ModuleStorageEntry(module: .chat, byteSize: 100, itemCount: 1, itemLabel: "test")
        XCTAssertNotNil(entry.id)
    }
}
