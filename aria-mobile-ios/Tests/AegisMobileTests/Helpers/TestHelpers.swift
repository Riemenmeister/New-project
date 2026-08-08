import Foundation
import SwiftUI
@testable import AegisMobile

// MARK: - Random Data Generators

public enum TestDataGenerator {

    // MARK: - Host Snapshots

    public static func randomHostSnapshot() -> HostSnapshot {
        HostSnapshot(
            hostname: "host-\(Int.random(in: 1...999))",
            timestamp: ISO8601DateFormatter().string(from: Date().addingTimeInterval(-Double.random(in: 0...86400))),
            score: Int.random(in: 0...100),
            errors: Int.random(in: 0...5),
            warnings: Int.random(in: 0...10),
            durationMs: Int.random(in: 10...500),
            severity: AegisSeverity.allCases.randomElement()!
        )
    }

    public static func randomHostSnapshots(count: Int) -> [HostSnapshot] {
        (0..<count).map { _ in randomHostSnapshot() }
    }

    // MARK: - Baseline Snapshots

    public static func randomBaselineSnapshot() -> BaselineSnapshot {
        let avgScore = Double.random(in: 50...100)
        return BaselineSnapshot(
            hostname: "host-\(Int.random(in: 1...999))",
            avgScore: avgScore,
            stdScore: Double.random(in: 1...10),
            avgErrors: Double.random(in: 0...3),
            stdErrors: Double.random(in: 0...2),
            avgWarnings: Double.random(in: 0...5),
            stdWarnings: Double.random(in: 0...3),
            runsCount: Int.random(in: 5...50),
            ready: Bool.random()
        )
    }

    // MARK: - Predictive Alerts

    public static func randomPredictiveAlert() -> PredictiveAlert {
        PredictiveAlert(
            hostname: "host-\(Int.random(in: 1...999))",
            eventTimestamp: ISO8601DateFormatter().string(from: Date()),
            severity: AegisSeverity.allCases.randomElement()!,
            type: ["score_drop", "warning_spike", "error_increase", "anomaly"].randomElement()!,
            message: "Test alert message \(Int.random(in: 1...100))",
            scoreSlope: Double.random(in: -1...1),
            warningSlope: Double.random(in: -1...1),
            flags: ["test", "auto"].shuffled().prefix(Int.random(in: 0...2)).map { String($0) }
        )
    }

    // MARK: - Import Bundles

    public static func randomImportBundle() -> AegisImportBundle {
        AegisImportBundle(
            sourceName: "TestSource-\(Int.random(in: 1...999))",
            source: AegisSource.allCases.randomElement()!,
            importedAt: Date().addingTimeInterval(-Double.random(in: 0...604800)),
            hosts: randomHostSnapshots(count: Int.random(in: 1...5)),
            baselines: [randomBaselineSnapshot()],
            predictiveAlerts: [randomPredictiveAlert()],
            notes: ["Test note \(Int.random(in: 1...100))"]
        )
    }

    public static func randomImportBundles(count: Int) -> [AegisImportBundle] {
        (0..<count).map { _ in randomImportBundle() }
    }

    // MARK: - Chat Messages

    public static func randomChatMessage() -> ChatMessage {
        let contents = [
            "Wie geht es dir?",
            "Was ist der Status von Web01?",
            "Zeige mir die Alerts",
            "Wie viele Hosts sind online?",
            "Was sind die letzten Aenderungen?",
        ]
        return ChatMessage(
            role: Bool.random() ? .user : .assistant,
            content: contents.randomElement()!
        )
    }

    public static func randomChatMessages(count: Int) -> [ChatMessage] {
        (0..<count).map { _ in randomChatMessage() }
    }

    // MARK: - Interface Events

    public static func randomInterfaceEvent() -> InterfaceEvent {
        InterfaceEvent(
            type: InterfaceEventType.allCases.randomElement()!,
            details: "Event \(Int.random(in: 1...100))"
        )
    }

    // MARK: - Tags

    public static func randomTag() -> AegisTag {
        AegisTag(
            name: "Tag-\(Int.random(in: 1...999))",
            color: TagColor.allCases.randomElement()!
        )
    }

    public static func randomTags(count: Int) -> [AegisTag] {
        (0..<count).map { _ in randomTag() }
    }

    // MARK: - Dashboard Config

    public static func randomDashboardConfig() -> DashboardConfig {
        DashboardConfig()
    }

    // MARK: - Chart Data Points

    public static func randomChartDataPoints(count: Int) -> [ChartDataPoint] {
        (0..<count).map { i in
            ChartDataPoint(
                label: "Point \(i)",
                value: Double.random(in: 0...100),
                category: ["A", "B", "C"].randomElement()!,
                date: Date().addingTimeInterval(-Double(i) * 86400)
            )
        }
    }

    public static func randomChartDataPoints(categories: Int, pointsPerCategory: Int) -> [ChartDataPoint] {
        let categoryLabels = (0..<categories).map { "Cat \($0)" }
        return categoryLabels.flatMap { cat in
            (0..<pointsPerCategory).map { i in
                ChartDataPoint(
                    label: "\(cat)-\(i)",
                    value: Double.random(in: 0...100),
                    category: cat
                )
            }
        }
    }

    // MARK: - Sync History Entries

    public static func randomSyncHistoryEntry() -> SyncHistoryEntry {
        SyncHistoryEntry(
            timestamp: Date().addingTimeInterval(-Double.random(in: 0...604800)),
            peerName: "Device-\(Int.random(in: 1...99))",
            direction: SyncDirection.allCases.randomElement()!,
            modules: SyncModule.allCases.shuffled().prefix(Int.random(in: 1...4)).map { $0 },
            itemCount: Int.random(in: 0...20),
            conflicts: Int.random(in: 0...3),
            success: Bool.random()
        )
    }

    // MARK: - Export History Entries

    public static func randomExportHistoryEntry() -> ExportHistoryEntry {
        ExportHistoryEntry(
            timestamp: Date().addingTimeInterval(-Double.random(in: 0...604800)),
            format: ExportFormat.allCases.randomElement()!,
            module: ExportModule.allCases.randomElement()!,
            itemCount: Int.random(in: 1...50),
            fileSize: Int.random(in: 100...10000),
            success: Bool.random()
        )
    }

    // MARK: - User Profile

    public static func randomUserProfile() -> UserProfile {
        UserProfile(
            level: Int.random(in: 1...50),
            xp: Int.random(in: 0...10000),
            totalXP: Int.random(in: 0...50000),
            joinDate: Date().addingTimeInterval(-Double.random(in: 0...31536000))
        )
    }
}

// MARK: - Test Assertion Helpers

public enum TestAssertions {

    public static func assertDateApproximatelyEqual(_ lhs: Date, _ rhs: Date, accuracy: TimeInterval = 1.0, file: StaticString = #file, line: UInt = #line) {
        if abs(lhs.timeIntervalSince(rhs)) > accuracy {
            #expect(lhs.timeIntervalSince(rhs) <= accuracy, "Dates differ by \(lhs.timeIntervalSince(rhs))s, expected <= \(accuracy)s", sourceLocation: .init(file: file, line: line))
        }
    }

    public static func assertNotEmpty<T: Collection>(_ collection: T, _ message: String = "", file: StaticString = #file, line: UInt = #line) {
        #expect(!collection.isEmpty, message.isEmpty ? "Collection should not be empty" : message, sourceLocation: .init(file: file, line: line))
    }

    public static func assertContains<T: Equatable>(_ element: T, in array: [T], file: StaticString = #file, line: UInt = #line) {
        #expect(array.contains(element), "Array should contain \(element)", sourceLocation: .init(file: file, line: line))
    }

    public static func assertNotContains<T: Equatable>(_ element: T, in array: [T], file: StaticString = #file, line: UInt = #line) {
        #expect(!array.contains(element), "Array should not contain \(element)", sourceLocation: .init(file: file, line: line))
    }

    public static func assertValidUUID(_ string: String, file: StaticString = #file, line: UInt = #line) {
        #expect(UUID(uuidString: string) != nil, "String should be a valid UUID: \(string)", sourceLocation: .init(file: file, line: line))
    }
}

// MARK: - Test Persistence Helper

public enum TestPersistenceHelper {

    private static var testUserDefaults: UserDefaults {
        let suiteName = "AegisMobileTests_\(UUID().uuidString)"
        return UserDefaults(suiteName: suiteName)!
    }

    public static func withCleanUserDefaults<T>(_ block: (UserDefaults) throws -> T) rethrows -> T {
        let defaults = testUserDefaults()
        return try block(defaults)
    }

    public static func clearTestDefaults() {
        let defaults = testUserDefaults()
        for key in defaults.dictionaryRepresentation().keys {
            defaults.removeObject(forKey: key)
        }
    }
}

// MARK: - Performance Test Helpers

public enum PerformanceTestHelper {

    public static func measureOperation(_ label: String, iterations: Int = 100, operation: () -> Void) -> Double {
        let start = CFAbsoluteTimeGetCurrent()
        for _ in 0..<iterations {
            operation()
        }
        let end = CFAbsoluteTimeGetCurrent()
        let elapsed = end - start
        return elapsed
    }

    public static func assertPerformance(_ label: String, maxDuration: Double = 1.0, iterations: Int = 100, operation: () -> Void, file: StaticString = #file, line: UInt = #line) {
        let elapsed = measureOperation(label, iterations: iterations, operation: operation)
        #expect(elapsed <= maxDuration, "\(label) took \(elapsed)s (max: \(maxDuration)s)", sourceLocation: .init(file: file, line: line))
    }
}

// MARK: - Date Test Helpers

public enum DateTestHelper {

    public static func date(daysAgo days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: Date())!
    }

    public static func date(hoursAgo hours: Int) -> Date {
        Calendar.current.date(byAdding: .hour, value: -hours, to: Date())!
    }

    public static func date(minutesAgo minutes: Int) -> Date {
        Calendar.current.date(byAdding: .minute, value: -minutes, to: Date())!
    }

    public static func startOfDay(daysAgo days: Int) -> Date {
        Calendar.current.startOfDay(for: date(daysAgo: days))
    }

    public static func randomDate在过去30天内() -> Date {
        date(daysAgo: Int.random(in: 0...30))
    }
}
