import XCTest
@testable import AegisMobile

@MainActor
final class HelpTests: XCTestCase {

    // MARK: - HelpManager

    func testHelpManagerInitialization() {
        let helpManager = HelpManager()
        XCTAssertNotNil(helpManager)
        XCTAssertGreaterThanOrEqual(helpManager.topics.count, 8)
        XCTAssertGreaterThanOrEqual(helpManager.tips.count, 10)
    }

    func testHelpTopicProperties() {
        let helpManager = HelpManager()
        for topic in helpManager.topics {
            XCTAssertFalse(topic.id.isEmpty)
            XCTAssertFalse(topic.titleKey.isEmpty)
            XCTAssertFalse(topic.icon.isEmpty)
            XCTAssertFalse(topic.sections.isEmpty)
            XCTAssertFalse(topic.title.isEmpty)
        }
    }

    func testHelpTipProperties() {
        let helpManager = HelpManager()
        for tip in helpManager.tips {
            XCTAssertFalse(tip.titleKey.isEmpty)
            XCTAssertFalse(tip.bodyKey.isEmpty)
            XCTAssertFalse(tip.icon.isEmpty)
            XCTAssertFalse(tip.title.isEmpty)
            XCTAssertFalse(tip.body.isEmpty)
        }
    }

    func testTodayTip() {
        let helpManager = HelpManager()
        let tip = helpManager.todayTip
        XCTAssertFalse(tip.title.isEmpty)
        XCTAssertFalse(tip.body.isEmpty)
        XCTAssertFalse(tip.icon.isEmpty)
    }

    func testShowNextTip() {
        let helpManager = HelpManager()
        let initialIndex = helpManager.currentTipIndex
        helpManager.showNextTip()
        XCTAssertNotEqual(helpManager.currentTipIndex, initialIndex)
        XCTAssertNotNil(helpManager.lastTipDate)
    }

    func testShowNextTipWrapsAround() {
        let helpManager = HelpManager()
        let tipCount = helpManager.tips.count
        for _ in 0..<tipCount {
            helpManager.showNextTip()
        }
        XCTAssertEqual(helpManager.currentTipIndex, 0)
    }

    func testShouldShowTipOnLaunch() {
        let helpManager = HelpManager()
        // Initially false (showingTipOnLaunch defaults to false)
        XCTAssertFalse(helpManager.shouldShowTipOnLaunch())
    }

    func testSetShowingTipOnLaunch() {
        let helpManager = HelpManager()
        helpManager.setShowingTipOnLaunch(true)
        XCTAssertTrue(helpManager.shouldShowTipOnLaunch())
    }

    func testSearchTopicsEmpty() {
        let helpManager = HelpManager()
        let results = helpManager.searchTopics(query: "")
        XCTAssertEqual(results.count, helpManager.topics.count)
    }

    func testSearchTopicsByName() {
        let helpManager = HelpManager()
        let results = helpManager.searchTopics(query: "Import")
        XCTAssertFalse(results.isEmpty)
    }

    func testSearchTopicsNoResults() {
        let helpManager = HelpManager()
        let results = helpManager.searchTopics(query: "xyznonexistent")
        XCTAssertTrue(results.isEmpty)
    }

    func testSearchTipsEmpty() {
        let helpManager = HelpManager()
        let results = helpManager.searchTips(query: "")
        XCTAssertEqual(results.count, helpManager.tips.count)
    }

    func testSearchTipsByName() {
        let helpManager = HelpManager()
        let results = helpManager.searchTips(query: "Import")
        XCTAssertFalse(results.isEmpty)
    }

    func testSearchTipsNoResults() {
        let helpManager = HelpManager()
        let results = helpManager.searchTips(query: "xyznonexistent")
        XCTAssertTrue(results.isEmpty)
    }

    // MARK: - HelpTopic

    func testHelpTopicIdentifiable() {
        let topic = HelpTopic(id: "test", titleKey: "test.title", icon: "star", sections: [])
        XCTAssertEqual(topic.id, "test")
    }

    func testHelpTopicTitle() {
        let topic = HelpTopic(id: "test", titleKey: "help.topic.getting_started", icon: "star", sections: [])
        XCTAssertFalse(topic.title.isEmpty)
    }

    // MARK: - HelpSection

    func testHelpSectionIdentifiable() {
        let section = HelpSection(titleKey: "test.title", contentKey: "test.content")
        XCTAssertEqual(section.id, "test.title")
    }

    func testHelpSectionTitle() {
        let section = HelpSection(titleKey: "help.section.welcome.title", contentKey: "help.section.welcome.content")
        XCTAssertFalse(section.title.isEmpty)
    }

    func testHelpSectionContent() {
        let section = HelpSection(titleKey: "help.section.welcome.title", contentKey: "help.section.welcome.content")
        XCTAssertFalse(section.content.isEmpty)
    }

    // MARK: - HelpTip

    func testHelpTipIdentifiable() {
        let tip = HelpTip(titleKey: "test.title", bodyKey: "test.body", icon: "star", category: .gettingStarted)
        XCTAssertEqual(tip.id, "test.title")
    }

    func testHelpTipTitle() {
        let tip = HelpTip(titleKey: "help.tip.firstimport.title", bodyKey: "help.tip.firstimport.body", icon: "star", category: .gettingStarted)
        XCTAssertFalse(tip.title.isEmpty)
    }

    func testHelpTipBody() {
        let tip = HelpTip(titleKey: "help.tip.firstimport.title", bodyKey: "help.tip.firstimport.body", icon: "star", category: .gettingStarted)
        XCTAssertFalse(tip.body.isEmpty)
    }

    // MARK: - HelpTipCategory

    func testHelpTipCategoryLabel() {
        XCTAssertEqual(HelpTipCategory.gettingStarted.label, String(localized: "help.category.gettingstarted"))
        XCTAssertEqual(HelpTipCategory.chat.label, String(localized: "help.category.chat"))
        XCTAssertEqual(HelpTipCategory.training.label, String(localized: "help.category.training"))
        XCTAssertEqual(HelpTipCategory.backup.label, String(localized: "help.category.backup"))
        XCTAssertEqual(HelpTipCategory.interfaces.label, String(localized: "help.category.interfaces"))
        XCTAssertEqual(HelpTipCategory.dashboard.label, String(localized: "help.category.dashboard"))
        XCTAssertEqual(HelpTipCategory.search.label, String(localized: "help.category.search"))
        XCTAssertEqual(HelpTipCategory.settings.label, String(localized: "help.category.settings"))
        XCTAssertEqual(HelpTipCategory.imports.label, String(localized: "help.category.imports"))
    }

    func testHelpTipCategoryAllCases() {
        XCTAssertEqual(HelpTipCategory.allCases.count, 9)
    }

    // MARK: - Topic Coverage

    func testAllHelpTopicsHaveContent() {
        let helpManager = HelpManager()
        let expectedTopics = ["getting_started", "imports", "chat", "interfaces", "core", "training", "backup", "safety"]
        let topicIds = helpManager.topics.map { $0.id }
        for expected in expectedTopics {
            XCTAssertTrue(topicIds.contains(expected), "Missing topic: \(expected)")
        }
    }

    func testAllHelpTipsHaveCategories() {
        let helpManager = HelpManager()
        for tip in helpManager.tips {
            XCTAssertNotNil(tip.category)
        }
    }
}
