import Foundation
import Observation

@MainActor
@Observable
public final class SearchStore {
    @ObservationIgnored public static let shared = SearchStore()

    public var query = ""
    public var selectedModule: SearchModule = .all
    public var results: [SearchResult] = []
    public private(set) var searchHistory: [SearchHistoryEntry] = []
    public private(set) var savedSearches: [SavedSearch] = []

    private var debounceTask: Task<Void, Never>?
    private let maxHistoryCount = 20
    private let historyKey = "aegis_search_history_v1"
    private let savedSearchesKey = "aegis_saved_searches_v1"

    public enum SearchModule: String, CaseIterable, Identifiable {
        case all
        case chat
        case imports
        case interfaces
        case core
        case training

        public var id: String { rawValue }

        public var label: String {
            switch self {
            case .all: String(localized: "search.module.all")
            case .chat: String(localized: "tab.chat")
            case .imports: String(localized: "tab.import")
            case .interfaces: String(localized: "tab.interfaces")
            case .core: String(localized: "tab.ariacore")
            case .training: String(localized: "tab.training")
            }
        }
    }

    public enum SearchResultModule: String, CaseIterable {
        case chat
        case importModule
        case interfaces
        case core
        case training

        public var label: String {
            switch self {
            case .chat: String(localized: "tab.chat")
            case .importModule: String(localized: "tab.import")
            case .interfaces: String(localized: "tab.interfaces")
            case .core: String(localized: "tab.ariacore")
            case .training: String(localized: "tab.training")
            }
        }
    }

    public struct SearchResult: Identifiable {
        public let id = UUID()
        public let module: SearchResultModule
        public let title: String
        public let subtitle: String
        public let detail: String
        public let icon: String
        public let matchRanges: [Range<String.Index>]

        public init(module: SearchResultModule, title: String, subtitle: String, detail: String, icon: String, matchRanges: [Range<String.Index>] = []) {
            self.module = module
            self.title = title
            self.subtitle = subtitle
            self.detail = detail
            self.icon = icon
            self.matchRanges = matchRanges
        }
    }

    public init() {
        loadHistory()
        loadSavedSearches()
    }

    // MARK: - Search

    public func search(
        chatStore: AriaChatStore,
        importStore: AegisImportStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore
    ) {
        debounceTask?.cancel()

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            results = []
            return
        }

        debounceTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(150))
            guard !Task.isCancelled else { return }
            self?.executeSearch(
                query: trimmed,
                chatStore: chatStore,
                importStore: importStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore
            )
        }
    }

    private func executeSearch(
        query: String,
        chatStore: AriaChatStore,
        importStore: AegisImportStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore
    ) {
        var found: [SearchResult] = []
        let q = query.lowercased()

        if selectedModule == .all || selectedModule == .chat {
            found += searchChat(query: q, store: chatStore)
        }
        if selectedModule == .all || selectedModule == .imports {
            found += searchImports(query: q, store: importStore)
        }
        if selectedModule == .all || selectedModule == .interfaces {
            found += searchInterfaces(query: q, store: interfaceStore)
        }
        if selectedModule == .all || selectedModule == .core {
            found += searchCore(query: q, store: coreStore)
        }
        if selectedModule == .all || selectedModule == .training {
            found += searchTraining(query: q, store: rpgStore)
        }

        results = found
        addToHistory(query: query, resultCount: found.count)
    }

    // MARK: - History

    public func addToHistory(query: String, resultCount: Int) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        searchHistory.removeAll { $0.query.lowercased() == trimmed.lowercased() }
        let entry = SearchHistoryEntry(query: trimmed, resultCount: resultCount, searchedAt: Date())
        searchHistory.insert(entry, at: 0)

        if searchHistory.count > maxHistoryCount {
            searchHistory = Array(searchHistory.prefix(maxHistoryCount))
        }
        saveHistory()
    }

    public func removeFromHistory(_ entry: SearchHistoryEntry) {
        searchHistory.removeAll { $0.id == entry.id }
        saveHistory()
    }

    public func clearHistory() {
        searchHistory.removeAll()
        saveHistory()
    }

    // MARK: - Saved Searches

    public func saveSearch(name: String? = nil) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let searchName = name ?? trimmed
        let saved = SavedSearch(
            name: searchName,
            query: trimmed,
            module: selectedModule,
            createdAt: Date()
        )
        savedSearches.insert(saved, at: 0)
        saveSavedSearches()
    }

    public func removeSavedSearch(_ saved: SavedSearch) {
        savedSearches.removeAll { $0.id == saved.id }
        saveSavedSearches()
    }

    public func applySavedSearch(_ saved: SavedSearch) {
        query = saved.query
        selectedModule = saved.module
    }

    // MARK: - Suggestions

    public var searchSuggestions: [String] {
        let recent = searchHistory.prefix(5).map { $0.query }
        let saved = savedSearches.prefix(3).map { $0.name }
        var suggestions: [String] = []
        suggestions.append(contentsOf: saved)
        for query in recent {
            if !suggestions.contains(query) {
                suggestions.append(query)
            }
        }
        return Array(suggestions.prefix(8))
    }

    // MARK: - Private

    private func loadHistory() {
        searchHistory = PersistenceHelper.loadOrDefault([SearchHistoryEntry].self, forKey: historyKey, defaultValue: [])
    }

    private func saveHistory() {
        PersistenceHelper.save(searchHistory, forKey: historyKey)
    }

    private func loadSavedSearches() {
        savedSearches = PersistenceHelper.loadOrDefault([SavedSearch].self, forKey: savedSearchesKey, defaultValue: [])
    }

    private func saveSavedSearches() {
        PersistenceHelper.save(savedSearches, forKey: savedSearchesKey)
    }

    // MARK: - Chat

    private func searchChat(query: String, store: AriaChatStore) -> [SearchResult] {
        store.messages.compactMap { message in
            guard message.text.lowercased().contains(query) else { return nil }
            let ranges = message.text.lowercased().ranges(of: query)
            return SearchResult(
                module: .chat,
                title: message.role.label,
                subtitle: String(message.text.prefix(80)),
                detail: Self.formatter.string(from: message.createdAt),
                icon: message.role == .user ? "person.fill" : "brain.head.profile",
                matchRanges: ranges
            )
        }
    }

    // MARK: - Imports

    private func searchImports(query: String, store: AegisImportStore) -> [SearchResult] {
        var found: [SearchResult] = []

        for bundle in store.bundles {
            if bundle.sourceName.lowercased().contains(query) {
                found.append(SearchResult(
                    module: .importModule,
                    title: bundle.sourceName,
                    subtitle: "\(bundle.hosts.count) Hosts, \(bundle.baselines.count) Baselines",
                    detail: Self.formatter.string(from: bundle.importedAt),
                    icon: "tray.and.arrow.down"
                ))
            }

            for host in bundle.hosts where host.hostname.lowercased().contains(query) {
                found.append(SearchResult(
                    module: .importModule,
                    title: host.hostname,
                    subtitle: "Score: \(host.score), \(host.severity.label)",
                    detail: host.timestamp,
                    icon: "desktopcomputer"
                ))
            }

            for alert in bundle.predictiveAlerts where alert.message.lowercased().contains(query) {
                found.append(SearchResult(
                    module: .importModule,
                    title: alert.hostname,
                    subtitle: alert.message,
                    detail: alert.eventTimestamp,
                    icon: "exclamationmark.triangle"
                ))
            }
        }

        return found
    }

    // MARK: - Interfaces

    private func searchInterfaces(query: String, store: InterfaceShutdownStore) -> [SearchResult] {
        store.entries.compactMap { entry in
            let matchesTool = entry.toolName.lowercased().contains(query)
            let matchesNotes = entry.notes.lowercased().contains(query)
            let matchesKind = entry.kind.rawValue.lowercased().contains(query)
            let matchesStatus = entry.status.label.lowercased().contains(query)

            guard matchesTool || matchesNotes || matchesKind || matchesStatus else { return nil }

            let subtitle: String
            if matchesNotes {
                subtitle = entry.notes
            } else {
                subtitle = "\(entry.kind.rawValue) — \(entry.status.label)"
            }

            return SearchResult(
                module: .interfaces,
                title: entry.toolName.isEmpty ? entry.kind.rawValue : entry.toolName,
                subtitle: subtitle,
                detail: Self.formatter.string(from: entry.createdAt),
                icon: "cable.connector"
            )
        }
    }

    // MARK: - Aria Core

    private func searchCore(query: String, store: AriaCoreStore) -> [SearchResult] {
        var found: [SearchResult] = []

        for event in store.interfaceEreignisse {
            if event.tool.lowercased().contains(query) || event.notiz.lowercased().contains(query) {
                found.append(SearchResult(
                    module: .core,
                    title: event.tool,
                    subtitle: "\(event.verbindung.rawValue) — \(event.status)",
                    detail: event.zeitstempel,
                    icon: "brain.head.profile"
                ))
            }
        }

        if let result = store.lastAutonomyResult {
            if result.grund.lowercased().contains(query) || result.regel.lowercased().contains(query) {
                found.append(SearchResult(
                    module: .core,
                    title: "Autonomie: \(result.entscheidung.label)",
                    subtitle: result.grund,
                    detail: result.regel,
                    icon: "checkmark.shield"
                ))
            }
        }

        if let result = store.lastHyperempathyResult {
            if result.menschlichesSignal.lowercased().contains(query) {
                found.append(SearchResult(
                    module: .core,
                    title: "Hyperempathie: \(result.polaritaet.label)",
                    subtitle: result.menschlichesSignal,
                    detail: result.naechsterSchritt,
                    icon: "brain"
                ))
            }
        }

        return found
    }

    // MARK: - Training

    private func searchTraining(query: String, store: NodeRPGStore) -> [SearchResult] {
        var found: [SearchResult] = []

        for entry in store.log where entry.lowercased().contains(query) {
            found.append(SearchResult(
                module: .training,
                title: String(entry.prefix(60)),
                subtitle: "Quest-Log",
                detail: "",
                icon: "sparkles"
            ))
        }

        for node in store.nodes {
            if node.coordinate.lowercased().contains(query) || node.role.lowercased().contains(query) {
                found.append(SearchResult(
                    module: .training,
                    title: "\(node.coordinate) — \(node.role)",
                    subtitle: "\(String(localized: "search.strength")): \(node.strength), \(String(localized: "search.resonance")): \(node.resonance), \(String(localized: "search.drift")): \(node.drift)",
                    detail: "",
                    icon: "circle.grid.3x3"
                ))
            }
        }

        return found
    }

    // MARK: - Helpers

    private static let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()
}

// MARK: - Search History Entry

public struct SearchHistoryEntry: Codable, Identifiable, Sendable {
    public let id: UUID
    public let query: String
    public let resultCount: Int
    public let searchedAt: Date

    public init(query: String, resultCount: Int, searchedAt: Date) {
        self.id = UUID()
        self.query = query
        self.resultCount = resultCount
        self.searchedAt = searchedAt
    }
}

// MARK: - Saved Search

public struct SavedSearch: Codable, Identifiable, Sendable {
    public let id: UUID
    public let name: String
    public let query: String
    public let module: SearchStore.SearchModule
    public let createdAt: Date

    public init(name: String, query: String, module: SearchStore.SearchModule, createdAt: Date) {
        self.id = UUID()
        self.name = name
        self.query = query
        self.module = module
        self.createdAt = createdAt
    }
}

// MARK: - String Extension

private extension String {
    func ranges(of substring: String) -> [Range<String.Index>] {
        var found: [Range<String.Index>] = []
        var searchStartIndex = self.startIndex
        while searchStartIndex < self.endIndex,
              let range = self.range(of: substring, options: .caseInsensitive, range: searchStartIndex..<self.endIndex) {
            found.append(range)
            searchStartIndex = range.upperBound
        }
        return found
    }
}
