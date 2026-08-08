import SwiftUI

public struct JournalView: View {
    @Environment(JournalStore.self) private var journalStore
    @State private var showingNewEntry = false
    @State private var editingEntry: JournalEntry?
    @State private var currentPrompt: JournalPrompt?

    public init() {}

    public var body: some View {
        List {
            statsSection

            if let today = journalStore.todayEntry {
                Section(String(localized: "journal.section.today")) {
                    JournalEntryRow(entry: today) {
                        editingEntry = today
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            journalStore.deleteEntry(today)
                        } label: {
                            Label(String(localized: "journal.delete"), systemImage: "trash")
                        }
                    }
                }
            } else {
                Section(String(localized: "journal.section.today")) {
                    Button {
                        showingNewEntry = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.blue)
                            Text(String(localized: "journal.newentry"))
                                .foregroundStyle(.blue)
                        }
                    }
                }
            }

            if let prompt = currentPrompt {
                Section(String(localized: "journal.section.prompt")) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "lightbulb.fill")
                                .foregroundStyle(.yellow)
                            Text(prompt.category.label)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text(prompt.text)
                            .font(.subheadline)
                        Button {
                            showingNewEntry = true
                        } label: {
                            Text(String(localized: "journal.prompt.write"))
                                .font(.caption)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }

            Section(String(localized: "journal.section.all")) {
                if journalStore.filteredEntries.isEmpty {
                    Text(String(localized: "journal.empty"))
                        .foregroundStyle(.secondary)
                        .font(.footnote)
                } else {
                    ForEach(journalStore.filteredEntries) { entry in
                        JournalEntryRow(entry: entry) {
                            editingEntry = entry
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                journalStore.deleteEntry(entry)
                            } label: {
                                Label(String(localized: "journal.delete"), systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .leading) {
                            Button {
                                journalStore.toggleFavorite(entry)
                            } label: {
                                Label(
                                    entry.isFavorite ? String(localized: "journal.unfavorite") : String(localized: "journal.favorite"),
                                    systemImage: entry.isFavorite ? "star.slash" : "star.fill"
                                )
                            }
                            .tint(entry.isFavorite ? .gray : .yellow)
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "journal.title"))
        .searchable(text: $journalStore.searchText, prompt: String(localized: "journal.search.prompt"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    ForEach(JournalSortOption.allCases, id: \.self) { option in
                        Button {
                            journalStore.setSortOption(option)
                        } label: {
                            HStack {
                                Text(option.label)
                                if journalStore.sortOption == option {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                    Divider()
                    Button {
                        currentPrompt = journalStore.randomPrompt(excluding: currentPrompt)
                    } label: {
                        Label(String(localized: "journal.newprompt"), systemImage: "lightbulb")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .accessibilityLabel(String(localized: "journal.options"))
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingNewEntry = true
                } label: {
                    Image(systemName: "plus")
                        .accessibilityLabel(String(localized: "journal.new"))
                }
            }
        }
        .sheet(isPresented: $showingNewEntry) {
            NewJournalEntrySheet(prompt: currentPrompt)
        }
        .sheet(item: $editingEntry) { entry in
            EditJournalEntrySheet(entry: entry)
        }
        .task {
            currentPrompt = journalStore.randomPrompt()
        }
    }

    // MARK: - Stats

    private var statsSection: some View {
        Section(String(localized: "journal.stats")) {
            HStack {
                StatTile(label: String(localized: "journal.stats.total"), value: "\(journalStore.stats.totalEntries)")
                StatTile(label: String(localized: "journal.stats.week"), value: "\(journalStore.stats.entriesThisWeek)")
                StatTile(label: String(localized: "journal.stats.streak"), value: "\(journalStore.stats.streakDays)d")
            }
            HStack {
                StatTile(label: String(localized: "journal.stats.avgwords"), value: "\(Int(journalStore.stats.avgWordsPerEntry))")
                StatTile(label: String(localized: "journal.stats.favorites"), value: "\(journalStore.stats.favoriteCount)")
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Entry Row

private struct JournalEntryRow: View {
    let entry: JournalEntry
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: 12) {
                Text(entry.mood.emoji)
                    .font(.title2)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        if !entry.title.isEmpty {
                            Text(entry.title)
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(1)
                        }
                        if entry.isFavorite {
                            Image(systemName: "star.fill")
                                .font(.caption2)
                                .foregroundStyle(.yellow)
                                .accessibilityLabel(String(localized: "journal.favorite"))
                        }
                    }

                    if !entry.content.isEmpty {
                        Text(entry.content)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }

                    HStack(spacing: 6) {
                        Text(entry.date.formatted(.dateTime.day().month()))
                            .font(.caption2)
                            .foregroundStyle(.tertiary)

                        if let module = entry.linkedModule {
                            Image(systemName: module.systemImage)
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }

                        Text("\(entry.wordCount) \(String(localized: "journal.words"))")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(entry.mood.label), \(entry.title.isEmpty ? entry.content.prefix(50).description : entry.title)")
    }
}

// MARK: - New Entry Sheet

private struct NewJournalEntrySheet: View {
    @Environment(JournalStore.self) private var journalStore
    @Environment(\.dismiss) private var dismiss

    let prompt: JournalPrompt?

    @State private var date = Date()
    @State private var title = ""
    @State private var content = ""
    @State private var mood: Mood = .neutral
    @State private var linkedModule: JournalLinkedModule = .none

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "journal.new.date")) {
                    DatePicker(String(localized: "journal.new.date"), selection: $date, displayedComponents: .date)
                }

                Section(String(localized: "journal.new.details")) {
                    TextField(String(localized: "journal.new.title.placeholder"), text: $title)
                    TextField(String(localized: "journal.new.content.placeholder"), text: $content, axis: .vertical)
                        .lineLimit(5...15)
                }

                Section(String(localized: "journal.new.mood")) {
                    Picker(String(localized: "journal.new.mood"), selection: $mood) {
                        ForEach(Mood.allCases, id: \.self) { m in
                            Text("\(m.emoji) \(m.label)").tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section(String(localized: "journal.new.options")) {
                    Picker(String(localized: "journal.new.module"), selection: $linkedModule) {
                        ForEach(JournalLinkedModule.allCases, id: \.self) { m in
                            Label(m.label, systemImage: m.systemImage).tag(m)
                        }
                    }
                }

                if let prompt {
                    Section(String(localized: "journal.new.prompt")) {
                        HStack {
                            Image(systemName: "lightbulb.fill")
                                .foregroundStyle(.yellow)
                            Text(prompt.text)
                                .font(.caption)
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "journal.new.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "journal.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "journal.save")) {
                        journalStore.createEntry(
                            date: date,
                            title: title,
                            content: content,
                            mood: mood,
                            linkedModule: linkedModule == .none ? nil : linkedModule
                        )
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Edit Entry Sheet

private struct EditJournalEntrySheet: View {
    @Environment(JournalStore.self) private var journalStore
    @Environment(\.dismiss) private var dismiss

    let entry: JournalEntry
    @State private var date: Date
    @State private var title: String
    @State private var content: String
    @State private var mood: Mood
    @State private var linkedModule: JournalLinkedModule

    init(entry: JournalEntry) {
        self.entry = entry
        _date = State(initialValue: entry.date)
        _title = State(initialValue: entry.title)
        _content = State(initialValue: entry.content)
        _mood = State(initialValue: entry.mood)
        _linkedModule = State(initialValue: entry.linkedModule ?? .none)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "journal.new.date")) {
                    DatePicker(String(localized: "journal.new.date"), selection: $date, displayedComponents: .date)
                }

                Section(String(localized: "journal.new.details")) {
                    TextField(String(localized: "journal.new.title.placeholder"), text: $title)
                    TextField(String(localized: "journal.new.content.placeholder"), text: $content, axis: .vertical)
                        .lineLimit(5...15)
                }

                Section(String(localized: "journal.new.mood")) {
                    Picker(String(localized: "journal.new.mood"), selection: $mood) {
                        ForEach(Mood.allCases, id: \.self) { m in
                            Text("\(m.emoji) \(m.label)").tag(m)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section(String(localized: "journal.new.options")) {
                    Picker(String(localized: "journal.new.module"), selection: $linkedModule) {
                        ForEach(JournalLinkedModule.allCases, id: \.self) { m in
                            Label(m.label, systemImage: m.systemImage).tag(m)
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "journal.edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "journal.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "journal.save")) {
                        journalStore.updateEntry(
                            entry,
                            title: title,
                            content: content,
                            mood: mood,
                            linkedModule: linkedModule == .none ? nil : linkedModule,
                            date: date
                        )
                        dismiss()
                    }
                }
            }
        }
    }
}
