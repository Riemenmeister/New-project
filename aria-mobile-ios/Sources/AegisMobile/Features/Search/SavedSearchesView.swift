import SwiftUI

public struct SavedSearchesView: View {
    @Environment(SearchStore.self) private var searchStore
    @State private var showSaveDialog = false
    @State private var searchName = ""
    @Environment(\.dismiss) private var dismiss

    public init() {}

    public var body: some View {
        List {
            // MARK: - Saved Searches
            Section(String(localized: "search.saved.title")) {
                if searchStore.savedSearches.isEmpty {
                    Text(String(localized: "search.saved.empty"))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(searchStore.savedSearches) { saved in
                        Button {
                            searchStore.applySavedSearch(saved)
                            dismiss()
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(saved.name)
                                    .font(.headline)
                                Text(saved.query)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                HStack {
                                    Text(saved.module.label)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    Text("·")
                                        .foregroundStyle(.secondary)
                                    Text(saved.createdAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                searchStore.removeSavedSearch(saved)
                            } label: {
                                Label(String(localized: "common.delete"), systemImage: "trash")
                            }
                        }
                        .accessibilityHint(String(localized: "search.saved.hint"))
                    }
                }
            }

            // MARK: - Search History
            Section(String(localized: "search.history.title")) {
                if searchStore.searchHistory.isEmpty {
                    Text(String(localized: "search.history.empty"))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(searchStore.searchHistory) { entry in
                        Button {
                            searchStore.query = entry.query
                            dismiss()
                        } label: {
                            HStack {
                                Image(systemName: "clock")
                                    .foregroundStyle(.secondary)
                                    .frame(width: 20)
                                VStack(alignment: .leading) {
                                    Text(entry.query)
                                        .font(.headline)
                                    Text("\(entry.resultCount) \(String(localized: "search.history.results"))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(entry.searchedAt.formatted(.relative(presentation: .named)))
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                searchStore.removeFromHistory(entry)
                            } label: {
                                Label(String(localized: "common.delete"), systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "search.saved.viewtitle"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(String(localized: "search.history.clear")) {
                    searchStore.clearHistory()
                }
                .disabled(searchStore.searchHistory.isEmpty)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Save Search Dialog

public struct SaveSearchDialog: View {
    @Binding var isPresented: Bool
    @Binding var searchName: String
    let onSave: () -> Void

    public init(isPresented: Binding<Bool>, searchName: Binding<String>, onSave: @escaping () -> Void) {
        self._isPresented = isPresented
        self._searchName = searchName
        self.onSave = onSave
    }

    public var body: some View {
        NavigationStack {
            List {
                Section(String(localized: "search.save.name")) {
                    TextField(String(localized: "search.save.placeholder"), text: $searchName)
                        .textInputAutocapitalization(.words)
                }
            }
            .navigationTitle(String(localized: "search.save.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "common.cancel")) {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "common.done")) {
                        onSave()
                        isPresented = false
                    }
                    .disabled(searchName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
