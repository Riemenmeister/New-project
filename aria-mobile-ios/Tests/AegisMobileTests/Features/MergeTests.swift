import Testing
import Foundation
@testable import AegisMobile

@Suite("MergeAnalysis Tests")
struct MergeAnalysisTests {

    @Test("Empty bundles shows no duplicates")
    func emptyBundles() {
        let manager = ImportMergeManager()
        let analysis = manager.analyzeDuplicates(bundles: [])
        #expect(analysis.totalBundles == 0)
        #expect(analysis.totalDuplicates == 0)
        #expect(!analysis.hasDuplicates)
    }

    @Test("Single bundle shows no duplicates")
    func singleBundle() {
        let manager = ImportMergeManager()
        let bundle = AegisImportBundle(
            sourceName: "Test",
            hosts: [.mock, .mock2],
            predictiveAlerts: [.mock]
        )
        let analysis = manager.analyzeDuplicates(bundles: [bundle])
        #expect(analysis.totalBundles == 1)
        #expect(analysis.hostDuplicates == 0)
        #expect(analysis.alertDuplicates == 0)
        #expect(!analysis.hasDuplicates)
    }

    @Test("Two bundles with different hosts show no duplicates")
    func differentHosts() {
        let manager = ImportMergeManager()
        let bundle1 = AegisImportBundle(sourceName: "A", hosts: [.mock])
        let bundle2 = AegisImportBundle(sourceName: "B", hosts: [.mock2])
        let analysis = manager.analyzeDuplicates(bundles: [bundle1, bundle2])
        #expect(analysis.hostDuplicates == 0)
    }

    @Test("Two bundles with same host show duplicate")
    func sameHost() {
        let manager = ImportMergeManager()
        let host = HostSnapshot.mock
        let bundle1 = AegisImportBundle(sourceName: "A", hosts: [host])
        let bundle2 = AegisImportBundle(sourceName: "B", hosts: [host])
        let analysis = manager.analyzeDuplicates(bundles: [bundle1, bundle2])
        #expect(analysis.hostDuplicates == 1)
        #expect(analysis.hasDuplicates)
    }

    @Test("Duplicate alerts detected")
    func duplicateAlerts() {
        let manager = ImportMergeManager()
        let alert = PredictiveAlert.mock
        let bundle1 = AegisImportBundle(sourceName: "A", predictiveAlerts: [alert])
        let bundle2 = AegisImportBundle(sourceName: "B", predictiveAlerts: [alert])
        let analysis = manager.analyzeDuplicates(bundles: [bundle1, bundle2])
        #expect(analysis.alertDuplicates == 1)
    }

    @Test("Duplicate baselines detected")
    func duplicateBaselines() {
        let manager = ImportMergeManager()
        let baseline = BaselineSnapshot.mock
        let bundle1 = AegisImportBundle(sourceName: "A", baselines: [baseline])
        let bundle2 = AegisImportBundle(sourceName: "B", baselines: [baseline])
        let analysis = manager.analyzeDuplicates(bundles: [bundle1, bundle2])
        #expect(analysis.baselineDuplicates == 1)
    }

    @Test("Summary shows duplicates")
    func summary() {
        let analysis = MergeAnalysis(
            totalBundles: 2,
            totalHosts: 10,
            totalAlerts: 5,
            totalBaselines: 3,
            hostDuplicates: 2,
            alertDuplicates: 1,
            baselineDuplicates: 0
        )
        let summary = analysis.summary
        #expect(summary.contains("2"))
        #expect(summary.contains("1"))
    }

    @Test("Summary shows no duplicates")
    func summaryNoDuplicates() {
        let analysis = MergeAnalysis(
            totalBundles: 1,
            totalHosts: 5,
            totalAlerts: 2,
            totalBaselines: 1,
            hostDuplicates: 0,
            alertDuplicates: 0,
            baselineDuplicates: 0
        )
        #expect(analysis.summary == String(localized: "merge.noduplicates"))
    }
}

@Suite("ImportMergeManager Tests")
struct ImportMergeManagerTests {

    @Test("Merge with keepAll strategy keeps all entries")
    @MainActor
    func mergeKeepAll() {
        let manager = ImportMergeManager()
        let host1 = HostSnapshot.mock
        let host2 = HostSnapshot.mock2
        let bundle1 = AegisImportBundle(sourceName: "A", hosts: [host1])
        let bundle2 = AegisImportBundle(sourceName: "B", hosts: [host2])

        let result = manager.mergeBundles([bundle1, bundle2], strategy: .keepAll)
        #expect(result.mergedBundle.hosts.count == 2)
        #expect(result.originalBundleCount == 2)
    }

    @Test("Merge removes exact duplicates")
    @MainActor
    func mergeRemovesDuplicates() {
        let manager = ImportMergeManager()
        let host = HostSnapshot.mock
        let bundle1 = AegisImportBundle(sourceName: "A", hosts: [host])
        let bundle2 = AegisImportBundle(sourceName: "B", hosts: [host])

        let result = manager.mergeBundles([bundle1, bundle2], strategy: .keepAll)
        #expect(result.mergedBundle.hosts.count == 1)
        #expect(result.hostsRemoved == 1)
    }

    @Test("Merge with latestOnly keeps most recent host")
    @MainActor
    func mergeLatestOnly() {
        let manager = ImportMergeManager()
        let host1 = HostSnapshot(hostname: "host1", timestamp: "2026-01-01T00:00:00Z", score: 80, errors: 1, warnings: 0, durationMs: 100, severity: .normal)
        let host2 = HostSnapshot(hostname: "host1", timestamp: "2026-01-02T00:00:00Z", score: 90, errors: 0, warnings: 0, durationMs: 80, severity: .normal)
        let bundle1 = AegisImportBundle(sourceName: "A", hosts: [host1])
        let bundle2 = AegisImportBundle(sourceName: "B", hosts: [host2])

        let result = manager.mergeBundles([bundle1, bundle2], strategy: .latestOnly)
        #expect(result.mergedBundle.hosts.count == 1)
        #expect(result.mergedBundle.hosts[0].timestamp == "2026-01-02T00:00:00Z")
    }

    @Test("Merge with highestScore keeps highest scoring host")
    @MainActor
    func mergeHighestScore() {
        let manager = ImportMergeManager()
        let host1 = HostSnapshot(hostname: "host1", timestamp: "2026-01-01T00:00:00Z", score: 80, errors: 1, warnings: 0, durationMs: 100, severity: .normal)
        let host2 = HostSnapshot(hostname: "host1", timestamp: "2026-01-02T00:00:00Z", score: 95, errors: 0, warnings: 0, durationMs: 80, severity: .normal)
        let bundle1 = AegisImportBundle(sourceName: "A", hosts: [host1])
        let bundle2 = AegisImportBundle(sourceName: "B", hosts: [host2])

        let result = manager.mergeBundles([bundle1, bundle2], strategy: .highestScore)
        #expect(result.mergedBundle.hosts.count == 1)
        #expect(result.mergedBundle.hosts[0].score == 95)
    }

    @Test("Merge preserves notes from all bundles")
    @MainActor
    func mergePreservesNotes() {
        let manager = ImportMergeManager()
        let bundle1 = AegisImportBundle(sourceName: "A", notes: ["Note A"])
        let bundle2 = AegisImportBundle(sourceName: "B", notes: ["Note B"])

        let result = manager.mergeBundles([bundle1, bundle2], strategy: .keepAll)
        #expect(result.mergedBundle.notes.count == 2)
    }

    @Test("Merge result summary shows bundle count")
    @MainActor
    func mergeResultSummary() {
        let manager = ImportMergeManager()
        let bundle1 = AegisImportBundle(sourceName: "A")
        let bundle2 = AegisImportBundle(sourceName: "B")

        let result = manager.mergeBundles([bundle1, bundle2], strategy: .keepAll)
        #expect(result.summary.contains("2"))
        #expect(result.summary.contains("1"))
    }

    @Test("Merge result tracks removals")
    @MainActor
    func mergeResultRemovals() {
        let manager = ImportMergeManager()
        let host = HostSnapshot.mock
        let alert = PredictiveAlert.mock
        let bundle1 = AegisImportBundle(sourceName: "A", hosts: [host], predictiveAlerts: [alert])
        let bundle2 = AegisImportBundle(sourceName: "B", hosts: [host], predictiveAlerts: [alert])

        let result = manager.mergeBundles([bundle1, bundle2], strategy: .keepAll)
        #expect(result.totalRemoved == 2)
        #expect(result.hostsRemoved == 1)
        #expect(result.alertsRemoved == 1)
    }

    @Test("Merge deduplicates alerts with latestOnly")
    @MainActor
    func mergeAlertsLatestOnly() {
        let manager = ImportMergeManager()
        let alert1 = PredictiveAlert(hostname: "h1", eventTimestamp: "2026-01-01", severity: .notice, type: "type1", message: "msg1", scoreSlope: 0.1, warningSlope: 0.2, flags: [])
        let alert2 = PredictiveAlert(hostname: "h1", eventTimestamp: "2026-01-02", severity: .warning, type: "type1", message: "msg2", scoreSlope: 0.3, warningSlope: 0.4, flags: [])
        let bundle1 = AegisImportBundle(sourceName: "A", predictiveAlerts: [alert1])
        let bundle2 = AegisImportBundle(sourceName: "B", predictiveAlerts: [alert2])

        let result = manager.mergeBundles([bundle1, bundle2], strategy: .latestOnly)
        #expect(result.mergedBundle.predictiveAlerts.count == 1)
    }

    @Test("Merge single bundle returns same bundle")
    @MainActor
    func mergeSingleBundle() {
        let manager = ImportMergeManager()
        let bundle = AegisImportBundle(sourceName: "A", hosts: [.mock])

        let result = manager.mergeBundles([bundle], strategy: .keepAll)
        #expect(result.mergedBundle.hosts.count == 1)
        #expect(result.originalBundleCount == 1)
    }

    @Test("Merge sets correct source name")
    @MainActor
    func mergeSourceName() {
        let manager = ImportMergeManager()
        let bundle1 = AegisImportBundle(sourceName: "Source A")
        let bundle2 = AegisImportBundle(sourceName: "Source B")

        let result = manager.mergeBundles([bundle1, bundle2], strategy: .keepAll)
        #expect(result.mergedBundle.sourceName.contains("Source A"))
        #expect(result.mergedBundle.sourceName.contains("Source B"))
    }
}

@Suite("MergeStrategy Tests")
struct MergeStrategyTests {

    @Test("All strategies have labels")
    func strategyLabels() {
        for strategy in MergeStrategy.allCases {
            #expect(!strategy.label.isEmpty)
            #expect(!strategy.description.isEmpty)
        }
    }

    @Test("Strategy IDs are unique")
    func strategyIDs() {
        let ids = MergeStrategy.allCases.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test("Strategy raw values match")
    func strategyRawValues() {
        #expect(MergeStrategy.keepAll.rawValue == "keep_all")
        #expect(MergeStrategy.latestOnly.rawValue == "latest_only")
        #expect(MergeStrategy.highestScore.rawValue == "highest_score")
    }
}

@Suite("MergeResult Tests")
struct MergeResultTests {

    @Test("Result summary shows no removals when clean")
    func resultSummaryClean() {
        let bundle = AegisImportBundle(sourceName: "Merged", hosts: [.mock])
        let result = MergeResult(
            mergedBundle: bundle,
            originalBundleCount: 2,
            hostsRemoved: 0,
            alertsRemoved: 0,
            baselinesRemoved: 0
        )
        #expect(result.totalRemoved == 0)
        #expect(result.summary.contains("2"))
    }

    @Test("Result summary shows removals")
    func resultSummaryWithRemovals() {
        let bundle = AegisImportBundle(sourceName: "Merged")
        let result = MergeResult(
            mergedBundle: bundle,
            originalBundleCount: 3,
            hostsRemoved: 5,
            alertsRemoved: 2,
            baselinesRemoved: 1
        )
        #expect(result.totalRemoved == 8)
        #expect(result.summary.contains("8"))
    }

    @Test("Merged bundle has correct host count")
    func mergedBundleHostCount() {
        let bundle = AegisImportBundle(sourceName: "Merged", hosts: [.mock, .mock2])
        let result = MergeResult(
            mergedBundle: bundle,
            originalBundleCount: 2,
            hostsRemoved: 0,
            alertsRemoved: 0,
            baselinesRemoved: 0
        )
        #expect(result.mergedBundle.hosts.count == 2)
    }
}
