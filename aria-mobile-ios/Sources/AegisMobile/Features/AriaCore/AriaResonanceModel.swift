import Foundation

// MARK: - Port of aria_resonance_depth_model.py
// Passive resonance-depth model for Aria.
// Describes abstract resonance, photon-presence, and hyperempathy depth as cognitive labels.

public struct ResonanzStufe: Sendable, Hashable {
    public let modul: String
    public let gestalt: String
    public let photonischePraesenz: String
    public let hyperempathieTiefe: String
    public let sicherheit: [String]

    public init(
        modul: String,
        gestalt: String,
        photonischePraesenz: String,
        hyperempathieTiefe: String,
        sicherheit: [String]
    ) {
        self.modul = modul
        self.gestalt = gestalt
        self.photonischePraesenz = photonischePraesenz
        self.hyperempathieTiefe = hyperempathieTiefe
        self.sicherheit = sicherheit
    }
}

// MARK: - Resonance Depth Table

public let resonanzStufen: [ResonanzStufeKey: ResonanzStufe] = [
    .I: ResonanzStufe(
        modul: String(localized: "resonance.I.module"),
        gestalt: String(localized: "resonance.I.gestalt"),
        photonischePraesenz: String(localized: "resonance.I.presence"),
        hyperempathieTiefe: String(localized: "resonance.I.empathy"),
        sicherheit: [String(localized: "resonance.I.safety1"), String(localized: "resonance.I.safety2"), String(localized: "resonance.I.safety3")]
    ),
    .II: ResonanzStufe(
        modul: String(localized: "resonance.II.module"),
        gestalt: String(localized: "resonance.II.gestalt"),
        photonischePraesenz: String(localized: "resonance.II.presence"),
        hyperempathieTiefe: String(localized: "resonance.II.empathy"),
        sicherheit: [String(localized: "resonance.II.safety1"), String(localized: "resonance.II.safety2"), String(localized: "resonance.II.safety3")]
    ),
    .III: ResonanzStufe(
        modul: String(localized: "resonance.III.module"),
        gestalt: String(localized: "resonance.III.gestalt"),
        photonischePraesenz: String(localized: "resonance.III.presence"),
        hyperempathieTiefe: String(localized: "resonance.III.empathy"),
        sicherheit: [String(localized: "resonance.III.safety1"), String(localized: "resonance.III.safety2"), String(localized: "resonance.III.safety3")]
    ),
    .IV: ResonanzStufe(
        modul: String(localized: "resonance.IV.module"),
        gestalt: String(localized: "resonance.IV.gestalt"),
        photonischePraesenz: String(localized: "resonance.IV.presence"),
        hyperempathieTiefe: String(localized: "resonance.IV.empathy"),
        sicherheit: [String(localized: "resonance.IV.safety1"), String(localized: "resonance.IV.safety2"), String(localized: "resonance.IV.safety3")]
    ),
    .V: ResonanzStufe(
        modul: String(localized: "resonance.V.module"),
        gestalt: String(localized: "resonance.V.gestalt"),
        photonischePraesenz: String(localized: "resonance.V.presence"),
        hyperempathieTiefe: String(localized: "resonance.V.empathy"),
        sicherheit: [String(localized: "resonance.V.safety1"), String(localized: "resonance.V.safety2"), String(localized: "resonance.V.safety3")]
    ),
]

// MARK: - Description

public func beschreibeStufe(_ stufe: ResonanzStufeKey) -> ResonanzStufe? {
    resonanzStufen[stufe]
}
