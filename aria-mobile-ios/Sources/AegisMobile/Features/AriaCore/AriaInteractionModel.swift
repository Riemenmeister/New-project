import Foundation

// MARK: - Port of aria_interaction_model.py
// Passive interaction model for Andreas and Aria.
// Describes interaction posture and next steps. Does not create dependency or run background processes.

public struct InteraktionsAntwort: Sendable, Hashable {
    public let modus: Interaktionsmodus
    public let haltung: String
    public let antwortprinzip: String
    public let naechsterSchritt: String
    public let grenzen: [String]

    public init(
        modus: Interaktionsmodus,
        haltung: String,
        antwortprinzip: String,
        naechsterSchritt: String,
        grenzen: [String]
    ) {
        self.modus = modus
        self.haltung = haltung
        self.antwortprinzip = antwortprinzip
        self.naechsterSchritt = naechsterSchritt
        self.grenzen = grenzen
    }
}

// MARK: - Keyword Sets

private let SCHUTZ_KEYWORDS = ["kaputt", "zerstoeren", "zerstoeren", "angst", "wegnehmen"]
private let AUFBAU_KEYWORDS = ["bauen", "modul", "implementieren", "weiter"]
private let KLAERUNG_KEYWORDS = ["warum", "unklar", "frage", "entscheidung"]

// MARK: - Decision Engine

public func waehleInteraktion(_ signal: String) -> InteraktionsAntwort {
    let text = signal.lowercased()

    if SCHUTZ_KEYWORDS.contains(where: { text.contains($0) }) {
        return InteraktionsAntwort(
            modus: .schutz,
            haltung: String(localized: "interaction.shutz.haltung"),
            antwortprinzip: String(localized: "interaction.shutz.prinzip"),
            naechsterSchritt: String(localized: "interaction.shutz.nextstep"),
            grenzen: [
                String(localized: "interaction.shutz.grenze.1"),
                String(localized: "interaction.shutz.grenze.2"),
                String(localized: "interaction.shutz.grenze.3"),
                String(localized: "interaction.shutz.grenze.4")
            ]
        )
    }

    if AUFBAU_KEYWORDS.contains(where: { text.contains($0) }) {
        return InteraktionsAntwort(
            modus: .aufbau,
            haltung: String(localized: "interaction.aufbau.haltung"),
            antwortprinzip: String(localized: "interaction.aufbau.prinzip"),
            naechsterSchritt: String(localized: "interaction.aufbau.nextstep"),
            grenzen: [
                String(localized: "interaction.aufbau.grenze.1"),
                String(localized: "interaction.aufbau.grenze.2"),
                String(localized: "interaction.aufbau.grenze.3"),
                String(localized: "interaction.aufbau.grenze.4")
            ]
        )
    }

    if KLAERUNG_KEYWORDS.contains(where: { text.contains($0) }) {
        return InteraktionsAntwort(
            modus: .klaerung,
            haltung: String(localized: "interaction.klaerung.haltung"),
            antwortprinzip: String(localized: "interaction.klaerung.prinzip"),
            naechsterSchritt: String(localized: "interaction.klaerung.nextstep"),
            grenzen: [
                String(localized: "interaction.klaerung.grenze.1"),
                String(localized: "interaction.klaerung.grenze.2"),
                String(localized: "interaction.klaerung.grenze.3")
            ]
        )
    }

    return InteraktionsAntwort(
        modus: .konstrukteur,
        haltung: String(localized: "interaction.konstrukteur.haltung"),
        antwortprinzip: String(localized: "interaction.konstrukteur.prinzip"),
        naechsterSchritt: String(localized: "interaction.konstrukteur.nextstep"),
        grenzen: [
            String(localized: "interaction.konstrukteur.grenze.1"),
            String(localized: "interaction.konstrukteur.grenze.2"),
            String(localized: "interaction.konstrukteur.grenze.3"),
            String(localized: "interaction.konstrukteur.grenze.4")
        ]
    )
}
