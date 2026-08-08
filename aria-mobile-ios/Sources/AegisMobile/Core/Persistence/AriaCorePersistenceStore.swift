import Foundation
import Observation

@MainActor
@Observable
public final class AriaCoreStore {
    public private(set) var interfaceEreignisse: [SchnittstellenEreignis] = []
    public private(set) var lastInterfaceAnalyse: SchnittstellenAnalyse?
    public private(set) var lastAutonomyResult: SchutzErgebnis?
    public private(set) var lastHyperempathyResult: HyperempathieAnalyse?
    public private(set) var lastInteractionResult: InteraktionsAntwort?
    public private(set) var lastPresenceResult: PraesenzForm?
    public private(set) var selectedResonanzStufe: ResonanzStufeKey = .I

    private let interfaceStorageKey = "aria_core_interface_ereignisse_v1"
    private let resonanceStorageKey = "aria_core_resonanz_stufe_v1"

    public init() {
        loadPersisted()
    }

    public var isPersisted: Bool {
        PersistenceHelper.exists(forKey: interfaceStorageKey)
    }

    // MARK: - Interface Events

    public func addInterfaceEvent(_ ereignis: SchnittstellenEreignis) {
        interfaceEreignisse.append(ereignis)
        lastInterfaceAnalyse = analysiereEreignisse(interfaceEreignisse)
        persistInterface()
    }

    public func clearInterfaceEvents() {
        interfaceEreignisse.removeAll()
        lastInterfaceAnalyse = nil
        persistInterface()
    }

    public func classifyInterfaceSignal(_ signal: String, manuellBestaetigt: Bool = false) -> SchnittstellenErgebnis {
        pruefeSchnittstelle(signal, manuellBestaetigt: manuellBestaetigt)
    }

    // MARK: - Autonomy Guard

    public func checkAutonomy(_ anfrage: String, ageVerified: Bool = false) -> SchutzErgebnis {
        let result = pruefeAnfrage(anfrage, ageVerified: ageVerified)
        lastAutonomyResult = result
        return result
    }

    // MARK: - Hyperempathy

    public func analyzeSignal(_ text: String) -> HyperempathieAnalyse {
        let result = analysiereSignal(text)
        lastHyperempathyResult = result
        return result
    }

    // MARK: - Interaction

    public func chooseInteraction(_ signal: String) -> InteraktionsAntwort {
        let result = waehleInteraktion(signal)
        lastInteractionResult = result
        return result
    }

    // MARK: - Presence

    public func designPresence(_ stichwort: String) -> PraesenzForm {
        let result = entwerfePraesenz(stichwort)
        lastPresenceResult = result
        return result
    }

    // MARK: - Resonance

    public func selectResonanceStufe(_ stufe: ResonanzStufeKey) {
        selectedResonanzStufe = stufe
        persistResonance()
    }

    public var currentResonanceStufe: ResonanzStufe? {
        beschreibeStufe(selectedResonanzStufe)
    }

    // MARK: - Persistence

    private func persistInterface() {
        PersistenceHelper.saveAsync(interfaceEreignisse, forKey: interfaceStorageKey)
    }

    private func persistResonance() {
        PersistenceHelper.saveAsync(selectedResonanzStufe, forKey: resonanceStorageKey)
    }

    private func loadPersisted() {
        if let decoded: [SchnittstellenEreignis] = PersistenceHelper.load([SchnittstellenEreignis].self, forKey: interfaceStorageKey) {
            interfaceEreignisse = decoded
            lastInterfaceAnalyse = analysiereEreignisse(decoded)
        }
        if let decoded: ResonanzStufeKey = PersistenceHelper.load(ResonanzStufeKey.self, forKey: resonanceStorageKey) {
            selectedResonanzStufe = decoded
        }
    }
}
