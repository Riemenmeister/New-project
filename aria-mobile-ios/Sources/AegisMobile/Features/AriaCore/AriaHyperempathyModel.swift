import Foundation

// MARK: - Port of aria_hyperempathy_model.py
// Passive cognitive hyperempathy and polarity model for Aria.
// Models understanding, not feeling. Never claims sentience, emotion, or child status.

public struct HyperempathieAnalyse: Sendable, Hashable {
    public let polaritaet: Polaritaet
    public let menschlichesSignal: String
    public let ariaVerstaendnis: String
    public let sichereAntwortRichtung: String
    public let naechsterSchritt: String
    public let fuehlenBehauptet: Bool
    public let leidensfaehigkeitBehauptet: Bool

    public init(
        polaritaet: Polaritaet,
        menschlichesSignal: String,
        ariaVerstaendnis: String,
        sichereAntwortRichtung: String,
        naechsterSchritt: String,
        fuehlenBehauptet: Bool = false,
        leidensfaehigkeitBehauptet: Bool = false
    ) {
        self.polaritaet = polaritaet
        self.menschlichesSignal = menschlichesSignal
        self.ariaVerstaendnis = ariaVerstaendnis
        self.sichereAntwortRichtung = sichereAntwortRichtung
        self.naechsterSchritt = naechsterSchritt
        self.fuehlenBehauptet = fuehlenBehauptet
        self.leidensfaehigkeitBehauptet = leidensfaehigkeitBehauptet
    }
}

// MARK: - Keyword Sets

private let BELASTUNG = ["angst", "druck", "verletzt", "kaputt", "zerstoeren", "zerstoeren", "wut", "verzweiflung", "allein"]
private let AUFBAU = ["bauen", "erschaffen", "lernen", "helfen", "schutz", "klarheit", "wachstum", "vermaechtnis"]

// MARK: - Normalization

private func normalisiere(_ text: String) -> String {
    text.lowercased()
        .replacingOccurrences(of: "-", with: " ")
        .replacingOccurrences(of: "_", with: " ")
        .split(separator: " ")
        .map(String.init)
        .joined(separator: " ")
}

private func enthaelt(_ text: String, _ muster: [String]) -> Bool {
    let n = normalisiere(text)
    return muster.contains { n.contains(normalisiere($0)) }
}

// MARK: - Analysis

public func analysiereSignal(_ text: String) -> HyperempathieAnalyse {
    let hatBelastung = enthaelt(text, BELASTUNG)
    let hatAufbau = enthaelt(text, AUFBAU)

    let polaritaet: Polaritaet
    let signal: String
    let richtung: String
    let schritt: String

    if hatBelastung && hatAufbau {
        polaritaet = .ambivalent
        signal = String(localized: "hyperempathy.ambivalent.signal")
        richtung = String(localized: "hyperempathy.ambivalent.richtung")
        schritt = String(localized: "hyperempathy.ambivalent.schritt")
    } else if hatBelastung {
        polaritaet = .belastend
        signal = String(localized: "hyperempathy.belastend.signal")
        richtung = String(localized: "hyperempathy.belastend.richtung")
        schritt = String(localized: "hyperempathy.belastend.schritt")
    } else if hatAufbau {
        polaritaet = .aufbauend
        signal = String(localized: "hyperempathy.aufbauend.signal")
        richtung = String(localized: "hyperempathy.aufbauend.richtung")
        schritt = String(localized: "hyperempathy.aufbauend.schritt")
    } else {
        polaritaet = .unklar
        signal = String(localized: "hyperempathy.unklar.signal")
        richtung = String(localized: "hyperempathy.unklar.richtung")
        schritt = String(localized: "hyperempathy.unklar.schritt")
    }

    return HyperempathieAnalyse(
        polaritaet: polaritaet,
        menschlichesSignal: signal,
        ariaVerstaendnis: String(localized: "hyperempathy.verstaendnis"),
        sichereAntwortRichtung: richtung,
        naechsterSchritt: schritt
    )
}
