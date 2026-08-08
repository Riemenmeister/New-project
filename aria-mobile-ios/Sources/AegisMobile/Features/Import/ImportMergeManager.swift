import Foundation
import Observation

@MainActor
@Observable
public final class ImportMergeManager {
    public private(set) var lastMergeResult: MergeResult?
    public private(set) var isMerging = false

    public init() {}

    // MARK: - Analysis

    public func analyzeDuplicates(bundles: [AegisImportBundle]) -> MergeAnalysis {
        var hostDuplicates = 0
        var alertDuplicates = 0
        var baselineDuplicates = 0

        var seenHostIDs = Set<String>()
        var seenAlertIDs = Set<String>()
        var seenBaselineIDs = Set<String>()

        for bundle in bundles {
            for host in bundle.hosts {
                if !seenHostIDs.insert(host.id).inserted {
                    hostDuplicates += 1
                }
            }
            for alert in bundle.predictiveAlerts {
                if !seenAlertIDs.insert(alert.id).inserted {
                    alertDuplicates += 1
                }
            }
            for baseline in bundle.baselines {
                if !seenBaselineIDs.insert(baseline.id).inserted {
                    baselineDuplicates += 1
                }
            }
        }

        return MergeAnalysis(
            totalBundles: bundles.count,
            totalHosts: bundles.reduce(0) { $0 + $1.hosts.count },
            totalAlerts: bundles.reduce(0) { $0 + $1.predictiveAlerts.count },
            totalBaselines: bundles.reduce(0) { $0 + $1.baselines.count },
            hostDuplicates: hostDuplicates,
            alertDuplicates: alertDuplicates,
            baselineDuplicates: baselineDuplicates
        )
    }

    // MARK: - Merge

    public func mergeBundles(
        _ selectedBundles: [AegisImportBundle],
        strategy: MergeStrategy = .keepAll
    ) -> MergeResult {
        isMerging = true
        defer { isMerging = false }

        var mergedHosts: [HostSnapshot] = []
        var mergedAlerts: [PredictiveAlert] = []
        var mergedBaselines: [BaselineSnapshot] = []
        var mergedNotes: [String] = []

        var seenHostIDs = Set<String>()
        var seenAlertIDs = Set<String>()
        var seenBaselineIDs = Set<String>()

        var hostsRemoved = 0
        var alertsRemoved = 0
        var baselinesRemoved = 0

        for bundle in selectedBundles {
            for host in bundle.hosts {
                if seenHostIDs.insert(host.id).inserted {
                    mergedHosts.append(host)
                } else {
                    hostsRemoved += 1
                }
            }
            for alert in bundle.predictiveAlerts {
                if seenAlertIDs.insert(alert.id).inserted {
                    mergedAlerts.append(alert)
                } else {
                    alertsRemoved += 1
                }
            }
            for baseline in bundle.baselines {
                if seenBaselineIDs.insert(baseline.id).inserted {
                    mergedBaselines.append(baseline)
                } else {
                    baselinesRemoved += 1
                }
            }
            mergedNotes.append(contentsOf: bundle.notes)
        }

        switch strategy {
        case .keepAll:
            break
        case .latestOnly:
            mergedHosts = deduplicateHostsLatestOnly(mergedHosts)
            mergedAlerts = deduplicateAlertsLatestOnly(mergedAlerts)
        case .highestScore:
            mergedHosts = deduplicateHostsHighestScore(mergedHosts)
        }

        let sourceNames = selectedBundles.map(\.sourceName).joined(separator: ", ")
        let mergedBundle = AegisImportBundle(
            sourceName: "Merged: \(sourceNames)",
            source: selectedBundles.first?.source ?? .manual,
            importedAt: Date(),
            hosts: mergedHosts,
            baselines: mergedBaselines,
            predictiveAlerts: mergedAlerts,
            notes: mergedNotes
        )

        let result = MergeResult(
            mergedBundle: mergedBundle,
            originalBundleCount: selectedBundles.count,
            hostsRemoved: hostsRemoved,
            alertsRemoved: alertsRemoved,
            baselinesRemoved: baselinesRemoved
        )

        lastMergeResult = result
        return result
    }

    // MARK: - Deduplication Strategies

    private func deduplicateHostsLatestOnly(_ hosts: [HostSnapshot]) -> [HostSnapshot] {
        var byHostname: [String: HostSnapshot] = [:]
        for host in hosts {
            if let existing = byHostname[host.hostname] {
                if host.timestamp > existing.timestamp {
                    byHostname[host.hostname] = host
                }
            } else {
                byHostname[host.hostname] = host
            }
        }
        return Array(byHostname.values)
    }

    private func deduplicateHostsHighestScore(_ hosts: [HostSnapshot]) -> [HostSnapshot] {
        var byHostname: [String: HostSnapshot] = [:]
        for host in hosts {
            if let existing = byHostname[host.hostname] {
                if host.score > existing.score {
                    byHostname[host.hostname] = host
                }
            } else {
                byHostname[host.hostname] = host
            }
        }
        return Array(byHostname.values)
    }

    private func deduplicateAlertsLatestOnly(_ alerts: [PredictiveAlert]) -> [PredictiveAlert] {
        var byType: [String: PredictiveAlert] = [:]
        for alert in alerts {
            let key = "\(alert.hostname)-\(alert.type)"
            if let existing = byType[key] {
                if alert.eventTimestamp > existing.eventTimestamp {
                    byType[key] = alert
                }
            } else {
                byType[key] = alert
            }
        }
        return Array(byType.values)
    }
}

// MARK: - Models

public struct MergeAnalysis: Sendable {
    public let totalBundles: Int
    public let totalHosts: Int
    public let totalAlerts: Int
    public let totalBaselines: Int
    public let hostDuplicates: Int
    public let alertDuplicates: Int
    public let baselineDuplicates: Int

    public var totalDuplicates: Int {
        hostDuplicates + alertDuplicates + baselineDuplicates
    }

    public var hasDuplicates: Bool {
        totalDuplicates > 0
    }

    public var summary: String {
        var parts: [String] = []
        if hostDuplicates > 0 { parts.append("\(hostDuplicates) \(String(localized: "merge.hosts"))") }
        if alertDuplicates > 0 { parts.append("\(alertDuplicates) \(String(localized: "merge.alerts"))") }
        if baselineDuplicates > 0 { parts.append("\(baselineDuplicates) \(String(localized: "merge.baselines"))") }
        return parts.isEmpty ? String(localized: "merge.noduplicates") : parts.joined(separator: ", ")
    }
}

public struct MergeResult: Sendable {
    public let mergedBundle: AegisImportBundle
    public let originalBundleCount: Int
    public let hostsRemoved: Int
    public let alertsRemoved: Int
    public let baselinesRemoved: Int

    public var totalRemoved: Int {
        hostsRemoved + alertsRemoved + baselinesRemoved
    }

    public var summary: String {
        "\(originalBundleCount) → 1 \(String(localized: "merge.bundle"))\(totalRemoved > 0 ? " (\(totalRemoved) \(String(localized: "merge.duplicatesremoved")))" : "")"
    }
}

public enum MergeStrategy: String, CaseIterable, Identifiable, Sendable {
    case keepAll = "keep_all"
    case latestOnly = "latest_only"
    case highestScore = "highest_score"

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .keepAll: String(localized: "merge.strategy.keepall")
        case .latestOnly: String(localized: "merge.strategy.latestonly")
        case .highestScore: String(localized: "merge.strategy.highestscore")
        }
    }

    public var description: String {
        switch self {
        case .keepAll: String(localized: "merge.strategy.keepall.description")
        case .latestOnly: String(localized: "merge.strategy.latestonly.description")
        case .highestScore: String(localized: "merge.strategy.highestscore.description")
        }
    }
}
