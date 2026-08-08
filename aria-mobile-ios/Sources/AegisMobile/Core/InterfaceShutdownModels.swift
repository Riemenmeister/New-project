import Foundation
import SwiftUI

public enum InterfaceKind: String, Codable, CaseIterable, Identifiable {
    case usb = "USB"
    case serial = "Serial/COM"
    case tcp = "TCP/Socket"
    case drive = "Laufwerk/Export"
    case unknown = "Unklar"

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .usb: "USB"
        case .serial: String(localized: "interfaces.kind.serial")
        case .tcp: String(localized: "interfaces.kind.tcp")
        case .drive: String(localized: "interfaces.kind.drive")
        case .unknown: String(localized: "interfaces.kind.unclear")
        }
    }
}

public enum InterfaceStatus: String, Codable, CaseIterable, Identifiable {
    case pending = "SYNC PENDING - MANUAL VERIFICATION REQUIRED"
    case softwareDisconnected = "SOFTWARE DISCONNECTED"
    case portReleased = "PORT RELEASED"
    case physicalDisconnected = "PHYSICAL DISCONNECTED"
    case manualConfirmed = "MANUAL SYNC CONFIRMED"
    case fault = "FAULT - HOLD CONNECTION"

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .pending: String(localized: "interfaces.status.pending")
        case .softwareDisconnected: String(localized: "interfaces.status.disconnected")
        case .portReleased: String(localized: "interfaces.status.portreleased")
        case .physicalDisconnected: String(localized: "interfaces.status.physical")
        case .manualConfirmed: String(localized: "interfaces.status.confirmed")
        case .fault: String(localized: "interfaces.status.fault")
        }
    }

    public var color: Color {
        switch self {
        case .pending: .orange
        case .softwareDisconnected: .yellow
        case .portReleased: .blue
        case .physicalDisconnected: .purple
        case .manualConfirmed: .green
        case .fault: .red
        }
    }
}

public struct InterfaceShutdownDraft {
    public var kind: InterfaceKind = .usb
    public var toolName = ""
    public var softwareDisconnected = false
    public var portReleased = false
    public var osAccessClear = false
    public var physicallyDisconnected = false
    public var localDataReadable = false
    public var toolingHealthy = false
    public var unclearOrFault = false
    public var notes = ""

    public init() {}

    public var status: InterfaceStatus {
        if unclearOrFault {
            return .fault
        }
        if !softwareDisconnected {
            return .pending
        }
        if !portReleased || !osAccessClear {
            return .softwareDisconnected
        }
        if !physicallyDisconnected {
            return .portReleased
        }
        if !localDataReadable || !toolingHealthy {
            return .physicalDisconnected
        }
        return .manualConfirmed
    }

    public var canConfirm: Bool {
        status == .manualConfirmed
    }

    public mutating func reset() {
        self = InterfaceShutdownDraft()
    }
}

public struct InterfaceShutdownEntry: Identifiable, Codable, Hashable {
    public let id: UUID
    public let createdAt: Date
    public let kind: InterfaceKind
    public let toolName: String
    public let softwareDisconnected: Bool
    public let portReleased: Bool
    public let osAccessClear: Bool
    public let physicallyDisconnected: Bool
    public let localDataReadable: Bool
    public let toolingHealthy: Bool
    public let unclearOrFault: Bool
    public let status: InterfaceStatus
    public let notes: String

    public init(draft: InterfaceShutdownDraft, createdAt: Date = Date()) {
        id = UUID()
        self.createdAt = createdAt
        kind = draft.kind
        toolName = draft.toolName.trimmingCharacters(in: .whitespacesAndNewlines)
        softwareDisconnected = draft.softwareDisconnected
        portReleased = draft.portReleased
        osAccessClear = draft.osAccessClear
        physicallyDisconnected = draft.physicallyDisconnected
        localDataReadable = draft.localDataReadable
        toolingHealthy = draft.toolingHealthy
        unclearOrFault = draft.unclearOrFault
        status = draft.status
        notes = draft.notes.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public var analyticsPayload: InterfaceShutdownAnalyticsPayload {
        InterfaceShutdownAnalyticsPayload(entry: self)
    }
}

public struct InterfaceShutdownAnalyticsPayload: Codable, Hashable {
    public let zeitstempel: String
    public let verbindung: String
    public let tool: String
    public let softwareGetrennt: Bool
    public let portFreigegeben: Bool
    public let osZugriffFrei: Bool
    public let physischGetrennt: Bool
    public let lokaleDatenLesbar: Bool
    public let toolingFehlfrei: Bool
    public let fehlerOderUnklar: Bool
    public let notiz: String

    enum CodingKeys: String, CodingKey {
        case zeitstempel
        case verbindung
        case tool
        case softwareGetrennt = "software_getrennt"
        case portFreigegeben = "port_freigegeben"
        case osZugriffFrei = "os_zugriff_frei"
        case physischGetrennt = "physisch_getrennt"
        case lokaleDatenLesbar = "lokale_daten_lesbar"
        case toolingFehlfrei = "tooling_fehlfrei"
        case fehlerOderUnklar = "fehler_oder_unklar"
        case notiz
    }

    public init(entry: InterfaceShutdownEntry) {
        zeitstempel = InterfaceShutdownAnalyticsPayload.formatter.string(from: entry.createdAt)
        verbindung = entry.kind.rawValue
        tool = entry.toolName
        softwareGetrennt = entry.softwareDisconnected
        portFreigegeben = entry.portReleased
        osZugriffFrei = entry.osAccessClear
        physischGetrennt = entry.physicallyDisconnected
        lokaleDatenLesbar = entry.localDataReadable
        toolingFehlfrei = entry.toolingHealthy
        fehlerOderUnklar = entry.unclearOrFault
        notiz = entry.notes
    }

    private static let formatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()
}
