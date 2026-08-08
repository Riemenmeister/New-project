import Foundation

// MARK: - Node RPG Node

public struct NodeRPGNode: Identifiable, Hashable, Codable, Sendable {
    public let id: Int
    public let coordinate: String
    public var strength: Int
    public var resonance: Int
    public var drift: Int

    public var role: String {
        switch id % 4 {
        case 0: "Warden"
        case 1: "Bridge"
        case 2: "Memory"
        default: "Pulse"
        }
    }

    public var glyph: String {
        strength >= 8 ? "X" : "."
    }

    public init(id: Int, coordinate: String, strength: Int, resonance: Int, drift: Int) {
        self.id = id
        self.coordinate = coordinate
        self.strength = strength
        self.resonance = resonance
        self.drift = drift
    }

    public static let startingGrid: [NodeRPGNode] = {
        (0..<64).map { index in
            let row = index / 8 + 1
            let column = index % 8 + 1
            return NodeRPGNode(
                id: index,
                coordinate: "\(row).\(column)",
                strength: 2 + index % 4,
                resonance: 1 + index % 3,
                drift: index % 6
            )
        }
    }()
}
