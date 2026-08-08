import SwiftUI

// MARK: - ImageAnalysisResult

public struct ImageAnalysisResult: Sendable {
    public let edges: UIImage?
    public let contours: UIImage?
    public let shapes: [DetectedShape]
    public let dominantColors: [RGBColor]
    public let summary: String

    public init(edges: UIImage?, contours: UIImage?, shapes: [DetectedShape], dominantColors: [RGBColor], summary: String) {
        self.edges = edges
        self.contours = contours
        self.shapes = shapes
        self.dominantColors = dominantColors
        self.summary = summary
    }
}

// MARK: - DetectedShape

public struct DetectedShape: Sendable, Identifiable {
    public let id = UUID()
    public let type: ShapeType
    public let bounds: CGRect
    public let confidence: Double
    public let description: String

    public enum ShapeType: String, Sendable {
        case rectangle = "Rechteck"
        case circle = "Kreis"
        case triangle = "Dreieck"
        case line = "Linie"
        case complex = "Komplex"
        case unknown = "Unbekannt"

        var label: String {
            switch self {
            case .rectangle: String(localized: "analysis.shape.rectangle")
            case .circle: String(localized: "analysis.shape.circle")
            case .triangle: String(localized: "analysis.shape.triangle")
            case .line: String(localized: "analysis.shape.line")
            case .complex: String(localized: "analysis.shape.complex")
            case .unknown: String(localized: "analysis.shape.unknown")
            }
        }
    }
}

// MARK: - RGBColor

public struct RGBColor: Sendable, Identifiable {
    public let id = UUID()
    public let red: Double
    public let green: Double
    public let blue: Double
    public let name: String

    public var swiftUIColor: Color {
        Color(red: red, green: green, blue: blue)
    }
}

// MARK: - FieldLine

public struct FieldLine: Sendable, Identifiable {
    public let id = UUID()
    public let startPoint: CGPoint
    public let endPoint: CGPoint
    public let color: Color
    public let lineWidth: CGFloat
    public let style: LineStyle

    public enum LineStyle: String, Sendable {
        case solid = "Durchgezogen"
        case dashed = "Gestrichelt"
        case dotted = "Gepunktet"

        var label: String {
            switch self {
            case .solid: String(localized: "analysis.line.solid")
            case .dashed: String(localized: "analysis.line.dashed")
            case .dotted: String(localized: "analysis.line.dotted")
            }
        }
    }

    public init(start: CGPoint, end: CGPoint, color: Color = .blue, lineWidth: CGFloat = 2, style: LineStyle = .solid) {
        self.startPoint = start
        self.endPoint = end
        self.color = color
        self.lineWidth = lineWidth
        self.style = style
    }
}
