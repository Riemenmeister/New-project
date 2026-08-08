import Foundation
import Observation

@MainActor
@Observable
public final class NodeRPGStore {
    public var nodes: [NodeRPGNode]
    public var energy: Int
    public var insight: Int
    public var log: [String]
    public var totalTrainingActions: Int
    public var totalRestCycles: Int

    private let storageKey = "aegis_node_rpg_state_v1"

    public init() {
        if let decoded: SaveState = PersistenceHelper.load(SaveState.self, forKey: storageKey) {
            nodes = decoded.nodes
            energy = decoded.energy
            insight = decoded.insight
            log = decoded.log
            totalTrainingActions = decoded.totalTrainingActions
            totalRestCycles = decoded.totalRestCycles
        } else {
            nodes = NodeRPGNode.startingGrid
            energy = 12
            insight = 0
            log = [String(localized: "rpg.start.log")]
            totalTrainingActions = 0
            totalRestCycles = 0
        }
    }

    public var fortifiedCount: Int {
        nodes.filter { $0.strength >= 8 }.count
    }

    public var averageStrength: Double {
        guard !nodes.isEmpty else { return 0 }
        return Double(nodes.reduce(0) { $0 + $1.strength }) / Double(nodes.count)
    }

    public var averageResonance: Double {
        guard !nodes.isEmpty else { return 0 }
        return Double(nodes.reduce(0) { $0 + $1.resonance }) / Double(nodes.count)
    }

    public var averageDrift: Double {
        guard !nodes.isEmpty else { return 0 }
        return Double(nodes.reduce(0) { $0 + $1.drift }) / Double(nodes.count)
    }

    public var highDriftCount: Int {
        nodes.filter { $0.drift >= 5 }.count
    }

    public var progressPercent: Double {
        Double(fortifiedCount) / 64.0 * 100.0
    }

    public func trainNode(id: Int, hostBonus: Int) {
        guard energy > 0 else { return }
        guard let index = nodes.firstIndex(where: { $0.id == id }) else { return }

        energy -= 1
        insight += 1 + hostBonus / 3
        totalTrainingActions += 1

        nodes[index].strength = min(10, nodes[index].strength + 1 + hostBonus / 2)
        nodes[index].resonance = min(10, nodes[index].resonance + 1)

        appendLog(String(localized: "rpg.train.log"))
        persist()
    }

    public func stabilizeNode(id: Int) {
        guard energy >= 2 else { return }
        guard let index = nodes.firstIndex(where: { $0.id == id }) else { return }

        energy -= 2
        insight += 2
        totalTrainingActions += 1

        nodes[index].strength = min(10, nodes[index].strength + 2)
        nodes[index].drift = max(0, nodes[index].drift - 2)

        appendLog(String(localized: "rpg.stabilize.log"))
        persist()
    }

    public func rest() {
        energy = min(16, energy + 4)
        totalRestCycles += 1
        appendLog(String(localized: "rpg.rest.log"))
        persist()
    }

    public func resetGame() {
        nodes = NodeRPGNode.startingGrid
        energy = 12
        insight = 0
        log = [String(localized: "rpg.start.log")]
        totalTrainingActions = 0
        totalRestCycles = 0
        persist()
    }

    public func appendLog(_ entry: String) {
        log.append(entry)
        if log.count > 50 {
            log = Array(log.suffix(50))
        }
    }

    private func persist() {
        let state = SaveState(
            nodes: nodes,
            energy: energy,
            insight: insight,
            log: log,
            totalTrainingActions: totalTrainingActions,
            totalRestCycles: totalRestCycles
        )
        PersistenceHelper.saveAsync(state, forKey: storageKey)
    }

    private struct SaveState: Codable {
        let nodes: [NodeRPGNode]
        let energy: Int
        let insight: Int
        let log: [String]
        let totalTrainingActions: Int
        let totalRestCycles: Int
    }
}
