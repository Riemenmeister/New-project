import SwiftUI

@MainActor
@Observable
public final class CameraManager {
    public var selectedImage: UIImage?
    public var analysisResult: ImageAnalysisResult?
    public var isAnalyzing = false
    public var cameraError: String?
    public var showCamera = false
    public var showPhotoLibrary = false

    private let imageAnalyzer = ImageAnalysisEngine()

    public init() {}

    public func analyzeCurrentImage() async {
        guard let image = selectedImage else { return }

        isAnalyzing = true
        analysisResult = nil

        let analyzer = imageAnalyzer
        let result = await Task.detached { @Sendable in
            analyzer.analyze(image: image)
        }.value

        guard !Task.isCancelled else { return }
        analysisResult = result
        isAnalyzing = false
    }

    public func applyFieldLines(to image: UIImage, lines: [FieldLine]) async -> UIImage? {
        let analyzer = imageAnalyzer
        return await Task.detached { @Sendable in
            analyzer.applyFieldLines(to: image, lines: lines)
        }.value
    }

    public func cancelAnalysis() {
        isAnalyzing = false
    }

    public func clearSelection() {
        selectedImage = nil
        analysisResult = nil
        cameraError = nil
        isAnalyzing = false
    }
}


