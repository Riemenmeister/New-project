import Foundation
import SwiftUI

public enum AegisSeverity: String, Codable, CaseIterable, Identifiable {
    case normal
    case notice
    case warning
    case critical
    case unknown

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .normal: "Normal"
        case .notice: "Notice"
        case .warning: "Warning"
        case .critical: "Critical"
        case .unknown: "UNKLAR"
        }
    }

    public var color: Color {
        switch self {
        case .normal: .green
        case .notice: .yellow
        case .warning: .orange
        case .critical: .red
        case .unknown: .gray
        }
    }
}

public enum AegisSource: String, Codable, CaseIterable, Identifiable {
    case manual
    case localFile = "local_file"
    case explicitExport = "explicit_export"
    case unclear = "UNKLAR"

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .manual: String(localized: "source.manual")
        case .localFile: String(localized: "source.localfile")
        case .explicitExport: String(localized: "source.explicitexport")
        case .unclear: "UNKLAR"
        }
    }

    public static func confirmed(_ rawValue: String?) -> AegisSource {
        guard let rawValue else { return .unclear }
        return AegisSource(rawValue: rawValue) ?? .unclear
    }
}

public struct HostSnapshot: Codable, Identifiable, Hashable {
    public var id: String { "\(hostname)-\(timestamp)" }
    public let hostname: String
    public let timestamp: String
    public let score: Int
    public let errors: Int
    public let warnings: Int
    public let durationMs: Int
    public let severity: AegisSeverity

    enum CodingKeys: String, CodingKey {
        case hostname
        case timestamp
        case score
        case errors
        case warnings
        case durationMs = "duration_ms"
        case severity
        case overallStatus = "overall_status"
    }

    public init(
        hostname: String,
        timestamp: String,
        score: Int,
        errors: Int,
        warnings: Int,
        durationMs: Int,
        severity: AegisSeverity
    ) {
        self.hostname = hostname
        self.timestamp = timestamp
        self.score = score
        self.errors = errors
        self.warnings = warnings
        self.durationMs = durationMs
        self.severity = severity
    }

    public static let mock = HostSnapshot(
        hostname: "test-host",
        timestamp: "2026-01-01T00:00:00Z",
        score: 85,
        errors: 1,
        warnings: 2,
        durationMs: 150,
        severity: .normal
    )

    public static let mock2 = HostSnapshot(
        hostname: "test-host-2",
        timestamp: "2026-01-01T00:00:00Z",
        score: 75,
        errors: 2,
        warnings: 1,
        durationMs: 200,
        severity: .notice
    )

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        hostname = try container.decodeIfPresent(String.self, forKey: .hostname) ?? "UNKLAR"
        timestamp = try container.decodeIfPresent(String.self, forKey: .timestamp) ?? "UNKLAR"
        score = try container.decodeIfPresent(Int.self, forKey: .score) ?? 0
        errors = try container.decodeIfPresent(Int.self, forKey: .errors) ?? 0
        warnings = try container.decodeIfPresent(Int.self, forKey: .warnings) ?? 0
        durationMs = try container.decodeIfPresent(Int.self, forKey: .durationMs) ?? 0

        let rawSeverity = try container.decodeIfPresent(String.self, forKey: .severity)
            ?? container.decodeIfPresent(String.self, forKey: .overallStatus)
            ?? "unknown"
        severity = AegisSeverity(rawValue: rawSeverity.lowercased()) ?? .unknown
    }
}

public struct BaselineSnapshot: Codable, Identifiable, Hashable {
    public var id: String { hostname }
    public let hostname: String
    public let avgScore: Double
    public let stdScore: Double
    public let avgErrors: Double
    public let stdErrors: Double
    public let avgWarnings: Double
    public let stdWarnings: Double
    public let runsCount: Int
    public let ready: Bool

    enum CodingKeys: String, CodingKey {
        case hostname
        case avgScore = "avg_score"
        case stdScore = "std_score"
        case avgErrors = "avg_errors"
        case stdErrors = "std_errors"
        case avgWarnings = "avg_warnings"
        case stdWarnings = "std_warnings"
        case runsCount = "runs_count"
        case ready
    }

    public init(
        hostname: String,
        avgScore: Double,
        stdScore: Double,
        avgErrors: Double,
        stdErrors: Double,
        avgWarnings: Double,
        stdWarnings: Double,
        runsCount: Int,
        ready: Bool
    ) {
        self.hostname = hostname
        self.avgScore = avgScore
        self.stdScore = stdScore
        self.avgErrors = avgErrors
        self.stdErrors = stdErrors
        self.avgWarnings = avgWarnings
        self.stdWarnings = stdWarnings
        self.runsCount = runsCount
        self.ready = ready
    }

    public static let mock = BaselineSnapshot(
        hostname: "test-host",
        avgScore: 85.0,
        stdScore: 5.0,
        avgErrors: 1.0,
        stdErrors: 0.5,
        avgWarnings: 2.0,
        stdWarnings: 1.0,
        runsCount: 10,
        ready: true
    )
}

public struct PredictiveAlert: Codable, Identifiable, Hashable {
    public var id: String { "\(hostname)-\(eventTimestamp)-\(type)" }
    public let hostname: String
    public let eventTimestamp: String
    public let severity: AegisSeverity
    public let type: String
    public let message: String
    public let scoreSlope: Double
    public let warningSlope: Double
    public let flags: [String]

    enum CodingKeys: String, CodingKey {
        case hostname
        case eventTimestamp = "event_timestamp"
        case severity
        case type
        case message
        case scoreSlope = "score_slope"
        case warningSlope = "warning_slope"
        case flags
    }

    public init(
        hostname: String,
        eventTimestamp: String,
        severity: AegisSeverity,
        type: String,
        message: String,
        scoreSlope: Double,
        warningSlope: Double,
        flags: [String]
    ) {
        self.hostname = hostname
        self.eventTimestamp = eventTimestamp
        self.severity = severity
        self.type = type
        self.message = message
        self.scoreSlope = scoreSlope
        self.warningSlope = warningSlope
        self.flags = flags
    }

    public init(
        id: UUID = UUID(),
        hostname: String,
        eventTimestamp: String,
        severity: AegisSeverity,
        type: String,
        message: String,
        scoreSlope: Double,
        warningSlope: Double,
        flags: [String],
        source: String = ""
    ) {
        self.hostname = hostname
        self.eventTimestamp = eventTimestamp
        self.severity = severity
        self.type = type
        self.message = message
        self.scoreSlope = scoreSlope
        self.warningSlope = warningSlope
        self.flags = flags
    }

    public static let mock = PredictiveAlert(
        hostname: "test-host",
        eventTimestamp: "2026-01-01T00:00:00Z",
        severity: .notice,
        type: "test_type",
        message: "Test alert message",
        scoreSlope: 0.1,
        warningSlope: 0.2,
        flags: ["test"]
    )
}

public struct AegisImportBundle: Identifiable, Hashable {
    public let id = UUID()
    public let sourceName: String
    public let source: AegisSource
    public let importedAt: Date
    public let hosts: [HostSnapshot]
    public let baselines: [BaselineSnapshot]
    public let predictiveAlerts: [PredictiveAlert]
    public let notes: [String]

    public init(
        sourceName: String,
        source: AegisSource = .manual,
        importedAt: Date = Date(),
        hosts: [HostSnapshot] = [],
        baselines: [BaselineSnapshot] = [],
        predictiveAlerts: [PredictiveAlert] = [],
        notes: [String] = []
    ) {
        self.sourceName = sourceName
        self.source = source
        self.importedAt = importedAt
        self.hosts = hosts
        self.baselines = baselines
        self.predictiveAlerts = predictiveAlerts
        self.notes = notes
    }
}
