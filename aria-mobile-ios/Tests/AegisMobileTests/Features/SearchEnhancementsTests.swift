import XCTest
@testable import AegisMobile

@MainActor
final class SearchEnhancementsTests: XCTestCase {

    // MARK: - Search History

    func testSearchHistoryEmpty() {
        let store = SearchStore()
        store.clearHistory()
        XCTAssertTrue(store.searchHistory.isEmpty)
    }

    func testAddToHistory() {
        let store = SearchStore()
        store.clearHistory()
        store.addToHistory(query: "test query", resultCount: 5)
        XCTAssertEqual(store.searchHistory.count, 1)
        XCTAssertEqual(store.searchHistory.first?.query, "test query")
        XCTAssertEqual(store.searchHistory.first?.resultCount, 5)
    }

    func testAddToHistoryNoDuplicate() {
        let store = SearchStore()
        store.clearHistory()
        store.addToHistory(query: "test", resultCount: 1)
        store.addToHistory(query: "test", resultCount: 2)
        XCTAssertEqual(store.searchHistory.count, 1)
        XCTAssertEqual(store.searchHistory.first?.resultCount, 2)
    }

    func testAddToHistoryMaxCount() {
        let store = SearchStore()
        store.clearHistory()
        for i in 0..<25 {
            store.addToHistory(query: "query \(i)", resultCount: i)
        }
        XCTAssertLessThanOrEqual(store.searchHistory.count, 20)
    }

    func testAddToHistoryEmptyIgnored() {
        let store = SearchStore()
        store.clearHistory()
        store.addToHistory(query: "   ", resultCount: 0)
        XCTAssertTrue(store.searchHistory.isEmpty)
    }

    func testRemoveFromHistory() {
        let store = SearchStore()
        store.clearHistory()
        store.addToHistory(query: "test", resultCount: 1)
        guard let entry = store.searchHistory.first else {
            XCTFail("No history entry")
            return
        }
        store.removeFromHistory(entry)
        XCTAssertTrue(store.searchHistory.isEmpty)
    }

    func testClearHistory() {
        let store = SearchStore()
        store.clearHistory()
        store.addToHistory(query: "test1", resultCount: 1)
        store.addToHistory(query: "test2", resultCount: 2)
        store.clearHistory()
        XCTAssertTrue(store.searchHistory.isEmpty)
    }

    // MARK: - Saved Searches

    func testSavedSearchesEmpty() {
        let store = SearchStore()
        store.savedSearches.forEach { store.removeSavedSearch($0) }
        XCTAssertTrue(store.savedSearches.isEmpty)
    }

    func testSaveSearch() {
        let store = SearchStore()
        store.query = "test query"
        store.saveSearch(name: "My Search")
        XCTAssertEqual(store.savedSearches.count, 1)
        XCTAssertEqual(store.savedSearches.first?.name, "My Search")
        XCTAssertEqual(store.savedSearches.first?.query, "test query")
    }

    func testSaveSearchEmptyQueryIgnored() {
        let store = SearchStore()
        store.query = "   "
        store.saveSearch()
        XCTAssertTrue(store.savedSearches.isEmpty)
    }

    func testRemoveSavedSearch() {
        let store = SearchStore()
        store.query = "test"
        store.saveSearch(name: "Test")
        guard let saved = store.savedSearches.first else {
            XCTFail("No saved search")
            return
        }
        store.removeSavedSearch(saved)
        XCTAssertTrue(store.savedSearches.isEmpty)
    }

    func testApplySavedSearch() {
        let store = SearchStore()
        store.query = "original"
        store.selectedModule = .all
        store.query = "test"
        store.saveSearch(name: "Test")
        guard let saved = store.savedSearches.first else {
            XCTFail("No saved search")
            return
        }
        store.applySavedSearch(saved)
        XCTAssertEqual(store.query, "test")
    }

    // MARK: - Search Suggestions

    func testSearchSuggestions() {
        let store = SearchStore()
        store.clearHistory()
        store.savedSearches.forEach { store.removeSavedSearch($0) }

        store.addToHistory(query: "history1", resultCount: 1)
        store.addToHistory(query: "history2", resultCount: 2)
        store.query = "saved"
        store.saveSearch(name: "Saved 1")

        let suggestions = store.searchSuggestions
        XCTAssertFalse(suggestions.isEmpty)
        XCTAssertTrue(suggestions.contains("Saved 1"))
        XCTAssertTrue(suggestions.contains("history1"))
    }

    func testSearchSuggestionsMaxCount() {
        let store = SearchStore()
        store.clearHistory()
        for i in 0..<10 {
            store.addToHistory(query: "query \(i)", resultCount: i)
        }
        XCTAssertLessThanOrEqual(store.searchSuggestions.count, 8)
    }

    // MARK: - Models

    func testSearchHistoryEntryProperties() {
        let entry = SearchHistoryEntry(query: "test", resultCount: 5, searchedAt: Date())
        XCTAssertEqual(entry.query, "test")
        XCTAssertEqual(entry.resultCount, 5)
        XCTAssertNotNil(entry.id)
    }

    func testSavedSearchProperties() {
        let saved = SavedSearch(name: "My Search", query: "test", module: .chat, createdAt: Date())
        XCTAssertEqual(saved.name, "My Search")
        XCTAssertEqual(saved.query, "test")
        XCTAssertEqual(saved.module, .chat)
        XCTAssertNotNil(saved.id)
    }

    func testSearchModuleLabel() {
        XCTAssertEqual(SearchStore.SearchModule.all.label, String(localized: "search.module.all"))
        XCTAssertEqual(SearchStore.SearchModule.chat.label, String(localized: "tab.chat"))
        XCTAssertEqual(SearchStore.SearchModule.imports.label, String(localized: "tab.import"))
    }

    func testSearchResultModuleLabel() {
        XCTAssertEqual(SearchStore.SearchResultModule.chat.label, String(localized: "tab.chat"))
        XCTAssertEqual(SearchStore.SearchResultModule.importModule.label, String(localized: "tab.import"))
        XCTAssertEqual(SearchStore.SearchResultModule.interfaces.label, String(localized: "tab.interfaces"))
        XCTAssertEqual(SearchStore.SearchResultModule.core.label, String(localized: "tab.ariacore"))
        XCTAssertEqual(SearchStore.SearchResultModule.training.label, String(localized: "tab.training"))
    }

    func testSearchResultProperties() {
        let result = SearchStore.SearchResult(
            module: .chat,
            title: "Test",
            subtitle: "Subtitle",
            detail: "Detail",
            icon: "star"
        )
        XCTAssertEqual(result.title, "Test")
        XCTAssertEqual(result.subtitle, "Subtitle")
        XCTAssertEqual(result.detail, "Detail")
        XCTAssertEqual(result.icon, "star")
    }
}
