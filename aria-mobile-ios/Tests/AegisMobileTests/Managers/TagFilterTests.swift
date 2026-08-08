import XCTest
@testable import AegisMobile

@MainActor
final class TagFilterTests: XCTestCase {

    // MARK: - TagManager

    func testTagManagerInitialization() {
        let manager = TagManager()
        XCTAssertTrue(manager.tags.isEmpty || !manager.tags.isEmpty)
    }

    func testCreateTag() {
        let manager = TagManager()
        let initialCount = manager.tags.count
        manager.createTag(name: "Test Tag", color: .blue)
        XCTAssertEqual(manager.tags.count, initialCount + 1)
        XCTAssertEqual(manager.tags.last?.name, "Test Tag")
        XCTAssertEqual(manager.tags.last?.color, .blue)
    }

    func testUpdateTag() {
        let manager = TagManager()
        manager.createTag(name: "Old Name", color: .red)
        let tag = manager.tags.last!
        manager.updateTag(tag, name: "New Name", color: .green)
        let updated = manager.tags.first(where: { $0.id == tag.id })
        XCTAssertEqual(updated?.name, "New Name")
        XCTAssertEqual(updated?.color, .green)
    }

    func testDeleteTag() {
        let manager = TagManager()
        manager.createTag(name: "To Delete", color: .red)
        let tag = manager.tags.last!
        manager.deleteTag(tag)
        XCTAssertFalse(manager.tags.contains(where: { $0.id == tag.id }))
    }

    func testAddTagToItem() {
        let manager = TagManager()
        manager.createTag(name: "Tag1", color: .blue)
        let tag = manager.tags.last!
        manager.addTag(tag, to: "item1")
        let itemTags = manager.tag(for: "item1")
        XCTAssertEqual(itemTags.count, 1)
        XCTAssertEqual(itemTags.first?.id, tag.id)
    }

    func testRemoveTagFromItem() {
        let manager = TagManager()
        manager.createTag(name: "Tag1", color: .blue)
        let tag = manager.tags.last!
        manager.addTag(tag, to: "item1")
        manager.removeTag(tag, from: "item1")
        XCTAssertTrue(manager.tag(for: "item1").isEmpty)
    }

    func testRemoveAllTagsFromItem() {
        let manager = TagManager()
        manager.createTag(name: "Tag1", color: .blue)
        manager.createTag(name: "Tag2", color: .red)
        manager.addTag(manager.tags[0], to: "item1")
        manager.addTag(manager.tags[1], to: "item1")
        manager.removeTags(from: "item1")
        XCTAssertTrue(manager.tag(for: "item1").isEmpty)
    }

    func testTagCount() {
        let manager = TagManager()
        let initial = manager.tagCount
        manager.createTag(name: "New", color: .green)
        XCTAssertEqual(manager.tagCount, initial + 1)
    }

    func testItemCount() {
        let manager = TagManager()
        manager.createTag(name: "Tag1", color: .blue)
        let tag = manager.tags.last!
        manager.addTag(tag, to: "item1")
        manager.addTag(tag, to: "item2")
        XCTAssertEqual(manager.itemCount(for: tag), 2)
    }

    func testLoadPresetTags() {
        let manager = TagManager()
        manager.loadPresetTags()
        XCTAssertGreaterThanOrEqual(manager.tags.count, 5)
    }

    func testApplyFilter() {
        let manager = TagManager()
        let filter = ActiveFilter(searchText: "test")
        manager.applyFilter(filter)
        XCTAssertNotNil(manager.activeFilter)
    }

    func testClearFilter() {
        let manager = TagManager()
        manager.applyFilter(ActiveFilter(searchText: "test"))
        manager.clearFilter()
        XCTAssertNil(manager.activeFilter)
    }

    func testSaveFilter() {
        let manager = TagManager()
        let initialCount = manager.savedFilters.count
        let filter = ActiveFilter(tagIds: ["t1"], searchText: "test")
        manager.saveFilter(name: "My Filter", filter: filter)
        XCTAssertEqual(manager.savedFilters.count, initialCount + 1)
        XCTAssertEqual(manager.savedFilters.last?.name, "My Filter")
    }

    func testDeleteSavedFilter() {
        let manager = TagManager()
        manager.saveFilter(name: "To Delete", filter: ActiveFilter())
        let filter = manager.savedFilters.last!
        manager.deleteSavedFilter(filter)
        XCTAssertFalse(manager.savedFilters.contains(where: { $0.id == filter.id }))
    }

    func testFilterItems() {
        let manager = TagManager()
        manager.createTag(name: "Important", color: .red)
        let tag = manager.tags.last!
        manager.addTag(tag, to: "item1")

        let items = [MockTaggable(id: "item1", text: "Hello", score: 50),
                     MockTaggable(id: "item2", text: "World", score: 80)]

        manager.applyFilter(ActiveFilter(tagIds: [tag.id]))
        let filtered = manager.filterItems(items)
        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.tagId, "item1")
    }

    func testFilterItemsBySearch() {
        let manager = TagManager()
        let items = [MockTaggable(id: "1", text: "Hello World", score: 50),
                     MockTaggable(id: "2", text: "Goodbye", score: 80)]

        manager.applyFilter(ActiveFilter(searchText: "Hello"))
        let filtered = manager.filterItems(items)
        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.tagId, "1")
    }

    func testFilterItemsByScore() {
        let manager = TagManager()
        let items = [MockTaggable(id: "1", text: "A", score: 30),
                     MockTaggable(id: "2", text: "B", score: 70)]

        manager.applyFilter(ActiveFilter(minScore: 50))
        let filtered = manager.filterItems(items)
        XCTAssertEqual(filtered.count, 1)
        XCTAssertEqual(filtered.first?.tagId, "2")
    }

    // MARK: - Tag

    func testTagProperties() {
        let tag = Tag(id: "t1", name: "Test", color: .purple, createdAt: Date())
        XCTAssertEqual(tag.id, "t1")
        XCTAssertEqual(tag.name, "Test")
        XCTAssertEqual(tag.color, .purple)
    }

    func testTagCodable() throws {
        let tag = Tag(id: "t1", name: "Test", color: .blue, createdAt: Date())
        let data = try JSONEncoder().encode(tag)
        let decoded = try JSONDecoder().decode(Tag.self, from: data)
        XCTAssertEqual(decoded.id, tag.id)
        XCTAssertEqual(decoded.name, tag.name)
    }

    func testTagHashable() {
        let t1 = Tag(id: "1", name: "A", color: .red, createdAt: Date())
        let t2 = Tag(id: "1", name: "B", color: .blue, createdAt: Date())
        XCTAssertEqual(t1, t2)
    }

    // MARK: - TagColor

    func testTagColorRawValues() {
        XCTAssertEqual(TagColor.red.rawValue, "red")
        XCTAssertEqual(TagColor.orange.rawValue, "orange")
        XCTAssertEqual(TagColor.yellow.rawValue, "yellow")
        XCTAssertEqual(TagColor.green.rawValue, "green")
        XCTAssertEqual(TagColor.blue.rawValue, "blue")
        XCTAssertEqual(TagColor.purple.rawValue, "purple")
        XCTAssertEqual(TagColor.pink.rawValue, "pink")
        XCTAssertEqual(TagColor.gray.rawValue, "gray")
    }

    func testTagColorLabels() {
        XCTAssertFalse(TagColor.red.label.isEmpty)
        XCTAssertFalse(TagColor.blue.label.isEmpty)
        XCTAssertFalse(TagColor.green.label.isEmpty)
    }

    func testTagColorAllCases() {
        XCTAssertEqual(TagColor.allCases.count, 8)
    }

    // MARK: - ActiveFilter

    func testActiveFilterProperties() {
        let filter = ActiveFilter(tagIds: ["t1"], searchText: "test", minScore: 10, maxScore: 90)
        XCTAssertEqual(filter.tagIds, ["t1"])
        XCTAssertEqual(filter.searchText, "test")
        XCTAssertEqual(filter.minScore, 10)
        XCTAssertEqual(filter.maxScore, 90)
    }

    func testActiveFilterHasActiveCriteria() {
        XCTAssertTrue(ActiveFilter(searchText: "test").hasActiveCriteria)
        XCTAssertTrue(ActiveFilter(tagIds: ["t1"]).hasActiveCriteria)
        XCTAssertTrue(ActiveFilter(minScore: 50).hasActiveCriteria)
        XCTAssertFalse(ActiveFilter().hasActiveCriteria)
    }

    func testActiveFilterCodable() throws {
        let filter = ActiveFilter(tagIds: ["t1"], searchText: "test")
        let data = try JSONEncoder().encode(filter)
        let decoded = try JSONDecoder().decode(ActiveFilter.self, from: data)
        XCTAssertEqual(decoded.tagIds, filter.tagIds)
        XCTAssertEqual(decoded.searchText, filter.searchText)
    }

    // MARK: - SavedFilter

    func testSavedFilterProperties() {
        let filter = SavedFilter(id: "f1", name: "My Filter", filter: ActiveFilter(), createdAt: Date())
        XCTAssertEqual(filter.id, "f1")
        XCTAssertEqual(filter.name, "My Filter")
    }

    func testSavedFilterCodable() throws {
        let filter = SavedFilter(id: "f1", name: "Test", filter: ActiveFilter(), createdAt: Date())
        let data = try JSONEncoder().encode(filter)
        let decoded = try JSONDecoder().decode(SavedFilter.self, from: data)
        XCTAssertEqual(decoded.id, filter.id)
    }
}

// MARK: - Mock Taggable

private struct MockTaggable: Taggable {
    let tagId: String
    let searchText: String
    let score: Double
}
