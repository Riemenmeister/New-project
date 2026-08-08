import Foundation
import Observation

@MainActor
@Observable
public final class JournalStore {
    public private(set) var entries: [JournalEntry] = []
    public var sortOption: JournalSortOption = .dateNewest
    public var searchText: String = ""

    private let storageKey = "aegis_journal_entries_v1"
    private let sortKey = "aegis_journal_sort_v1"

    public init() {
        entries = PersistenceHelper.loadOrDefault([JournalEntry].self, forKey: storageKey, defaultValue: [])
        sortOption = PersistenceHelper.loadOrDefault(JournalSortOption.self, forKey: sortKey, defaultValue: .dateNewest)
    }

    // MARK: - Computed

    public var filteredEntries: [JournalEntry] {
        var result = sortedEntries

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(query) ||
                $0.content.lowercased().contains(query)
            }
        }

        return result
    }

    public var todayEntry: JournalEntry? {
        entries.first { $0.isToday }
    }

    public var favoriteEntries: [JournalEntry] {
        entries.filter(\.isFavorite)
    }

    public var stats: JournalStats {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today) ?? today
        let monthAgo = calendar.date(byAdding: .month, value: -1, to: today) ?? today

        let thisWeek = entries.filter { $0.date >= weekAgo }.count
        let thisMonth = entries.filter { $0.date >= monthAgo }.count
        let totalWords = entries.reduce(0) { $0 + $1.wordCount }
        let avgWords = entries.isEmpty ? 0 : Double(totalWords) / Double(entries.count)
        let favorites = entries.filter(\.isFavorite).count
        let streak = computeStreak()

        return JournalStats(
            totalEntries: entries.count,
            entriesThisWeek: thisWeek,
            entriesThisMonth: thisMonth,
            avgWordsPerEntry: avgWords,
            favoriteCount: favorites,
            streakDays: streak
        )
    }

    public var isPersisted: Bool {
        PersistenceHelper.exists(forKey: storageKey)
    }

    // MARK: - CRUD

    public func createEntry(
        date: Date = Date(),
        title: String = "",
        content: String = "",
        mood: Mood = .neutral,
        tags: [String] = [],
        linkedModule: JournalLinkedModule? = nil
    ) {
        let entry = JournalEntry(
            date: date,
            title: title,
            content: content,
            mood: mood,
            tags: tags,
            linkedModule: linkedModule
        )
        entries.append(entry)
        save()
    }

    public func updateEntry(_ entry: JournalEntry, title: String? = nil, content: String? = nil, mood: Mood? = nil, tags: [String]? = nil, linkedModule: JournalLinkedModule? = nil, date: Date? = nil) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        var updated = entry
        if let title { updated.title = title }
        if let content { updated.content = content }
        if let mood { updated.mood = mood }
        if let tags { updated.tags = tags }
        if let linkedModule { updated.linkedModule = linkedModule }
        if let date { updated.date = date }
        updated.updatedAt = Date()
        entries[index] = updated
        save()
    }

    public func toggleFavorite(_ entry: JournalEntry) {
        guard let index = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries[index].isFavorite.toggle()
        entries[index].updatedAt = Date()
        save()
    }

    public func deleteEntry(_ entry: JournalEntry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    public func deleteAll() {
        entries.removeAll()
        save()
    }

    // MARK: - Sorting

    public func setSortOption(_ option: JournalSortOption) {
        sortOption = option
        PersistenceHelper.save(sortOption, forKey: sortKey)
    }

    // MARK: - Helpers

    public func entry(withId id: UUID) -> JournalEntry? {
        entries.first { $0.id == id }
    }

    public func entries(forDate date: Date) -> [JournalEntry] {
        let calendar = Calendar.current
        return entries.filter { calendar.isDate($0.date, inSameDayAs: date) }
    }

    public func entries(forMood mood: Mood) -> [JournalEntry] {
        entries.filter { $0.mood == mood }
    }

    public func entries(forTag tag: String) -> [JournalEntry] {
        entries.filter { $0.tags.contains(tag) }
    }

    public func hasEntryForDate(_ date: Date) -> Bool {
        entries.contains { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    // MARK: - Prompts

    public static let prompts: [JournalPrompt] = [
        JournalPrompt(text: String(localized: "journal.prompt.aria"), category: .aria),
        JournalPrompt(text: String(localized: "journal.prompt.reflection"), category: .reflection),
        JournalPrompt(text: String(localized: "journal.prompt.gratitude"), category: .gratitude),
        JournalPrompt(text: String(localized: "journal.prompt.goal"), category: .goal),
        JournalPrompt(text: String(localized: "journal.prompt.insight"), category: .aria),
        JournalPrompt(text: String(localized: "journal.prompt.feeling"), category: .reflection),
        JournalPrompt(text: String(localized: "journal.prompt.tomorrow"), category: .goal),
        JournalPrompt(text: String(localized: "journal.prompt.message"), category: .creative),
        JournalPrompt(text: String(localized: "journal.prompt.bestdecision"), category: .reflection),
        JournalPrompt(text: String(localized: "journal.prompt.pattern"), category: .aria),
    ]

    public func randomPrompt(excluding exclude: JournalPrompt? = nil) -> JournalPrompt? {
        let available = Self.prompts.filter { $0.id != exclude?.id }
        return available.randomElement()
    }

    // MARK: - Private

    private var sortedEntries: [JournalEntry] {
        switch sortOption {
        case .dateNewest:
            entries.sorted { $0.date > $1.date }
        case .dateOldest:
            entries.sorted { $0.date < $1.date }
        case .mood:
            entries.sorted { $0.mood.sortWeight < $1.mood.sortWeight }
        case .title:
            entries.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }

    private func computeStreak() -> Int {
        let calendar = Calendar.current
        let sorted = entries.map { calendar.startOfDay(for: $0.date) }.sorted(by: >)
        guard !sorted.isEmpty else { return 0 }

        var streak = 0
        var currentDay = calendar.startOfDay(for: Date())

        for day in sorted {
            if day == currentDay {
                streak += 1
                currentDay = calendar.date(byAdding: .day, value: -1, to: currentDay) ?? currentDay
            } else if day == calendar.date(byAdding: .day, value: -1, to: currentDay) {
                currentDay = day
                streak += 1
            } else {
                break
            }
        }

        return streak
    }

    private func save() {
        PersistenceHelper.saveAsync(entries, forKey: storageKey)
    }
}
