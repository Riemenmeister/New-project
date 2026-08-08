import XCTest
@testable import AegisMobile

@MainActor
final class CameraManagerTests: XCTestCase {

    func testInitialState() {
        let manager = CameraManager()
        XCTAssertNil(manager.selectedImage)
        XCTAssertNil(manager.analysisResult)
        XCTAssertFalse(manager.isAnalyzing)
        XCTAssertNil(manager.cameraError)
        XCTAssertFalse(manager.showCamera)
        XCTAssertFalse(manager.showPhotoLibrary)
    }

    func testClearSelection() {
        let manager = CameraManager()
        manager.showCamera = true
        manager.clearSelection()
        XCTAssertNil(manager.selectedImage)
        XCTAssertNil(manager.analysisResult)
        XCTAssertNil(manager.cameraError)
        XCTAssertFalse(manager.showCamera)
    }

    func testCancelAnalysis() {
        let manager = CameraManager()
        manager.cancelAnalysis()
        XCTAssertFalse(manager.isAnalyzing)
    }

    func testAnalyzeWithNoImage() async {
        let manager = CameraManager()
        await manager.analyzeCurrentImage()
        XCTAssertNil(manager.analysisResult)
        XCTAssertFalse(manager.isAnalyzing)
    }

    func testAnalyzeWithImage() async {
        let manager = CameraManager()
        let image = createTestImage()
        manager.selectedImage = image

        await manager.analyzeCurrentImage()

        XCTAssertNotNil(manager.analysisResult)
        XCTAssertFalse(manager.isAnalyzing)
    }

    func testApplyFieldLinesReturnsImage() async {
        let manager = CameraManager()
        let image = createTestImage()
        let lines = [
            FieldLine(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 50, y: 50), color: .red)
        ]

        let result = await manager.applyFieldLines(to: image, lines: lines)
        XCTAssertNotNil(result)
    }

    func testApplyEmptyFieldLines() async {
        let manager = CameraManager()
        let image = createTestImage()

        let result = await manager.applyFieldLines(to: image, lines: [])
        XCTAssertNotNil(result)
    }

    func testAnalysisResultContainsColors() async {
        let manager = CameraManager()
        manager.selectedImage = createColorTestImage(.blue)
        await manager.analyzeCurrentImage()

        XCTAssertNotNil(manager.analysisResult)
        XCTAssertTrue(manager.analysisResult!.dominantColors.contains { $0.name == "Blau" })
    }

    func testFieldLineInit() {
        let line = FieldLine(
            start: CGPoint(x: 10, y: 20),
            end: CGPoint(x: 100, y: 200),
            color: .green,
            lineWidth: 4,
            style: .dashed
        )

        XCTAssertEqual(line.startPoint, CGPoint(x: 10, y: 20))
        XCTAssertEqual(line.endPoint, CGPoint(x: 100, y: 200))
        XCTAssertEqual(line.lineWidth, 4)
        XCTAssertEqual(line.style, .dashed)
    }

    func testFieldLineStyleRawValues() {
        XCTAssertEqual(FieldLine.LineStyle.solid.rawValue, "Durchgezogen")
        XCTAssertEqual(FieldLine.LineStyle.dashed.rawValue, "Gestrichelt")
        XCTAssertEqual(FieldLine.LineStyle.dotted.rawValue, "Gepunktet")
    }

    func testRGBColorSwiftUIColor() {
        let color = RGBColor(red: 1.0, green: 0.0, blue: 0.0, name: "Rot")
        let swiftColor = color.swiftUIColor
        XCTAssertNotNil(swiftColor)
    }

    func testDetectedShapeDescription() {
        let shape = DetectedShape(
            type: .rectangle,
            bounds: CGRect(x: 0, y: 0, width: 100, height: 100),
            confidence: 0.85,
            description: "Test shape"
        )

        XCTAssertEqual(shape.type, .rectangle)
        XCTAssertEqual(shape.confidence, 0.85)
        XCTAssertEqual(shape.description, "Test shape")
    }

    private func createTestImage() -> UIImage {
        let size = CGSize(width: 100, height: 100)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }

    private func createColorTestImage(_ color: UIColor) -> UIImage {
        let size = CGSize(width: 50, height: 50)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
