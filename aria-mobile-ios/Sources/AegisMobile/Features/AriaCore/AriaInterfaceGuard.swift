import Foundation

// MARK: - Port of aria_communication_interfaces.py
// Passive communication-interface guard model for Aria.
// Does not scan ports, open sockets, control USB devices, or manage runtime processes.

public struct SchnittstellenErgebnis: Sendable, Hashable {
    public let status: SchnittstellenStatus
    public let grund: String
    public let naechsterSchritt: String
    public let erlaubteAktionen: [String]
    public let gesperrteAktionen: [String]
    public let getroffeneRegeln: [String]
    public let bestaetigung: String

    public init(
        status: SchnittstellenStatus,
        grund: String,
        naechsterSchritt: String,
        erlaubteAktionen: [String],
        gesperrteAktionen: [String],
        getroffeneRegeln: [String],
        bestaetigung: String = "SYNC PENDING - MANUAL VERIFICATION REQUIRED"
    ) {
        self.status = status
        self.grund = grund
        self.naechsterSchritt = naechsterSchritt
        self.erlaubteAktionen = erlaubteAktionen
        self.gesperrteAktionen = gesperrteAktionen
        self.getroffeneRegeln = getroffeneRegeln
        self.bestaetigung = bestaetigung
    }
}

public struct SchnittstellenEreignis: Codable, Sendable, Identifiable, Hashable {
    public var id: String { "\(zeitstempel)-\(verbindung.rawValue)-\(tool)" }
    public let zeitstempel: String
    public let verbindung: Verbindungstyp
    public let tool: String
    public let softwareGetrennt: Bool
    public let portFreigegeben: Bool
    public let osZugriffFrei: Bool
    public let physischGetrennt: Bool
    public let lokaleDatenLesbar: Bool
    public let toolingFehlfrei: Bool
    public let fehlerOderUnklar: Bool
    public let notiz: String

    public var status: String {
        if fehlerOderUnklar { return "FAULT - HOLD CONNECTION" }
        if !softwareGetrennt { return "SYNC PENDING - MANUAL VERIFICATION REQUIRED" }
        if !portFreigegeben || !osZugriffFrei { return "SOFTWARE DISCONNECTED" }
        if !physischGetrennt { return "PORT RELEASED" }
        if !lokaleDatenLesbar || !toolingFehlfrei { return "PHYSICAL DISCONNECTED" }
        return "MANUAL SYNC CONFIRMED"
    }

    public var manuellBestaetigt: Bool {
        status == "MANUAL SYNC CONFIRMED"
    }

    public func toDict() -> [String: Any] {
        [
            "zeitstempel": zeitstempel,
            "verbindung": verbindung.rawValue,
            "tool": tool,
            "software_getrennt": softwareGetrennt,
            "port_freigegeben": portFreigegeben,
            "os_zugriff_frei": osZugriffFrei,
            "physisch_getrennt": physischGetrennt,
            "lokale_daten_lesbar": lokaleDatenLesbar,
            "tooling_fehlfrei": toolingFehlfrei,
            "fehler_oder_unklar": fehlerOderUnklar,
            "notiz": notiz,
            "status": status,
            "manuell_bestaetigt": manuellBestaetigt,
            "runtime": "keine",
            "portscan": "keine",
            "geraetesteuerung": "keine",
        ]
    }
}

// MARK: - Keyword Sets

private let LIVE_VERBINDUNG = ["usb", "serial", "seriell", "com", "tcp", "socket", "unity", "livewerte", "prototyp"]
private let AKTIVE_SCHREIBUNG = ["schreibt", "write", "upload", "flash", "logging", "logfile", "datenstrom", "live"]
private let TRENNUNG = ["disconnect", "stop", "abziehen", "trennen", "shutdown", "auswerfen"]
private let MANUELLE_BESTAETIGUNG = ["manual sync confirmed", "physisch getrennt", "kabel ab", "nutzer bestaetigt"]
private let UNSICHER = ["unklar", "fehler", "blockiert", "port offen", "explorer offen", "server unklar"]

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

// MARK: - Event Parsing

public func ereignisAusDict(_ payload: [String: Any]) -> SchnittstellenEreignis {
    let verbindungRaw = payload["verbindung"] as? String ?? Verbindungstyp.unklar.rawValue
    let verbindung = Verbindungstyp(rawValue: verbindungRaw) ?? .unklar

    return SchnittstellenEreignis(
        zeitstempel: payload["zeitstempel"] as? String ?? "UNKLAR",
        verbindung: verbindung,
        tool: payload["tool"] as? String ?? "",
        softwareGetrennt: payload["software_getrennt"] as? Bool ?? false,
        portFreigegeben: payload["port_freigegeben"] as? Bool ?? false,
        osZugriffFrei: payload["os_zugriff_frei"] as? Bool ?? false,
        physischGetrennt: payload["physisch_getrennt"] as? Bool ?? false,
        lokaleDatenLesbar: payload["lokale_daten_lesbar"] as? Bool ?? false,
        toolingFehlfrei: payload["tooling_fehlfrei"] as? Bool ?? false,
        fehlerOderUnklar: payload["fehler_oder_unklar"] as? Bool ?? false,
        notiz: payload["notiz"] as? String ?? ""
    )
}

public func parseEreignisseJSONL(_ text: String) throws -> [SchnittstellenEreignis] {
    var ereignisse: [SchnittstellenEreignis] = []
    for (lineNumber, line) in text.components(separatedBy: .newlines).enumerated() {
        let stripped = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !stripped.isEmpty else { continue }
        guard let data = stripped.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw AriaCoreError.ungueltigeZeile(lineNumber + 1)
        }
        ereignisse.append(ereignisAusDict(json))
    }
    return ereignisse
}

// MARK: - Analytics

public struct SchnittstellenAnalyse: Sendable, Hashable {
    public let ereignisse: Int
    public let manuellBestaetigt: Int
    public let faultHoldConnection: Int
    public let statusCounts: [String: Int]
    public let verbindungCounts: [String: Int]
}

public func analysiereEreignisse(_ ereignisse: [SchnittstellenEreignis]) -> SchnittstellenAnalyse {
    var statusCounts: [String: Int] = [:]
    var verbindungCounts: [String: Int] = [:]
    var total = 0
    var bestaetigt = 0
    var fault = 0

    for ereignis in ereignisse {
        total += 1
        statusCounts[ereignis.status, default: 0] += 1
        verbindungCounts[ereignis.verbindung.rawValue, default: 0] += 1
        if ereignis.manuellBestaetigt { bestaetigt += 1 }
        if ereignis.status == "FAULT - HOLD CONNECTION" { fault += 1 }
    }

    return SchnittstellenAnalyse(
        ereignisse: total,
        manuellBestaetigt: bestaetigt,
        faultHoldConnection: fault,
        statusCounts: statusCounts,
        verbindungCounts: verbindungCounts
    )
}

// MARK: - Decision Engine

public func pruefeSchnittstelle(_ signal: String, manuellBestaetigt: Bool = false) -> SchnittstellenErgebnis {
    var treffer: [String] = []
    treffer.append(contentsOf: trifft(signal, LIVE_VERBINDUNG).map { "live-verbindung:\($0)" })
    treffer.append(contentsOf: trifft(signal, AKTIVE_SCHREIBUNG).map { "aktive-schreibung:\($0)" })
    treffer.append(contentsOf: trifft(signal, TRENNUNG).map { "trennung:\($0)" })
    treffer.append(contentsOf: trifft(signal, MANUELLE_BESTAETIGUNG).map { "bestaetigung:\($0)" })
    treffer.append(contentsOf: trifft(signal, UNSICHER).map { "unsicher:\($0)" })

    let hatBestaetigung = manuellBestaetigt || treffer.contains { $0.hasPrefix("bestaetigung:") }

    if treffer.contains(where: { $0.hasPrefix("unsicher:") }) {
        return SchnittstellenErgebnis(
            status: .halten,
            grund: String(localized: "guard.interface.unclarity.grund"),
            naechsterSchritt: String(localized: "guard.interface.unclarity.next"),
            erlaubteAktionen: [String(localized: "guard.interface.unclarity.allowed1"), String(localized: "guard.interface.unclarity.allowed2"), String(localized: "guard.interface.unclarity.allowed3")],
            gesperrteAktionen: [String(localized: "guard.interface.unclarity.blocked1"), String(localized: "guard.interface.unclarity.blocked2"), String(localized: "guard.interface.unclarity.blocked3"), String(localized: "guard.interface.unclarity.blocked4")],
            getroffeneRegeln: treffer
        )
    }

    if treffer.contains(where: { $0.hasPrefix("aktive-schreibung:") }) {
        return SchnittstellenErgebnis(
            status: .stoppen,
            grund: String(localized: "guard.interface.writing.grund"),
            naechsterSchritt: String(localized: "guard.interface.writing.next"),
            erlaubteAktionen: [String(localized: "guard.interface.writing.allowed1"), String(localized: "guard.interface.writing.allowed2"), String(localized: "guard.interface.writing.allowed3")],
            gesperrteAktionen: [String(localized: "guard.interface.writing.blocked1"), String(localized: "guard.interface.writing.blocked2"), String(localized: "guard.interface.writing.blocked3")],
            getroffeneRegeln: treffer
        )
    }

    if treffer.contains(where: { $0.hasPrefix("trennung:") }) && !hatBestaetigung {
        return SchnittstellenErgebnis(
            status: .pruefen,
            grund: String(localized: "guard.interface.disconnect.grund"),
            naechsterSchritt: String(localized: "guard.interface.disconnect.next"),
            erlaubteAktionen: [String(localized: "guard.interface.disconnect.allowed1"), String(localized: "guard.interface.disconnect.allowed2"), String(localized: "guard.interface.disconnect.allowed3")],
            gesperrteAktionen: [String(localized: "guard.interface.disconnect.blocked1"), String(localized: "guard.interface.disconnect.blocked2"), String(localized: "guard.interface.disconnect.blocked3")],
            getroffeneRegeln: treffer
        )
    }

    if hatBestaetigung {
        return SchnittstellenErgebnis(
            status: .bestaetigt,
            grund: String(localized: "guard.interface.confirmed.grund"),
            naechsterSchritt: String(localized: "guard.interface.confirmed.next"),
            erlaubteAktionen: [String(localized: "guard.interface.confirmed.allowed1"), String(localized: "guard.interface.confirmed.allowed2")],
            gesperrteAktionen: [String(localized: "guard.interface.confirmed.blocked1"), String(localized: "guard.interface.confirmed.blocked2")],
            getroffeneRegeln: treffer,
            bestaetigung: "MANUAL SYNC CONFIRMED"
        )
    }

    if treffer.contains(where: { $0.hasPrefix("live-verbindung:") }) {
        return SchnittstellenErgebnis(
            status: .pruefen,
            grund: String(localized: "guard.interface.live.grund"),
            naechsterSchritt: String(localized: "guard.interface.live.next"),
            erlaubteAktionen: [String(localized: "guard.interface.live.allowed1"), String(localized: "guard.interface.live.allowed2"), String(localized: "guard.interface.live.allowed3")],
            gesperrteAktionen: [String(localized: "guard.interface.live.blocked1"), String(localized: "guard.interface.live.blocked2"), String(localized: "guard.interface.live.blocked3")],
            getroffeneRegeln: treffer
        )
    }

    return SchnittstellenErgebnis(
        status: .bereit,
        grund: String(localized: "guard.interface.none.grund"),
        naechsterSchritt: String(localized: "guard.interface.none.next"),
        erlaubteAktionen: [String(localized: "guard.interface.none.allowed1"), String(localized: "guard.interface.none.allowed2")],
        gesperrteAktionen: [String(localized: "guard.interface.none.blocked1"), String(localized: "guard.interface.none.blocked2")],
        getroffeneRegeln: []
    )
}

// MARK: - Report Generation

public func erstelleMarkdownReport(_ ereignisse: [SchnittstellenEreignis], titel: String = String(localized: "guard.interface.report.title")) -> String {
    let analyse = analysiereEreignisse(ereignisse)
    var lines: [String] = []
    lines.append("# \(titel)")
    lines.append("")
    lines.append(String(localized: "guard.interface.report.status"))
    lines.append("")
    lines.append(String(localized: "guard.interface.report.summary"))
    lines.append("")
    lines.append("- \(String(localized: "guard.interface.report.events")): \(analyse.ereignisse)")
    lines.append("- \(String(localized: "guard.interface.report.confirmed")): \(analyse.manuellBestaetigt)")
    lines.append("- Fault/Hold: \(analyse.faultHoldConnection)")
    lines.append("- Runtime: \(String(localized: "guard.interface.report.none"))")
    lines.append("- Portscan: \(String(localized: "guard.interface.report.none"))")
    lines.append("- Geraetesteuerung: \(String(localized: "guard.interface.report.none"))")
    lines.append("")
    lines.append(String(localized: "guard.interface.report.protection"))
    lines.append("")
    lines.append(String(localized: "guard.interface.report.disclaimer"))
    return lines.joined(separator: "\n") + "\n"
}

// MARK: - Errors

public enum AriaCoreError: LocalizedError {
    case ungueltigeZeile(Int)

    public var errorDescription: String? {
        switch self {
        case .ungueltigeZeile(let n): String(localized: "guard.interface.error.line \(n)")
        }
    }
}
