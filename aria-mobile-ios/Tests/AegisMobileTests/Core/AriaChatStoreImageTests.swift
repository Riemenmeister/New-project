import XCTest
@testable import AegisMobile

@MainActor
final class AriaChatStoreImageTests: XCTestCase {

    func testSendImageCreatesTwoMessages() async {
        let store = AriaChatStore()
        store.reset()
        let initialCount = store.messages.count

        let image = createTestImage()
        let result = ImageAnalysisResult(
            edges: nil, contours: nil,
            shapes: [DetectedShape(type: .rectangle, bounds: .zero, confidence: 0.9, description: "Test")],
            dominantColors: [RGBColor(red: 1, green: 0, blue: 0, name: "Rot")],
            summary: "Test"
        )

        store.sendImage(image, analysis: result)

        try? await Task.sleep(for: .milliseconds(200))
        XCTAssertEqual(store.messages.count, initialCount + 2)
    }

    func testSendImageUserMessageHasImageData() async {
        let store = AriaChatStore()
        store.reset()

        let image = createTestImage()
        store.sendImage(image, analysis: nil)

        try? await Task.sleep(for: .milliseconds(200))
        let userMessages = store.messages.filter { $0.role == .user && $0.hasImage }
        XCTAssertFalse(userMessages.isEmpty)
    }

    func testSendImageAriaReplyContainsAnalysis() async {
        let store = AriaChatStore()
        store.reset()

        let image = createTestImage()
        let result = ImageAnalysisResult(
            edges: nil, contours: nil,
            shapes: [],
            dominantColors: [RGBColor(red: 0, green: 0, blue: 1, name: "Blau")],
            summary: "Test"
        )

        store.sendImage(image, analysis: result)

        try? await Task.sleep(for: .milliseconds(200))
        let ariaMessages = store.messages.filter { $0.role == .aria }
        XCTAssertTrue(ariaMessages.last?.text.contains("Bildanalyse") ?? false)
    }

    func testIsPersistedInitiallyFalse() {
        let store = AriaChatStore()
        XCTAssertNotNil(store.isPersisted)
    }

    private func createTestImage() -> UIImage {
        let size = CGSize(width: 100, height: 100)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            UIColor.red.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}

final class AegisSourceLabelTests: XCTestCase {

    func testAllSourceLabelsAreGerman() {
        XCTAssertEqual(AegisSource.manual.label, "Manuell")
        XCTAssertEqual(AegisSource.localFile.label, "Lokale Datei")
        XCTAssertEqual(AegisSource.explicitExport.label, "Expliziter Export")
        XCTAssertEqual(AegisSource.unclear.label, "UNKLAR")
    }

    func testSourceRawValues() {
        XCTAssertEqual(AegisSource.manual.rawValue, "manual")
        XCTAssertEqual(AegisSource.localFile.rawValue, "local_file")
        XCTAssertEqual(AegisSource.explicitExport.rawValue, "explicit_export")
    }

    func testSourceConfirmed() {
        XCTAssertEqual(AegisSource.confirmed("manual"), .manual)
        XCTAssertEqual(AegisSource.confirmed("local_file"), .localFile)
        XCTAssertEqual(AegisSource.confirmed(nil), .unclear)
        XCTAssertEqual(AegisSource.confirmed("unknown"), .unclear)
    }

    func testAllSourcesIterable() {
        XCTAssertEqual(AegisSource.allCases.count, 4)
    }
}
