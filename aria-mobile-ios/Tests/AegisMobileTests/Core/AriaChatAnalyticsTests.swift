import XCTest
@testable import AegisMobile

final class AriaChatAnalyticsTests: XCTestCase {

    func testEmptyMessages() {
        let analytics = AriaChatAnalytics(messages: [])
        XCTAssertEqual(analytics.totalQuestions, 0)
        XCTAssertEqual(analytics.openQuestions, 0)
        XCTAssertEqual(analytics.resolvedQuestions, 0)
        XCTAssertEqual(analytics.completionRate, 0)
    }

    func testOnlySystemMessages() {
        let messages = [
            AriaChatMessage(role: .aria, text: "Hallo")
        ]
        let analytics = AriaChatAnalytics(messages: messages)
        XCTAssertEqual(analytics.totalQuestions, 0)
    }

    func testMixedMessages() {
        let messages: [AriaChatMessage] = [
            AriaChatMessage(role: .user, text: "Status?", questionMode: .status),
            AriaChatMessage(role: .aria, text: "OK"),
            AriaChatMessage(role: .user, text: "Training?", questionMode: .training),
            AriaChatMessage(role: .aria, text: "OK"),
            AriaChatMessage(role: .user, text: "Import?", questionMode: .importData),
            AriaChatMessage(role: .aria, text: "OK"),
        ]
        let analytics = AriaChatAnalytics(messages: messages)
        XCTAssertEqual(analytics.totalQuestions, 3)
        XCTAssertEqual(analytics.modeCounts[.status], 1)
        XCTAssertEqual(analytics.modeCounts[.training], 1)
        XCTAssertEqual(analytics.modeCounts[.importData], 1)
    }

    func testCirclebackTracking() {
        let openID = UUID()
        let resolvedID = UUID()
        let messages: [AriaChatMessage] = [
            AriaChatMessage(id: openID, role: .user, text: "Open?", circlebackState: .open),
            AriaChatMessage(id: resolvedID, role: .user, text: "Done?", circlebackState: .resolved),
        ]
        let analytics = AriaChatAnalytics(messages: messages)
        XCTAssertEqual(analytics.openQuestions, 1)
        XCTAssertEqual(analytics.resolvedQuestions, 1)
        XCTAssertEqual(analytics.completionRate, 0.5, accuracy: 0.01)
    }

    func testDominantMode() {
        let messages: [AriaChatMessage] = [
            AriaChatMessage(role: .user, text: "S1", questionMode: .safety),
            AriaChatMessage(role: .user, text: "S2", questionMode: .safety),
            AriaChatMessage(role: .user, text: "S3", questionMode: .safety),
            AriaChatMessage(role: .user, text: "T1", questionMode: .training),
        ]
        let analytics = AriaChatAnalytics(messages: messages)
        XCTAssertEqual(analytics.dominantMode, .safety)
    }

    func testNextLocalActionOpenQuestions() {
        let messages: [AriaChatMessage] = [
            AriaChatMessage(role: .user, text: "Status?", questionMode: .status, circlebackState: .open),
        ]
        let analytics = AriaChatAnalytics(messages: messages)
        XCTAssertTrue(analytics.nextLocalAction.contains("Status"))
    }

    func testNextLocalActionNoOpenQuestions() {
        let messages: [AriaChatMessage] = [
            AriaChatMessage(role: .user, text: "Done", circlebackState: .resolved),
        ]
        let analytics = AriaChatAnalytics(messages: messages)
        XCTAssertTrue(analytics.nextLocalAction.contains("Keine offene Frage"))
    }

    func testVoiceModeApply() {
        let text = "Test text"
        XCTAssertEqual(AriaVoiceMode.brief.apply(to: text), text)
        XCTAssertTrue(AriaVoiceMode.calm.apply(to: text).contains("Ruhig gelesen"))
        XCTAssertTrue(AriaVoiceMode.workshop.apply(to: text).contains("Werkbank-Modus"))
        XCTAssertTrue(AriaVoiceMode.chronicle.apply(to: text).contains("Chronik-Eintrag"))
    }

    func testQuestionModeLabels() {
        XCTAssertEqual(AriaQuestionMode.free.label, "Frei")
        XCTAssertEqual(AriaQuestionMode.status.label, "Status")
        XCTAssertEqual(AriaQuestionMode.training.label, "Training")
        XCTAssertEqual(AriaQuestionMode.importData.label, "Import")
        XCTAssertEqual(AriaQuestionMode.safety.label, "Schutz")
    }
}
