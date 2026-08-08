import XCTest
@testable import AegisMobile

final class ImageAnalysisEngineTests: XCTestCase {

    func testAnalyzeWithSolidColorImage() {
        let size = CGSize(width: 100, height: 100)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            UIColor.red.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }

        let engine = ImageAnalysisEngine()
        let result = engine.analyze(image: image)

        XCTAssertNotNil(result)
        XCTAssertFalse(result.dominantColors.isEmpty)
        XCTAssertEqual(result.dominantColors.first?.name, "Rot")
    }

    func testAnalyzeWithBlueImage() {
        let size = CGSize(width: 100, height: 100)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            UIColor.blue.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }

        let engine = ImageAnalysisEngine()
        let result = engine.analyze(image: image)

        XCTAssertNotNil(result)
        XCTAssertEqual(result.dominantColors.first?.name, "Blau")
    }

    func testAnalyzeWithMixedColors() {
        let size = CGSize(width: 100, height: 100)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 50, height: 100))
            UIColor.blue.setFill()
            context.fill(CGRect(x: 50, y: 0, width: 50, height: 100))
        }

        let engine = ImageAnalysisEngine()
        let result = engine.analyze(image: image)

        XCTAssertNotNil(result)
        XCTAssertGreaterThanOrEqual(result.dominantColors.count, 2)
    }

    func testColorNameRed() {
        let engine = ImageAnalysisEngine()
        let result = engine.analyze(image: createColorImage(.red))
        XCTAssertTrue(result.dominantColors.contains { $0.name == "Rot" })
    }

    func testColorNameGreen() {
        let engine = ImageAnalysisEngine()
        let result = engine.analyze(image: createColorImage(.green))
        XCTAssertTrue(result.dominantColors.contains { $0.name == "Gruen" })
    }

    func testColorNameBlack() {
        let engine = ImageAnalysisEngine()
        let result = engine.analyze(image: createColorImage(.black))
        XCTAssertTrue(result.dominantColors.contains { $0.name == "Schwarz" })
    }

    func testColorNameWhite() {
        let engine = ImageAnalysisEngine()
        let result = engine.analyze(image: createColorImage(.white))
        XCTAssertTrue(result.dominantColors.contains { $0.name == "Weiss" })
    }

    func testApplyFieldLines() {
        let size = CGSize(width: 200, height: 200)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }

        let lines = [
            FieldLine(start: CGPoint(x: 0, y: 0), end: CGPoint(x: 200, y: 200), color: .red, lineWidth: 3),
            FieldLine(start: CGPoint(x: 200, y: 0), end: CGPoint(x: 0, y: 200), color: .blue, lineWidth: 2, style: .dashed)
        ]

        let engine = ImageAnalysisEngine()
        let result = engine.applyFieldLines(to: image, lines: lines)

        XCTAssertNotNil(result)
    }

    func testApplyEmptyFieldLines() {
        let size = CGSize(width: 100, height: 100)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }

        let engine = ImageAnalysisEngine()
        let result = engine.applyFieldLines(to: image, lines: [])

        XCTAssertNotNil(result)
    }

    func testFieldLineStyleCases() {
        XCTAssertEqual(FieldLine.LineStyle.allCases.count, 3)
        XCTAssertTrue(FieldLine.LineStyle.allCases.contains(.solid))
        XCTAssertTrue(FieldLine.LineStyle.allCases.contains(.dashed))
        XCTAssertTrue(FieldLine.LineStyle.allCases.contains(.dotted))
    }

    func testDetectedShapeTypes() {
        XCTAssertEqual(DetectedShape.ShapeType.allCases.count, 6)
    }

    func testSummaryWithNoShapes() {
        let engine = ImageAnalysisEngine()
        let result = engine.analyze(image: createColorImage(.gray))
        XCTAssertTrue(result.summary.contains("Keine klaren Formen"))
    }

    private func createColorImage(_ color: UIColor) -> UIImage {
        let size = CGSize(width: 50, height: 50)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
