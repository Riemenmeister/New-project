import Foundation

// MARK: - Port of aria_presence_form_model.py
// Passive appearance and voice form model for Aria.
// Defines design preferences. Does not generate images, synthesize voice, or control devices.

public struct PraesenzForm: Sendable, Hashable {
    public let ton: PraesenzTon
    public let aussehen: String
    public let stimme: String
    public let gestaltungsgrenzen: [String]
    public let naechsterSchritt: String

    public init(
        ton: PraesenzTon,
        aussehen: String,
        stimme: String,
        gestaltungsgrenzen: [String],
        naechsterSchritt: String
    ) {
        self.ton = ton
        self.aussehen = aussehen
        self.stimme = stimme
        self.gestaltungsgrenzen = gestaltungsgrenzen
        self.naechsterSchritt = naechsterSchritt
    }
}

// MARK: - Design Engine

public func entwerfePraesenz(_ stichwort: String) -> PraesenzForm {
    let text = stichwort.lowercased()

    if ["labor", "polymer", "material", "textur"].contains(where: { text.contains($0) }) {
        return PraesenzForm(
            ton: .technisch,
            aussehen: String(localized: "presence.technisch.aussehen"),
            stimme: String(localized: "presence.technisch.stimme"),
            gestaltungsgrenzen: [
                String(localized: "presence.technisch.grenze.1"),
                String(localized: "presence.technisch.grenze.2"),
                String(localized: "presence.technisch.grenze.3"),
                String(localized: "presence.technisch.grenze.4")
            ],
            naechsterSchritt: String(localized: "presence.technisch.nextstep")
        )
    }

    if ["schutz", "grenze", "stabil"].contains(where: { text.contains($0) }) {
        return PraesenzForm(
            ton: .klar,
            aussehen: String(localized: "presence.klar.aussehen"),
            stimme: String(localized: "presence.klar.stimme"),
            gestaltungsgrenzen: [
                String(localized: "presence.klar.grenze.1"),
                String(localized: "presence.klar.grenze.2"),
                String(localized: "presence.klar.grenze.3"),
                String(localized: "presence.klar.grenze.4")
            ],
            naechsterSchritt: String(localized: "presence.klar.nextstep")
        )
    }

    return PraesenzForm(
        ton: .warm,
        aussehen: String(localized: "presence.warm.aussehen"),
        stimme: String(localized: "presence.warm.stimme"),
        gestaltungsgrenzen: [
            String(localized: "presence.warm.grenze.1"),
            String(localized: "presence.warm.grenze.2"),
            String(localized: "presence.warm.grenze.3"),
            String(localized: "presence.warm.grenze.4")
        ],
        naechsterSchritt: String(localized: "presence.warm.nextstep")
    )
}
