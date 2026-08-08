import SwiftUI

public struct GlobalSearchView: View {
    @Environment(AegisImportStore.self) private var importStore
    @Environment(AriaChatStore.self) private var chatStore
    @Environment(InterfaceShutdownStore.self) private var interfaceStore
    @Environment(AriaCoreStore.self) private var coreStore
    @Environment(NodeRPGStore.self) private var rpgStore

    @State private var searchStore = SearchStore.shared
    @State private var showSaveDialog = false
    @State private var searchName = ""

    public init() {}

    public var body: some View {
        List {
            if searchStore.query.isEmpty {
                searchPlaceholder
            } else if searchStore.results.isEmpty {
                emptyState
            } else {
                resultsList
            }
        }
        .searchable(
            text: $searchStore.query,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: String(localized: "search.placeholder")
        )
        .searchSuggestions {
            ForEach(searchStore.searchSuggestions, id: \.self) { suggestion in
                Button {
                    searchStore.query = suggestion
                } label: {
                    Label(suggestion, systemImage: "magnifyingglass")
                }
            }
        }
        .onChange(of: searchStore.query) { _, _ in
            searchStore.search(
                chatStore: chatStore,
                importStore: importStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore
            )
        }
        .onChange(of: searchStore.selectedModule) { _, _ in
            searchStore.search(
                chatStore: chatStore,
                importStore: importStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore
            )
        }
        .navigationTitle(String(localized: "search.title"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    NavigationLink {
                        SavedSearchesView()
                    } label: {
                        Label(String(localized: "search.saved"), systemImage: "bookmark")
                    }

                    Button {
                        searchName = searchStore.query
                        showSaveDialog = true
                    } label: {
                        Label(String(localized: "search.save.current"), systemImage: "plus.circle")
                    }
                    .disabled(searchStore.query.trimmingCharacters(in: .whitespaces).isEmpty)
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showSaveDialog) {
            SaveSearchDialog(isPresented: $showSaveDialog, searchName: $searchName) {
                searchStore.saveSearch(name: searchName)
            }
        }
    }

    // MARK: - Placeholder

    private var searchPlaceholder: some View {
        VStack(spacing: 24) {
            Section(String(localized: "search.filter")) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(SearchStore.SearchModule.allCases) { module in
                            FilterChip(
                                title: module.label,
                                isSelected: searchStore.selectedModule == module,
                                action: { searchStore.selectedModule = module }
                            )
                        }
                    }
                }
            }

            if !searchStore.savedSearches.isEmpty {
                Section(String(localized: "search.saved.quickaccess")) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(searchStore.savedSearches.prefix(5)) { saved in
                                Button {
                                    searchStore.applySavedSearch(saved)
                                } label: {
                                    HStack {
                                        Image(systemName: "bookmark.fill")
                                            .font(.caption)
                                        Text(saved.name)
                                            .font(.caption.weight(.medium))
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.accentColor.opacity(0.12))
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }

            Section(String(localized: "search.recent")) {
                recentStats
            }
        }
    }

    private var recentStats: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                StatTile(label: String(localized: "search.messages"), value: "\(chatStore.messages.count)")
                StatTile(label: String(localized: "search.imports"), value: "\(importStore.bundles.count)")
                StatTile(label: String(localized: "search.interfaces"), value: "\(interfaceStore.entries.count)")
            }
            HStack {
                StatTile(label: String(localized: "search.coreevents"), value: "\(coreStore.interfaceEreignisse.count)")
                StatTile(label: String(localized: "search.rpgnodes"), value: "\(rpgStore.nodes.count)")
                StatTile(label: String(localized: "search.total"), value: "\(totalEntries)")
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var totalEntries: Int {
        chatStore.messages.count +
        importStore.totalHosts +
        interfaceStore.entries.count +
        coreStore.interfaceEreignisse.count +
        rpgStore.nodes.count
    }

    // MARK: - Empty

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            Text(String(localized: "search.empty"))
                .font(.headline)
            Text(String(localized: "search.empty.description"))
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Results

    private var resultsList: some View {
        Group {
            Section(String(localized: "search.filter")) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(SearchStore.SearchModule.allCases) { module in
                            FilterChip(
                                title: module.label,
                                isSelected: searchStore.selectedModule == module,
                                action: { searchStore.selectedModule = module }
                            )
                        }
                    }
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
            }

            ForEach(groupedResults, id: \.key) { module, moduleResults in
                Section(module.label) {
                    ForEach(moduleResults) { result in
                        SearchResultRow(result: result)
                    }
                }
            }
        }
    }

    private var groupedResults: [(key: SearchStore.SearchResultModule, value: [SearchStore.SearchResult])] {
        Dictionary(grouping: searchStore.results) { $0.module }
            .sorted { $0.key.rawValue < $1.key.rawValue }
    }
}

// MARK: - Filter Chip

private struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.accentColor : Color.secondary.opacity(0.12))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Search Result Row

private struct SearchResultRow: View {
    let result: SearchStore.SearchResult

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: result.icon)
                .font(.title3)
                .foregroundStyle(moduleColor)
                .frame(width: 28)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(result.title)
                    .font(.headline)
                    .lineLimit(1)

                Text(result.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                if !result.detail.isEmpty {
                    Text(result.detail)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(result.title), \(result.subtitle)")
    }

    private var moduleColor: Color {
        switch result.module {
        case .chat: .green
        case .importModule: .blue
        case .interfaces: .orange
        case .core: .purple
        case .training: .pink
        }
    }
}
