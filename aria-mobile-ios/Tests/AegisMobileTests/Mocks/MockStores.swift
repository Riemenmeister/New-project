import Foundation
import Observation
@testable import AegisMobile

// MARK: - Mock AriaChatStore

@MainActor
public final class MockAriaChatStore: AriaChatStore {
    public var sendCalled = false
    public var lastSentText = ""
    public var resetCalled = false
    public var resolveCalledWith: UUID?
    public var reopenCalledWith: UUID?

    public override func send(_ text: String, mode: AriaQuestionMode, voice: AriaVoiceMode, hostCount: Int, source: AegisSource) {
        sendCalled = true
        lastSentText = text
        super.send(text, mode: mode, voice: voice, hostCount: hostCount, source: source)
    }

    public override func reset() {
        resetCalled = true
        super.reset()
    }

    public override func resolveCircleback(_ id: UUID) {
        resolveCalledWith = id
        super.resolveCircleback(id)
    }

    public override func reopenCircleback(_ id: UUID) {
        reopenCalledWith = id
        super.reopenCircleback(id)
    }
}

// MARK: - Mock AegisImportStore

@MainActor
public final class MockAegisImportStore: AegisImportStore {
    public var importCalled = false
    public var lastImportSourceName = ""
    public var removeCalledWith: UUID?
    public var resetCalled = false

    public override func importText(_ text: String, sourceName: String, source: AegisSource) {
        importCalled = true
        lastImportSourceName = sourceName
        super.importText(text, sourceName: sourceName, source: source)
    }

    public override func removeBundle(id: UUID) {
        removeCalledWith = id
        super.removeBundle(id: id)
    }

    public override func resetLocalImports() {
        resetCalled = true
        super.resetLocalImports()
    }
}

// MARK: - Mock InterfaceShutdownStore

@MainActor
public final class MockInterfaceShutdownStore: InterfaceShutdownStore {
    public var saveCalled = false
    public var resetDraftCalled = false
    public var clearEntriesCalled = false

    public override func saveDraft() {
        saveCalled = true
        super.saveDraft()
    }

    public override func resetDraft() {
        resetDraftCalled = true
        super.resetDraft()
    }

    public override func clearEntries() {
        clearEntriesCalled = true
        super.clearEntries()
    }
}

// MARK: - Mock AriaCoreStore

@MainActor
public final class MockAriaCoreStore: AriaCoreStore {
    public var classifyCalled = false
    public var autonomyCheckCalled = false
    public var hyperempathyCalled = false
    public var interactionCalled = false
    public var presenceCalled = false
    public var clearEventsCalled = false

    public override func classifyInterfaceSignal(_ signal: String, manuellBestaetigt: Bool = false) -> SchnittstellenErgebnis {
        classifyCalled = true
        return super.classifyInterfaceSignal(signal, manuellBestaetigt: manuellBestaetigt)
    }

    public override func checkAutonomy(_ anfrage: String, ageVerified: Bool = false) -> SchutzErgebnis {
        autonomyCheckCalled = true
        return super.checkAutonomy(anfrage, ageVerified: ageVerified)
    }

    public override func analyzeSignal(_ text: String) -> HyperempathieAnalyse {
        hyperempathyCalled = true
        return super.analyzeSignal(text)
    }

    public override func chooseInteraction(_ signal: String) -> InteraktionsAntwort {
        interactionCalled = true
        return super.chooseInteraction(signal)
    }

    public override func designPresence(_ stichwort: String) -> PraesenzForm {
        presenceCalled = true
        return super.designPresence(stichwort)
    }

    public override func clearInterfaceEvents() {
        clearEventsCalled = true
        super.clearInterfaceEvents()
    }
}

// MARK: - Mock NodeRPGStore

@MainActor
public final class MockNodeRPGStore: NodeRPGStore {
    public var trainCalledWith: Int?
    public var stabilizeCalledWith: Int?
    public var restCalled = false
    public var resetCalled = false

    public override func trainNode(id: Int, hostBonus: Int = 0) {
        trainCalledWith = id
        super.trainNode(id: id, hostBonus: hostBonus)
    }

    public override func stabilizeNode(id: Int) {
        stabilizeCalledWith = id
        super.stabilizeNode(id: id)
    }

    public override func rest() {
        restCalled = true
        super.rest()
    }

    public override func resetGame() {
        resetCalled = true
        super.resetGame()
    }
}
