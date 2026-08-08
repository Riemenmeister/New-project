import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

public struct ImageAnalysisEngine: Sendable {

    private static let sharedContext = CIContext()

    public init() {}

    public func analyze(image: UIImage) -> ImageAnalysisResult {
        guard let cgImage = image.cgImage else {
            return ImageAnalysisResult(edges: nil, contours: nil, shapes: [], dominantColors: [], summary: String(localized: "analysis.error"))
        }
        let ciImage = CIImage(cgImage: cgImage)

        let edges = extractEdges(from: ciImage)
        let contours = extractContours(from: ciImage)
        let shapes = detectShapes(from: edges)
        let colors = extractDominantColors(from: image)
        let summary = buildSummary(shapes: shapes, colors: colors)

        return ImageAnalysisResult(
            edges: edges,
            contours: contours,
            shapes: shapes,
            dominantColors: colors,
            summary: summary
        )
    }

    public func applyFieldLines(to image: UIImage, lines: [FieldLine]) -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }

        let renderer = UIGraphicsImageRenderer(size: image.size)
        return renderer.image { context in
            context.cgContext.draw(cgImage, in: CGRect(origin: .zero, size: image.size))

            for line in lines {
                context.cgContext.setStrokeColor(line.color.cgColor ?? UIColor.blue.cgColor)
                context.cgContext.setLineWidth(line.lineWidth)

                switch line.style {
                case .solid:
                    break
                case .dashed:
                    context.cgContext.setLineDash(phase: 0, lengths: [10, 5])
                case .dotted:
                    context.cgContext.setLineDash(phase: 0, lengths: [2, 4])
                }

                context.cgContext.move(to: line.startPoint)
                context.cgContext.addLine(to: line.endPoint)
                context.cgContext.strokePath()
                context.cgContext.setLineDash(phase: 0, lengths: [])
            }
        }
    }

    // MARK: - Edge Detection

    private func extractEdges(from image: CIImage) -> UIImage? {
        let context = Self.sharedContext

        let edgesFilter = CIFilter.cannyEdgeDetection()
        edgesFilter.inputImage = image
        edgesFilter.intensity = 0.8

        guard let output = edgesFilter.outputImage,
              let cgImage = context.createCGImage(output, from: output.extent) else {
            return fallbackEdgeDetection(from: image, context: context)
        }
        return UIImage(cgImage: cgImage)
    }

    private func fallbackEdgeDetection(from image: CIImage, context: CIContext) -> UIImage? {
        let sobelFilter = CIFilter.sobelEdgeDetection()
        sobelFilter.inputImage = image
        sobelFilter.scale = 1.0

        guard let output = sobelFilter.outputImage,
              let cgImage = context.createCGImage(output, from: output.extent) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }

    // MARK: - Contour Extraction

    private func extractContours(from image: CIImage) -> UIImage? {
        let context = Self.sharedContext

        let thresholdFilter = CIFilter.colorThreshold()
        thresholdFilter.inputImage = image
        thresholdFilter.threshold = 0.5

        guard let output = thresholdFilter.outputImage,
              let cgImage = context.createCGImage(output, from: output.extent) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }

    // MARK: - Shape Detection

    private func detectShapes(from edgeImage: UIImage?) -> [DetectedShape] {
        guard let edgeImage, let cgImage = edgeImage.cgImage else { return [] }

        var shapes: [DetectedShape] = []

        let width = cgImage.width
        let height = cgImage.height
        let blockSize = max(width, height) / 8

        for row in stride(from: 0, to: height, by: blockSize) {
            for col in stride(from: 0, to: width, by: blockSize) {
                let blockRect = CGRect(x: col, y: row, width: blockSize, height: blockSize)
                if let shape = analyzeBlock(cgImage: cgImage, rect: blockRect) {
                    shapes.append(shape)
                }
            }
        }

        return shapes
    }

    private func analyzeBlock(cgImage: CGImage, rect: CGRect) -> DetectedShape? {
        guard let dataProvider = cgImage.dataProvider,
              let data = dataProvider.data,
              let pixelData = CFDataGetBytePtr(data) else {
            return nil
        }

        let bytesPerPixel = 4
        let bytesPerRow = cgImage.bytesPerRow
        let totalPixels = Int(rect.width * rect.height)
        var edgePixels = 0

        for y in Int(rect.minY)..<Int(rect.maxY) {
            for x in Int(rect.minX)..<Int(rect.maxX) {
                let offset = y * bytesPerRow + x * bytesPerPixel
                let pixel = pixelData[offset]
                if pixel > 128 {
                    edgePixels += 1
                }
            }
        }

        let density = Double(edgePixels) / Double(max(totalPixels, 1))

        guard density > 0.05 else { return nil }

        if density > 0.3 && density < 0.6 {
            return DetectedShape(
                type: .rectangle,
                bounds: rect,
                confidence: min(density * 2, 0.95),
                description: "\(String(localized: "analysis.shape.rectangle.desc")) (\(String(format: "%.0f", density * 100))%)"
            )
        } else if density > 0.15 && density < 0.35 {
            return DetectedShape(
                type: .circle,
                bounds: rect,
                confidence: min(density * 3, 0.9),
                description: "\(String(localized: "analysis.shape.circle.desc")) (\(String(format: "%.0f", density * 100))%)"
            )
        } else if density > 0.08 && density < 0.2 {
            return DetectedShape(
                type: .line,
                bounds: rect,
                confidence: min(density * 4, 0.85),
                description: "\(String(localized: "analysis.shape.line.desc")) (\(String(format: "%.0f", density * 100))%)"
            )
        } else if density >= 0.6 {
            return DetectedShape(
                type: .complex,
                bounds: rect,
                confidence: min(density, 0.95),
                description: "\(String(localized: "analysis.shape.complex.desc")) (\(String(format: "%.0f", density * 100))%)"
            )
        }

        return nil
    }

    // MARK: - Color Extraction

    private func extractDominantColors(from image: UIImage) -> [RGBColor] {
        guard let cgImage = image.cgImage else { return [] }

        let size = 64
        let rect = CGRect(x: 0, y: 0, width: size, height: size)

        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
        let thumbnail = renderer.image { context in
            context.cgContext.draw(cgImage, in: rect)
        }

        guard let thumbCG = thumbnail.cgImage,
              let dataProvider = thumbCG.dataProvider,
              let data = dataProvider.data,
              let pixelData = CFDataGetBytePtr(data) else {
            return []
        }

        var colorBuckets: [String: (r: Int, g: Int, b: Int, count: Int)] = [:]
        let bytesPerPixel = 4
        let bytesPerRow = thumbCG.bytesPerRow

        for y in 0..<size {
            for x in 0..<size {
                let offset = y * bytesPerRow + x * bytesPerPixel
                let r = Int(pixelData[offset])
                let g = Int(pixelData[offset + 1])
                let b = Int(pixelData[offset + 2])

                let bucketR = r / 32 * 32
                let bucketG = g / 32 * 32
                let bucketB = b / 32 * 32

                let key = "\(bucketR),\(bucketG),\(bucketB)"
                if var existing = colorBuckets[key] {
                    existing.r += r
                    existing.g += g
                    existing.b += b
                    existing.count += 1
                    colorBuckets[key] = existing
                } else {
                    colorBuckets[key] = (r, g, b, 1)
                }
            }
        }

        let sorted = colorBuckets.values.sorted { $0.count > $1.count }
        let topColors = sorted.prefix(5)

        return topColors.map { entry in
            let r = Double(entry.r / entry.count) / 255.0
            let g = Double(entry.g / entry.count) / 255.0
            let b = Double(entry.b / entry.count) / 255.0
            return RGBColor(
                red: r, green: g, blue: b,
                name: colorName(r: r, g: g, b: b)
            )
        }
    }

    private func colorName(r: Double, g: Double, b: Double) -> String {
        if r > 0.7 && g < 0.3 && b < 0.3 { return String(localized: "analysis.color.red") }
        if r < 0.3 && g > 0.7 && b < 0.3 { return String(localized: "analysis.color.green") }
        if r < 0.3 && g < 0.3 && b > 0.7 { return String(localized: "analysis.color.blue") }
        if r > 0.7 && g > 0.7 && b < 0.3 { return String(localized: "analysis.color.yellow") }
        if r > 0.7 && g < 0.3 && b > 0.7 { return String(localized: "analysis.color.magenta") }
        if r < 0.3 && g > 0.7 && b > 0.7 { return String(localized: "analysis.color.cyan") }
        if r > 0.7 && g > 0.5 && b < 0.3 { return String(localized: "analysis.color.orange") }
        if r < 0.3 && g < 0.3 && b < 0.3 { return String(localized: "analysis.color.black") }
        if r > 0.8 && g > 0.8 && b > 0.8 { return String(localized: "analysis.color.white") }
        if r > 0.5 && g < 0.4 && b < 0.3 { return String(localized: "analysis.color.brown") }
        return String(localized: "analysis.color.gray")
    }

    // MARK: - Summary

    private func buildSummary(shapes: [DetectedShape], colors: [RGBColor]) -> String {
        var parts: [String] = []

        if shapes.isEmpty {
            parts.append(String(localized: "analysis.noshapes"))
        } else {
            let grouped = Dictionary(grouping: shapes) { $0.type }
            for (type, group) in grouped {
                parts.append("\(group.count)x \(type.rawValue)")
            }
        }

        if !colors.isEmpty {
            let names = colors.prefix(3).map { $0.name }
            parts.append("\(String(localized: "analysis.dominantcolors"))\(names.joined(separator: ", "))")
        }

        return parts.joined(separator: "\n")
    }
}
