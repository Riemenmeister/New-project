import XCTest
@testable import AegisMobile

final class JournalTests: XCTestCase {

    // MARK: - JournalEntry

    func testJournalEntryCreation() {
        let entry = JournalEntry(title: "Test", content: "Hello world", mood: .good)
        XCTAssertEqual(entry.title, "Test")
        XCTAssertEqual(entry.content, "Hello world")
        XCTAssertEqual(entry.mood, .good)
        XCTAssertFalse(entry.isFavorite)
    }

    func testJournalEntryWordCount() {
        let entry = JournalEntry(content: "one two three four five")
        XCTAssertEqual(entry.wordCount, 5)
    }

    func testJournalEntryWordCountEmpty() {
        let entry = JournalEntry(content: "")
        XCTAssertEqual(entry.wordCount, 0)
    }

    func testJournalEntryIsToday() {
        let entry = JournalEntry(date: Date())
        XCTAssertTrue(entry.isToday)
    }

    func testJournalEntryIsNotToday() {
        let yesterday = Calendar.current.date(byAdding: .day, value: -2, to: Date())!
        let entry = JournalEntry(date: yesterday)
        XCTAssertFalse(entry.isToday)
    }

    func testJournalEntryCodableRoundtrip() throws {
        let entry = JournalEntry(title: "Codable", content: "Test", mood: .great, tags: ["a"], linkedModule: .chat)
        let data = try JSONEncoder().encode(entry)
        let decoded = try JSONDecoder().decode(JournalEntry.self, from: data)
        XCTAssertEqual(entry.id, decoded.id)
        XCTAssertEqual(entry.title, decoded.title)
        XCTAssertEqual(entry.mood, decoded.mood)
        XCTAssertEqual(entry.tags, decoded.tags)
    }

    // MARK: - Mood

    func testMoodAllCases() {
        XCTAssertEqual(Mood.allCases.count, 5)
    }

    func testMoodLabels() {
        XCTAssertEqual(Mood.great.label, "Super")
        XCTAssertEqual(Mood.good.label, "Gut")
        XCTAssertEqual(Mood.neutral.label, "Neutral")
        XCTAssertEqual(Mood.bad.label, "Schlecht")
        XCTAssertEqual(Mood.terrible.label, "Schrecklich")
    }

    func testMoodSortWeight() {
        XCTAssertEqual(Mood.great.sortWeight, 0)
        XCTAssertEqual(Mood.terrible.sortWeight, 4)
    }

    // MARK: - JournalLinkedModule

    func testJournalLinkedModuleAllCases() {
        XCTAssertEqual(JournalLinkedModule.allCases.count, 5)
    }

    // MARK: - JournalSortOption

    func testJournalSortOptionAllCases() {
        XCTAssertEqual(JournalSortOption.allCases.count, 4)
    }

    // MARK: - JournalPrompt

    func testJournalPromptCreation() {
        let prompt = JournalPrompt(text: "Test prompt", category: .reflection)
        XCTAssertEqual(prompt.text, "Test prompt")
        XCTAssertEqual(prompt.category, .reflection)
    }

    func testPromptCategoryAllCases() {
        XCTAssertEqual(PromptCategory.allCases.count, 5)
    }

    // MARK: - JournalStats

    func testJournalStatsCreation() {
        let stats = JournalStats(totalEntries: 10, entriesThisWeek: 3, entriesThisMonth: 8, avgWordsPerEntry: 50, favoriteCount: 2, streakDays: 5)
        XCTAssertEqual(stats.totalEntries, 10)
        XCTAssertEqual(stats.streakDays, 5)
    }

    // MARK: - JournalStore

    func testJournalStoreEmpty() {
        let store = JournalStore()
        XCTAssertTrue(store.entries.isEmpty)
        XCTAssertEqual(store.stats.totalEntries, 0)
    }

    func testJournalStoreCreate() {
        let store = JournalStore()
        store.createEntry(title: "Entry 1", content: "Content", mood: .good)
        XCTAssertEqual(store.entries.count, 1)
        XCTAssertEqual(store.entries.first?.title, "Entry 1")
    }

    func testJournalStoreUpdate() {
        let store = JournalStore()
        store.createEntry(title: "Old")
        let entry = store.entries.first!
        store.updateEntry(entry, title: "New", content: "Updated", mood: .great)
        XCTAssertEqual(store.entries.first?.title, "New")
        XCTAssertEqual(store.entries.first?.mood, .great)
    }

    func testJournalStoreDelete() {
        let store = JournalStore()
        store.createEntry(title: "Delete me")
        store.deleteEntry(store.entries.first!)
        XCTAssertEqual(store.entries.count, 0)
    }

    func testJournalStoreDeleteAll() {
        let store = JournalStore()
        store.createEntry(title: "A")
        store.createEntry(title: "B")
        store.deleteAll()
        XCTAssertEqual(store.entries.count, 0)
    }

    func testJournalStoreToggleFavorite() {
        let store = JournalStore()
        store.createEntry(title: "Fav")
        let entry = store.entries.first!
        store.toggleFavorite(entry)
        XCTAssertTrue(store.entries.first!.isFavorite)
        store.toggleFavorite(store.entries.first!)
        XCTAssertFalse(store.entries.first!.isFavorite)
    }

    func testJournalStoreSortOption() {
        let store = JournalStore()
        store.setSortOption(.mood)
        XCTAssertEqual(store.sortOption, .mood)
    }

    func testJournalStoreSearch() {
        let store = JournalStore()
        store.createEntry(title: "Buy groceries", content: "Milk, eggs")
        store.createEntry(title: "Call dentist", content: "Appointment")
        store.searchText = "buy"
        XCTAssertEqual(store.filteredEntries.count, 1)
    }

    func testJournalStoreTodayEntry() {
        let store = JournalStore()
        store.createEntry(title: "Today")
        XCTAssertNotNil(store.todayEntry)
        XCTAssertEqual(store.todayEntry?.title, "Today")
    }

    func testJournalStoreFavoriteEntries() {
        let store = JournalStore()
        store.createEntry(title: "A")
        store.createEntry(title: "B")
        store.toggleFavorite(store.entries[0])
        XCTAssertEqual(store.favoriteEntries.count, 1)
    }

    func testJournalStoreEntriesForMood() {
        let store = JournalStore()
        store.createEntry(title: "Great", mood: .great)
        store.createEntry(title: "Bad", mood: .bad)
        XCTAssertEqual(store.entries(forMood: .great).count, 1)
    }

    func testJournalStoreHasEntryForDate() {
        let store = JournalStore()
        store.createEntry(title: "Today")
        XCTAssertTrue(store.hasEntryForDate(Date()))
    }

    func testJournalStorePrompts() {
        XCTAssertFalse(JournalStore.prompts.isEmpty)
        XCTAssertGreaterThanOrEqual(JournalStore.prompts.count, 5)
    }

    func testJournalStoreRandomPrompt() {
        let store = JournalStore()
        let prompt = store.randomPrompt()
        XCTAssertNotNil(prompt)
    }

    func testJournalStoreIsPersisted() {
        let store = JournalStore()
        store.createEntry(title: "Persist")
        XCTAssertTrue(store.isPersisted)
    }

    func testJournalStoreStats() {
        let store = JournalStore()
        store.createEntry(title: "A", content: "one two three")
        store.createEntry(title: "B", content: "four five")
        let stats = store.stats
        XCTAssertEqual(stats.totalEntries, 2)
        XCTAssertEqual(stats.avgWordsPerEntry, 2.5, accuracy: 0.01)
    }

    // MARK: - Edge Cases

    func testJournalEntryLongContent() {
        let long = String(repeating: "word ", count: 1000)
        let entry = JournalEntry(content: long)
        XCTAssertEqual(entry.wordCount, 1000)
    }

    func testJournalStoreEmptyStats() {
        let store = JournalStore()
        let stats = store.stats
        XCTAssertEqual(stats.totalEntries, 0)
        XCTAssertEqual(stats.avgWordsPerEntry, 0)
        XCTAssertEqual(stats.streakDays, 0)
    }
}
