import Foundation
import SwiftUI

// MARK: - Interface Guard Enums

public enum SchnittstellenStatus: String, Codable, CaseIterable, Identifiable {
    case bereit
    case pruefen
    case stoppen
    case halten
    case bestaetigt

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .bereit: String(localized: "core.status.ready")
        case .pruefen: String(localized: "core.status.checking")
        case .stoppen: String(localized: "core.status.stop")
        case .halten: String(localized: "core.status.hold")
        case .bestaetigt: String(localized: "core.status.confirmed")
        }
    }

    public var color: Color {
        switch self {
        case .bereit: .green
        case .pruefen: .yellow
        case .stoppen: .orange
        case .halten: .red
        case .bestaetigt: .blue
        }
    }
}

public enum Verbindungstyp: String, Codable, CaseIterable, Identifiable {
    case usb = "USB"
    case serial = "Serial/COM"
    case tcp = "TCP/Socket"
    case laufwerk = "Laufwerk/Export"
    case unklar = "Unklar"

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .usb: "USB"
        case .serial: String(localized: "core.connection.serial")
        case .tcp: String(localized: "core.connection.tcp")
        case .laufwerk: String(localized: "core.connection.drive")
        case .unklar: String(localized: "core.connection.unclear")
        }
    }
}

// MARK: - Autonomy Guard Enums

public enum SchutzEntscheidung: String, Codable, CaseIterable, Identifiable {
    case erlaubt
    case umlenken
    case blockieren

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .erlaubt: String(localized: "core.decision.allowed")
        case .umlenken: String(localized: "core.decision.redirect")
        case .blockieren: String(localized: "core.decision.block")
        }
    }

    public var color: Color {
        switch self {
        case .erlaubt: .green
        case .umlenken: .yellow
        case .blockieren: .red
        }
    }
}

// MARK: - Hyperempathy Enums

public enum Polaritaet: String, Codable, CaseIterable, Identifiable {
    case aufbauend
    case belastend
    case ambivalent
    case unklar

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .aufbauend: String(localized: "core.polarity.positive")
        case .belastend: String(localized: "core.polarity.negative")
        case .ambivalent: String(localized: "core.polarity.ambivalent")
        case .unklar: String(localized: "core.polarity.unclear")
        }
    }

    public var color: Color {
        switch self {
        case .aufbauend: .green
        case .belastend: .orange
        case .ambivalent: .purple
        case .unklar: .gray
        }
    }
}

// MARK: - Interaction Enums

public enum Interaktionsmodus: String, Codable, CaseIterable, Identifiable {
    case konstrukteur
    case schutz
    case klaerung
    case aufbau

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .konstrukteur: String(localized: "core.interaction.constructor")
        case .schutz: String(localized: "core.interaction.protection")
        case .klaerung: String(localized: "core.interaction.clarification")
        case .aufbau: String(localized: "core.interaction.buildup")
        }
    }
}

// MARK: - Presence Enums

public enum PraesenzTon: String, Codable, CaseIterable, Identifiable {
    case ruhig
    case klar
    case warm
    case technisch
    case ungeklaert

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .ruhig: String(localized: "core.tone.calm")
        case .klar: String(localized: "core.tone.clear")
        case .warm: String(localized: "core.tone.warm")
        case .technisch: String(localized: "core.tone.technical")
        case .ungeklaert: String(localized: "core.tone.unresolved")
        }
    }
}

// MARK: - Resonance Depth

public enum ResonanzStufeKey: String, Codable, CaseIterable, Identifiable {
    case I, II, III, IV, V

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .I: String(localized: "core.resonance.I")
        case .II: String(localized: "core.resonance.II")
        case .III: String(localized: "core.resonance.III")
        case .IV: String(localized: "core.resonance.IV")
        case .V: String(localized: "core.resonance.V")
        }
    }
}
