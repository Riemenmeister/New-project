import XCTest
@testable import AegisMobile

final class TimelineTests: XCTestCase {

    // MARK: - TimelineEvent

    func testTimelineEventCreation() {
        let event = TimelineEvent(
            timestamp: Date(),
            type: .chat,
            title: "Test Event",
            detail: "Some detail",
            icon: "bubble.left",
            color: "teal",
            module: .chat
        )
        XCTAssertEqual(event.type, .chat)
        XCTAssertEqual(event.title, "Test Event")
        XCTAssertEqual(event.module, .chat)
        XCTAssertEqual(event.icon, "bubble.left")
    }

    func testTimelineEventTimeAgo() {
        let event = TimelineEvent(
            timestamp: Date().addingTimeInterval(-3600),
            type: .appLaunch,
            title: "Launch",
            detail: "",
            icon: "arrow.up.circle",
            color: "blue",
            module: .system
        )
        XCTAssertFalse(event.timeAgo.isEmpty)
    }

    func testTimelineEventDayKey() {
        let event = TimelineEvent(
            timestamp: Date(),
            type: .taskCreated,
            title: "Task",
            detail: "",
            icon: "checklist",
            color: "blue",
            module: .tasks
        )
        XCTAssertFalse(event.dayKey.isEmpty)
    }

    // MARK: - TimelineEventType

    func testTimelineEventTypeAllCases() {
        XCTAssertEqual(TimelineEventType.allCases.count, 10)
    }

    func testTimelineEventTypeLabels() {
        XCTAssertEqual(TimelineEventType.importAction.label, "Import")
        XCTAssertEqual(TimelineEventType.chat.label, "Chat")
        XCTAssertEqual(TimelineEventType.taskCreated.label, "Aufgabe erstellt")
    }

    // MARK: - TimelineModule

    func testTimelineModuleAllCases() {
        XCTAssertEqual(TimelineModule.allCases.count, 7)
    }

    func testTimelineModuleLabels() {
        XCTAssertEqual(TimelineModule.importData.label, "Import")
        XCTAssertEqual(TimelineModule.chat.label, "Chat")
        XCTAssertEqual(TimelineModule.tasks.label, "Aufgaben")
        XCTAssertEqual(TimelineModule.gamification.label, "Gamification")
    }

    // MARK: - TimelineFilter

    func testTimelineFilterEmpty() {
        let filter = TimelineFilter()
        XCTAssertFalse(filter.isActive)
    }

    func testTimelineFilterWithModules() {
        let filter = TimelineFilter(modules: [.chat, .tasks])
        XCTAssertTrue(filter.isActive)
    }

    func testTimelineFilterWithSearch() {
        let filter = TimelineFilter(searchText: "test")
        XCTAssertTrue(filter.isActive)
    }

    // MARK: - TimelineGroup

    func testTimelineGroupCreation() {
        let event = TimelineEvent(
            timestamp: Date(),
            type: .chat,
            title: "Event",
            detail: "",
            icon: "bubble",
            color: "blue",
            module: .chat
        )
        let group = TimelineGroup(date: Date(), dateLabel: "Today", events: [event])
        XCTAssertEqual(group.events.count, 1)
        XCTAssertEqual(group.dateLabel, "Today")
    }

    // MARK: - TimelineStats

    func testTimelineStatsCreation() {
        let stats = TimelineStats(
            totalEvents: 100,
            eventsToday: 5,
            eventsThisWeek: 20,
            mostActiveModule: .chat,
            uniqueDays: 15
        )
        XCTAssertEqual(stats.totalEvents, 100)
        XCTAssertEqual(stats.eventsToday, 5)
        XCTAssertEqual(stats.mostActiveModule, .chat)
    }

    // MARK: - TimelineStore

    func testTimelineStoreEmpty() {
        let store = TimelineStore()
        XCTAssertTrue(store.events.isEmpty)
        XCTAssertFalse(store.isPopulated)
        XCTAssertEqual(store.stats.totalEvents, 0)
    }

    func testTimelineStoreFilteredEvents() {
        let store = TimelineStore()
        store.events = [
            TimelineEvent(timestamp: Date(), type: .chat, title: "Chat", detail: "", icon: "bubble", color: "blue", module: .chat),
            TimelineEvent(timestamp: Date(), type: .taskCreated, title: "Task", detail: "", icon: "checklist", color: "blue", module: .tasks)
        ]
        store.filter = TimelineFilter(modules: Set([.chat]))
        XCTAssertEqual(store.filteredEvents.count, 1)
        XCTAssertEqual(store.filteredEvents.first?.module, .chat)
    }

    func testTimelineStoreGroupedEvents() {
        let store = TimelineStore()
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        store.events = [
            TimelineEvent(timestamp: today, type: .chat, title: "Today", detail: "", icon: "bubble", color: "blue", module: .chat),
            TimelineEvent(timestamp: yesterday, type: .chat, title: "Yesterday", detail: "", icon: "bubble", color: "blue", module: .chat)
        ]
        XCTAssertEqual(store.groupedEvents.count, 2)
    }

    func testTimelineStoreSearch() {
        let store = TimelineStore()
        store.events = [
            TimelineEvent(timestamp: Date(), type: .chat, title: "Buy groceries", detail: "", icon: "bubble", color: "blue", module: .chat),
            TimelineEvent(timestamp: Date(), type: .chat, title: "Call dentist", detail: "", icon: "bubble", color: "blue", module: .chat)
        ]
        store.searchText = "buy"
        XCTAssertEqual(store.filteredEvents.count, 1)
    }

    func testTimelineStoreBuildEvents() {
        let store = TimelineStore()
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()
        let taskStore = TaskStore()
        let gamification = GamificationManager()
        let tagManager = TagManager()
        let analytics = AnalyticsManager()

        store.buildEvents(
            importStore: importStore,
            chatStore: chatStore,
            taskStore: taskStore,
            gamification: gamification,
            tagManager: tagManager,
            analytics: analytics
        )
        XCTAssertTrue(store.isPopulated)
    }

    func testTimelineStoreSortOrder() {
        let store = TimelineStore()
        let earlier = Date().addingTimeInterval(-3600)
        let later = Date()
        store.events = [
            TimelineEvent(timestamp: earlier, type: .chat, title: "Old", detail: "", icon: "bubble", color: "blue", module: .chat),
            TimelineEvent(timestamp: later, type: .chat, title: "New", detail: "", icon: "bubble", color: "blue", module: .chat)
        ]
        XCTAssertEqual(store.filteredEvents.first?.title, "New")
    }

    func testTimelineStoreStats() {
        let store = TimelineStore()
        store.events = [
            TimelineEvent(timestamp: Date(), type: .chat, title: "A", detail: "", icon: "bubble", color: "blue", module: .chat),
            TimelineEvent(timestamp: Date(), type: .taskCreated, title: "B", detail: "", icon: "checklist", color: "blue", module: .tasks)
        ]
        let stats = store.stats
        XCTAssertEqual(stats.totalEvents, 2)
        XCTAssertEqual(stats.eventsToday, 2)
    }
}
