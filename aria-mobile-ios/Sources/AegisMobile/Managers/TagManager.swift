import Foundation
import Observation

@MainActor
@Observable
public final class TagManager {
    public private(set) var tags: [Tag] = []
    public private(set) var itemTags: [String: [Tag]] = [:]
    public private(set) var savedFilters: [SavedFilter] = []
    public private(set) var activeFilter: ActiveFilter?

    private let tagsKey = "aegis_tags_v1"
    private let itemTagsKey = "aegis_item_tags_v1"
    private let savedFiltersKey = "aegis_saved_filters_v1"

    public init() {
        tags = PersistenceHelper.loadOrDefault([Tag].self, forKey: tagsKey, defaultValue: [])
        itemTags = PersistenceHelper.loadOrDefault([String: [Tag]].self, forKey: itemTagsKey, defaultValue: [:])
        savedFilters = PersistenceHelper.loadOrDefault([SavedFilter].self, forKey: savedFiltersKey, defaultValue: [])
    }

    // MARK: - Tags

    public func createTag(name: String, color: TagColor) {
        let tag = Tag(id: UUID().uuidString, name: name, color: color, createdAt: Date())
        tags.append(tag)
        save()
    }

    public func updateTag(_ tag: Tag, name: String, color: TagColor) {
        if let index = tags.firstIndex(where: { $0.id == tag.id }) {
            tags[index] = Tag(id: tag.id, name: name, color: color, createdAt: tag.createdAt)
            save()
        }
    }

    public func deleteTag(_ tag: Tag) {
        tags.removeAll { $0.id == tag.id }
        for (key, value) in itemTags {
            itemTags[key] = value.filter { $0.id != tag.id }
        }
        save()
    }

    public func tag(for itemId: String) -> [Tag] {
        itemTags[itemId] ?? []
    }

    public func addTag(_ tag: Tag, to itemId: String) {
        var current = itemTags[itemId] ?? []
        if !current.contains(where: { $0.id == tag.id }) {
            current.append(tag)
            itemTags[itemId] = current
            save()
        }
    }

    public func removeTag(_ tag: Tag, from itemId: String) {
        itemTags[itemId]?..removeAll { $0.id == tag.id }
        save()
    }

    public func removeTags(from itemId: String) {
        itemTags.removeValue(forKey: itemId)
        save()
    }

    // MARK: - Filtering

    public func applyFilter(_ filter: ActiveFilter) {
        activeFilter = filter
    }

    public func clearFilter() {
        activeFilter = nil
    }

    public func filterItems<T: Taggable>(_ items: [T]) -> [T] {
        guard let filter = activeFilter else { return items }
        return items.filter { item in
            let itemTagIds = itemTags[item.tagId]?.map(\.id) ?? []
            if let tagFilter = filter.tagIds {
                guard tagFilter.allSatisfy({ itemTagIds.contains($0) }) else { return false }
            }
            if let search = filter.searchText, !search.isEmpty {
                guard item.searchText.localizedCaseInsensitiveContains(search) else { return false }
            }
            if let minScore = filter.minScore {
                guard item.score >= minScore else { return false }
            }
            if let maxScore = filter.maxScore {
                guard item.score <= maxScore else { return false }
            }
            return true
        }
    }

    // MARK: - Saved Filters

    public func saveFilter(name: String, filter: ActiveFilter) {
        let saved = SavedFilter(id: UUID().uuidString, name: name, filter: filter, createdAt: Date())
        savedFilters.append(saved)
        save()
    }

    public func deleteSavedFilter(_ filter: SavedFilter) {
        savedFilters.removeAll { $0.id == filter.id }
        save()
    }

    // MARK: - Preset Tags

    public func loadPresetTags() {
        let presets = [
            Tag(id: "preset_important", name: String(localized: "tag.preset.important"), color: .red, createdAt: Date()),
            Tag(id: "preset_review", name: String(localized: "tag.preset.review"), color: .orange, createdAt: Date()),
            Tag(id: "preset_done", name: String(localized: "tag.preset.done"), color: .green, createdAt: Date()),
            Tag(id: "preset_question", name: String(localized: "tag.preset.question"), color: .blue, createdAt: Date()),
            Tag(id: "preset_idea", name: String(localized: "tag.preset.idea"), color: .purple, createdAt: Date()),
        ]
        for preset in presets {
            if !tags.contains(where: { $0.id == preset.id }) {
                tags.append(preset)
            }
        }
        save()
    }

    public var tagCount: Int { tags.count }

    public func itemCount(for tag: Tag) -> Int {
        itemTags.values.filter { $0.contains(where: { $0.id == tag.id }) }.count
    }

    // MARK: - Private

    private func save() {
        PersistenceHelper.save(tags, forKey: tagsKey)
        PersistenceHelper.save(itemTags, forKey: itemTagsKey)
        PersistenceHelper.save(savedFilters, forKey: savedFiltersKey)
    }
}


