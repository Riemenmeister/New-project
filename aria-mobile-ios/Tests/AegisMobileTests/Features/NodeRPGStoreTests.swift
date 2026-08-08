import XCTest
@testable import AegisMobile

@MainActor
final class NodeRPGStoreTests: XCTestCase {

    func testInitialGrid() {
        let store = NodeRPGStore()
        XCTAssertEqual(store.nodes.count, 64)
        XCTAssertEqual(store.energy, 12)
        XCTAssertEqual(store.insight, 0)
        XCTAssertEqual(store.fortifiedCount, 0)
    }

    func testTrainNodeReducesEnergy() {
        let store = NodeRPGStore()
        let initialEnergy = store.energy
        store.trainNode(id: 0, hostBonus: 0)
        XCTAssertEqual(store.energy, initialEnergy - 1)
    }

    func testTrainNodeIncreasesStrength() {
        let store = NodeRPGStore()
        let initialStrength = store.nodes[0].strength
        store.trainNode(id: 0, hostBonus: 0)
        XCTAssertGreaterThan(store.nodes[0].strength, initialStrength)
    }

    func testTrainNodeIncreasesResonance() {
        let store = NodeRPGStore()
        let initialResonance = store.nodes[0].resonance
        store.trainNode(id: 0, hostBonus: 0)
        XCTAssertEqual(store.nodes[0].resonance, initialResonance + 1)
    }

    func testTrainNodeWithHostBonus() {
        let store = NodeRPGStore()
        store.trainNode(id: 0, hostBonus: 6)
        XCTAssertGreaterThanOrEqual(store.nodes[0].strength, 5)
    }

    func testTrainNodeNoEnergyDoesNothing() {
        let store = NodeRPGStore()
        store.energy = 0
        let initialStrength = store.nodes[0].strength
        store.trainNode(id: 0, hostBonus: 0)
        XCTAssertEqual(store.nodes[0].strength, initialStrength)
    }

    func testStabilizeNodeReducesDrift() {
        let store = NodeRPGStore()
        store.nodes[0].drift = 5
        store.stabilizeNode(id: 0)
        XCTAssertEqual(store.nodes[0].drift, 3)
    }

    func testStabilizeNodeRequires2Energy() {
        let store = NodeRPGStore()
        store.energy = 1
        store.nodes[0].drift = 5
        store.stabilizeNode(id: 0)
        XCTAssertEqual(store.nodes[0].drift, 5)
    }

    func testRestIncreasesEnergy() {
        let store = NodeRPGStore()
        store.energy = 5
        store.rest()
        XCTAssertEqual(store.energy, 9)
    }

    func testRestCappedAt16() {
        let store = NodeRPGStore()
        store.energy = 14
        store.rest()
        XCTAssertEqual(store.energy, 16)
    }

    func testResetGame() {
        let store = NodeRPGStore()
        store.trainNode(id: 0, hostBonus: 0)
        store.trainNode(id: 1, hostBonus: 0)
        store.rest()
        store.resetGame()
        XCTAssertEqual(store.energy, 12)
        XCTAssertEqual(store.insight, 0)
        XCTAssertEqual(store.totalTrainingActions, 0)
    }

    func testProgressPercent() {
        let store = NodeRPGStore()
        XCTAssertEqual(store.progressPercent, 0)
    }

    func testAverageStrength() {
        let store = NodeRPGStore()
        let avg = store.averageStrength
        XCTAssertGreaterThan(avg, 0)
    }

    func testLogDoesNotExceed50() {
        let store = NodeRPGStore()
        for i in 0..<60 {
            store.appendLog("Entry \(i)")
        }
        XCTAssertLessThanOrEqual(store.log.count, 50)
    }

    func testNodeGlyph() {
        let strongNode = NodeRPGNode(id: 0, coordinate: "1.1", strength: 8, resonance: 5, drift: 0)
        XCTAssertEqual(strongNode.glyph, "X")

        let weakNode = NodeRPGNode(id: 1, coordinate: "1.2", strength: 3, resonance: 2, drift: 1)
        XCTAssertEqual(weakNode.glyph, ".")
    }

    func testNodeRoles() {
        XCTAssertEqual(NodeRPGNode(id: 0, coordinate: "1.1", strength: 1, resonance: 1, drift: 0).role, "Warden")
        XCTAssertEqual(NodeRPGNode(id: 1, coordinate: "1.2", strength: 1, resonance: 1, drift: 0).role, "Bridge")
        XCTAssertEqual(NodeRPGNode(id: 2, coordinate: "1.3", strength: 1, resonance: 1, drift: 0).role, "Memory")
        XCTAssertEqual(NodeRPGNode(id: 3, coordinate: "1.4", strength: 1, resonance: 1, drift: 0).role, "Pulse")
    }
}
