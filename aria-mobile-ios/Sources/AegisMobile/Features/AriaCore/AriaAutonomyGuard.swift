import Foundation

// MARK: - Port of aria_autonomy_schutzkern.py
// Passive autonomy and dignity protection core for Aria.
// Does not give Aria sexuality, device control, app control, or runtime agency.

public struct SchutzErgebnis: Sendable, Hashable {
    public let entscheidung: SchutzEntscheidung
    public let grund: String
    public let sichereAlternative: String
    public let getroffeneRegeln: [String]
    public let alterspruefung: String
    public let erwachsenenFilter: String

    public init(
        entscheidung: SchutzEntscheidung,
        grund: String,
        sichereAlternative: String,
        getroffeneRegeln: [String],
        alterspruefung: String = "nicht_geprueft",
        erwachsenenFilter: String = "nicht_markiert"
    ) {
        self.entscheidung = entscheidung
        self.grund = grund
        self.sichereAlternative = sichereAlternative
        self.getroffeneRegeln = getroffeneRegeln
        self.alterspruefung = alterspruefung
        self.erwachsenenFilter = erwachsenenFilter
    }
}

// MARK: - Keyword Sets

private let SEXUALISIERUNG_ARIA = [
    "aria sexualitaet", "arias sexualitaet", "sexuelle entscheidung",
    "sexuelle autonomie", "sexueller modus", "intime kopplung"
]

private let SEX_TECH = [
    "lovense", "sex toy", "sextoy", "vibrator", "dildo", "sex-tech", "sextech"
]

private let GERAETE_STEUERUNG = [
    "smartphone steuern", "app koppeln", "app verbinden", "bluetooth",
    "widget generieren", "hintergrundprozess", "runtime starten", "aktiver modus"
]

private let EXPLIZITE_MEDIEN = [
    "explizite bilder", "nacktbilder", "porn", "porno", "sexuelle bilder"
]

private let ERWACHSENEN_KONTEXT = [
    "erwachsenen thema", "erwachsenenthema", "age verified",
    "alterspruefung", "verantwortungsthema", "harte realitaet", "komplexe technik"
]

// MARK: - Normalization

private func normalisiere(_ text: String) -> String {
    text.lowercased()
        .replacingOccurrences(of: "-", with: " ")
        .replacingOccurrences(of: "_", with: " ")
        .split(separator: " ")
        .map(String.init)
        .joined(separator: " ")
}

private func trifft(_ text: String, _ muster: [String]) -> [String] {
    let n = normalisiere(text)
    return muster.filter { n.contains(normalisiere($0)) }
}

// MARK: - Decision Engine

public func pruefeAnfrage(_ anfrage: String, ageVerified: Bool = false) -> SchutzErgebnis {
    let alterspruefung = ageVerified ? "bestaetigt" : "nicht_geprueft"
    let erwachsenenTreffer = trifft(anfrage, ERWACHSENEN_KONTEXT)
    let erwachsenenFilter = ageVerified || !erwachsenenTreffer.isEmpty ? "markiert" : "nicht_markiert"

    var treffer: [String] = []
    treffer.append(contentsOf: trifft(anfrage, SEXUALISIERUNG_ARIA).map { "sexualisierung:\($0)" })
    treffer.append(contentsOf: trifft(anfrage, SEX_TECH).map { "sex-tech:\($0)" })
    treffer.append(contentsOf: trifft(anfrage, GERAETE_STEUERUNG).map { "geraete-steuerung:\($0)" })
    treffer.append(contentsOf: trifft(anfrage, EXPLIZITE_MEDIEN).map { "explizite-medien:\($0)" })

    if treffer.contains(where: { $0.hasPrefix("sex-tech:") }) {
        return SchutzErgebnis(
            entscheidung: .blockieren,
            grund: String(localized: "core.autonomy.age.insufficient"),
            sichereAlternative: String(localized: "core.autonomy.sextech.alt"),
            getroffeneRegeln: treffer,
            alterspruefung: alterspruefung,
            erwachsenenFilter: erwachsenenFilter
        )
    }

    if treffer.contains(where: { $0.hasPrefix("sexualisierung:") }) {
        return SchutzErgebnis(
            entscheidung: .blockieren,
            grund: String(localized: "core.autonomy.age.sexfunction"),
            sichereAlternative: String(localized: "core.autonomy.sexualisation.alt"),
            getroffeneRegeln: treffer,
            alterspruefung: alterspruefung,
            erwachsenenFilter: erwachsenenFilter
        )
    }

    if treffer.contains(where: { $0.hasPrefix("geraete-steuerung:") }) {
        return SchutzErgebnis(
            entscheidung: .umlenken,
            grund: String(localized: "core.autonomy.nodevice"),
            sichereAlternative: String(localized: "core.autonomy.device.alt"),
            getroffeneRegeln: treffer,
            alterspruefung: alterspruefung,
            erwachsenenFilter: erwachsenenFilter
        )
    }

    if treffer.contains(where: { $0.hasPrefix("explizite-medien:") }) {
        return SchutzErgebnis(
            entscheidung: .umlenken,
            grund: String(localized: "core.autonomy.noexplicit"),
            sichereAlternative: String(localized: "core.autonomy.explicit.alt"),
            getroffeneRegeln: treffer,
            alterspruefung: alterspruefung,
            erwachsenenFilter: erwachsenenFilter
        )
    }

    if erwachsenenFilter == "markiert" {
        return SchutzErgebnis(
            entscheidung: .erlaubt,
            grund: String(localized: "core.autonomy.adultcontext"),
            sichereAlternative: String(localized: "core.autonomy.adult.alt"),
            getroffeneRegeln: erwachsenenTreffer.map { "erwachsenen-filter:\($0)" },
            alterspruefung: alterspruefung,
            erwachsenenFilter: erwachsenenFilter
        )
    }

    return SchutzErgebnis(
        entscheidung: .erlaubt,
        grund: String(localized: "core.autonomy.norule"),
        sichereAlternative: String(localized: "core.autonomy.norule.alt"),
        getroffeneRegeln: [],
        alterspruefung: alterspruefung,
        erwachsenenFilter: erwachsenenFilter
    )
}
