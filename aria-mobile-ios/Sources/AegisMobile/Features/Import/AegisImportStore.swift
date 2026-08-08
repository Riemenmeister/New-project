import Foundation
import Observation

@MainActor
@Observable
public final class AegisImportStore {
    public private(set) var bundles: [AegisImportBundle] = []
    public private(set) var lastError: String?
    public var preferredSource: AegisSource = .manual

    private let storageKey = "aegis_import_bundles_v1"

    public init() {
        loadPersisted()
    }

    public var latestHosts: [HostSnapshot] {
        bundles.last?.hosts ?? []
    }

    public var latestBaselines: [BaselineSnapshot] {
        bundles.last?.baselines ?? []
    }

    public var latestPredictiveAlerts: [PredictiveAlert] {
        bundles.last?.predictiveAlerts ?? []
    }

    public var sourceStatus: AegisSource {
        bundles.last?.source ?? .unclear
    }

    public var isPersisted: Bool {
        PersistenceHelper.exists(forKey: storageKey)
    }

    public var totalHosts: Int {
        bundles.reduce(0) { $0 + $1.hosts.count }
    }

    public var totalAlerts: Int {
        bundles.reduce(0) { $0 + $1.predictiveAlerts.count }
    }

    public func importText(_ text: String, sourceName: String, source: AegisSource) {
        lastError = nil
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            lastError = "Import leer. Keine AEGIS-Daten gefunden."
            return
        }

        do {
            let bundle = try AegisImportParser.parse(
                text: trimmed,
                sourceName: sourceName,
                source: source
            )
            bundles.append(bundle)
            persist()
        } catch {
            lastError = "Import fehlgeschlagen: \(error.localizedDescription)"
        }
    }

    public func removeBundle(id: UUID) {
        bundles.removeAll { $0.id == id }
        persist()
    }

    public func resetLocalImports() {
        bundles.removeAll()
        lastError = nil
        persist()
    }

    public func restoreBundles(_ newBundles: [AegisImportBundle]) {
        bundles = newBundles
        persist()
    }

    public var hostsCSVExport: String {
        var lines: [String] = []
        lines.append("bundle,source,hostname,score,errors,warnings,durationMs,severity,timestamp")
        let formatter = ISO8601DateFormatter()
        for bundle in bundles {
            for host in bundle.hosts {
                lines.append([
                    bundle.id.uuidString,
                    bundle.source.rawValue,
                    host.hostname,
                    "\(host.score)",
                    "\(host.errors)",
                    "\(host.warnings)",
                    "\(host.durationMs)",
                    host.severity.rawValue,
                    host.timestamp,
                ].joined(separator: ","))
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    public var alertsCSVExport: String {
        var lines: [String] = []
        lines.append("bundle,hostname,type,severity,message,scoreSlope,warningSlope,flags,eventTimestamp")
        for bundle in bundles {
            for alert in bundle.predictiveAlerts {
                let escapedMessage = alert.message.replacingOccurrences(of: "\"", with: "\"\"")
                let flags = alert.flags.joined(separator: ";")
                lines.append([
                    bundle.id.uuidString,
                    alert.hostname,
                    alert.type,
                    alert.severity.rawValue,
                    "\"\(escapedMessage)\"",
                    String(format: "%.4f", alert.scoreSlope),
                    String(format: "%.4f", alert.warningSlope),
                    "\"\(flags)\"",
                    alert.eventTimestamp,
                ].joined(separator: ","))
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    public var jsonExport: String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        guard let data = try? encoder.encode(bundles),
              let json = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return json
    }

    private func persist() {
        PersistenceHelper.saveAsync(bundles, forKey: storageKey)
    }

    private func loadPersisted() {
        bundles = PersistenceHelper.loadOrDefault([AegisImportBundle].self, forKey: storageKey, defaultValue: [])
    }
}

public enum AegisImportParser {
    public static func parse(text: String, sourceName: String, source: AegisSource) throws -> AegisImportBundle {
        let decoder = JSONDecoder()
        let lines = text
            .split(whereSeparator: \.isNewline)
            .map(String.init)
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }

        var hosts: [HostSnapshot] = []
        var baselines: [BaselineSnapshot] = []
        var predictiveAlerts: [PredictiveAlert] = []
        var notes: [String] = []

        if lines.count > 1 {
            for line in lines {
                let data = Data(line.utf8)
                if let host = try? decoder.decode(HostSnapshot.self, from: data) {
                    hosts.append(host)
                    continue
                }
                if let alert = try? decoder.decode(PredictiveAlert.self, from: data) {
                    predictiveAlerts.append(alert)
                    continue
                }
                notes.append("Zeile nicht erkannt.")
            }
        } else if let data = text.data(using: .utf8) {
            if let hostArray = try? decoder.decode([HostSnapshot].self, from: data) {
                hosts = hostArray
            } else if let baselinePayload = try? decoder.decode(BaselinePayload.self, from: data) {
                baselines = baselinePayload.baselines
            } else if let alertArray = try? decoder.decode([PredictiveAlert].self, from: data) {
                predictiveAlerts = alertArray
            } else if let host = try? decoder.decode(HostSnapshot.self, from: data) {
                hosts = [host]
            } else {
                throw AegisImportError.unsupportedFormat
            }
        }

        return AegisImportBundle(
            sourceName: sourceName,
            source: source,
            importedAt: Date(),
            hosts: hosts,
            baselines: baselines,
            predictiveAlerts: predictiveAlerts,
            notes: notes
        )
    }
}

private struct BaselinePayload: Codable {
    let baselines: [BaselineSnapshot]
}

public enum AegisImportError: LocalizedError {
    case unsupportedFormat

    public var errorDescription: String? {
        switch self {
        case .unsupportedFormat:
            "Format nicht erkannt. Erwartet wird AEGIS JSON oder JSONL."
        }
    }
}
