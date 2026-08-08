import SwiftUI

public struct TagFilterView: View {
    @Environment(TagManager.self) private var tagManager
    @State private var showCreateTag = false
    @State private var showFilterSheet = false
    @State private var editingTag: Tag?

    public init() {}

    public var body: some View {
        List {
            Section(String(localized: "tag.section.tags")) {
                ForEach(tagManager.tags) { tag in
                    HStack {
                        Circle()
                            .fill(tag.color.swiftUIColor.swiftUIColor)
                            .frame(width: 12, height: 12)
                        Text(tag.name)
                        Spacer()
                        Text("\(tagManager.itemCount(for: tag))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Button {
                            editingTag = tag
                        } label: {
                            Image(systemName: "pencil.circle")
                                .foregroundStyle(.secondary)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(String(localized: "tag.edit"))
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            tagManager.deleteTag(tag)
                        } label: {
                            Label(String(localized: "common.delete"), systemImage: "trash")
                        }
                    }
                }
            }

            Section(String(localized: "tag.section.filter")) {
                if tagManager.activeFilter != nil {
                    Button(String(localized: "tag.filter.clear")) {
                        tagManager.clearFilter()
                    }
                    .foregroundStyle(.red)
                }

                NavigationLink {
                    FilterDetailView()
                } label: {
                    Label(String(localized: "tag.filter.configure"), systemImage: "line.3.horizontal.decrease.circle")
                }

                if !tagManager.savedFilters.isEmpty {
                    Section(String(localized: "tag.section.saved")) {
                        ForEach(tagManager.savedFilters) { filter in
                            Button {
                                tagManager.applyFilter(filter.filter)
                            } label: {
                                HStack {
                                    Label(filter.name, systemImage: "bookmark.fill")
                                    Spacer()
                                    if tagManager.activeFilter?.id == filter.filter.id {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.blue)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "tag.title"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showCreateTag = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel(String(localized: "tag.create"))
            }
        }
        .sheet(isPresented: $showCreateTag) {
            CreateTagView()
        }
        .sheet(item: $editingTag) { tag in
            EditTagView(tag: tag)
        }
    }
}

// MARK: - Create Tag View

private struct CreateTagView: View {
    @Environment(TagManager.self) private var tagManager
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var color: TagColor = .blue

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "tag.create.name")) {
                    TextField(String(localized: "tag.create.name.placeholder"), text: $name)
                        .accessibilityLabel(String(localized: "tag.create.name"))
                }

                Section(String(localized: "tag.create.color")) {
                    Picker(String(localized: "tag.create.color"), selection: $color) {
                        ForEach(TagColor.allCases) { tagColor in
                            HStack {
                                Circle()
                                    .fill(tagColor.swiftUIColor.swiftUIColor)
                                    .frame(width: 12, height: 12)
                                Text(tagColor.label)
                            }
                            .tag(tagColor)
                        }
                    }
                    .pickerStyle(.inline)
                }
            }
            .navigationTitle(String(localized: "tag.create.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "common.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "tag.create.save")) {
                        tagManager.createTag(name: name, color: color)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - Edit Tag View

private struct EditTagView: View {
    @Environment(TagManager.self) private var tagManager
    @Environment(\.dismiss) private var dismiss
    let tag: Tag
    @State private var name: String
    @State private var color: TagColor

    init(tag: Tag) {
        self.tag = tag
        _name = State(initialValue: tag.name)
        _color = State(initialValue: tag.color)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "tag.edit.name")) {
                    TextField(String(localized: "tag.edit.name.placeholder"), text: $name)
                }

                Section(String(localized: "tag.edit.color")) {
                    Picker(String(localized: "tag.edit.color"), selection: $color) {
                        ForEach(TagColor.allCases) { tagColor in
                            HStack {
                                Circle()
                                    .fill(tagColor.swiftUIColor.swiftUIColor)
                                    .frame(width: 12, height: 12)
                                Text(tagColor.label)
                            }
                            .tag(tagColor)
                        }
                    }
                    .pickerStyle(.inline)
                }
            }
            .navigationTitle(String(localized: "tag.edit.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "common.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "tag.edit.save")) {
                        tagManager.updateTag(tag, name: name, color: color)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - Filter Detail View

private struct FilterDetailView: View {
    @Environment(TagManager.self) private var tagManager
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedTagIds: Set<String> = []
    @State private var minScore: Double = 0
    @State private var maxScore: Double = 100
    @State private var useScoreFilter = false
    @State private var showSaveSheet = false
    @State private var filterName = ""

    var body: some View {
        List {
            Section(String(localized: "tag.filter.search")) {
                TextField(String(localized: "tag.filter.search.placeholder"), text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityLabel(String(localized: "tag.filter.search"))
            }

            Section(String(localized: "tag.filter.tags")) {
                ForEach(tagManager.tags) { tag in
                    Button {
                        if selectedTagIds.contains(tag.id) {
                            selectedTagIds.remove(tag.id)
                        } else {
                            selectedTagIds.insert(tag.id)
                        }
                    } label: {
                        HStack {
                            Circle()
                                .fill(tag.color.swiftUIColor.swiftUIColor)
                                .frame(width: 12, height: 12)
                            Text(tag.name)
                            Spacer()
                            if selectedTagIds.contains(tag.id) {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }

            Section(String(localized: "tag.filter.score")) {
                Toggle(String(localized: "tag.filter.score.use"), isOn: $useScoreFilter)
                if useScoreFilter {
                    VStack(alignment: .leading) {
                        Text(String(localized: "tag.filter.score.min") + ": \(Int(minScore))")
                        Slider(value: $minScore, in: 0...100, step: 1)
                    }
                    VStack(alignment: .leading) {
                        Text(String(localized: "tag.filter.score.max") + ": \(Int(maxScore))")
                        Slider(value: $maxScore, in: 0...100, step: 1)
                    }
                }
            }

            Section {
                Button(String(localized: "tag.filter.apply")) {
                    let filter = ActiveFilter(
                        tagIds: selectedTagIds.isEmpty ? nil : Array(selectedTagIds),
                        searchText: searchText.isEmpty ? nil : searchText,
                        minScore: useScoreFilter ? minScore : nil,
                        maxScore: useScoreFilter ? maxScore : nil
                    )
                    tagManager.applyFilter(filter)
                    dismiss()
                }
                .disabled(!hasActiveCriteria)

                if hasActiveCriteria {
                    Button(String(localized: "tag.filter.save")) {
                        showSaveSheet = true
                    }
                }
            }
        }
        .navigationTitle(String(localized: "tag.filter.title"))
        .sheet(isPresented: $showSaveSheet) {
            NavigationStack {
                Form {
                    TextField(String(localized: "tag.filter.save.name"), text: $filterName)
                }
                .navigationTitle(String(localized: "tag.filter.save.title"))
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(String(localized: "common.cancel")) {
                            showSaveSheet = false
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(String(localized: "tag.filter.save.confirm")) {
                            let filter = ActiveFilter(
                                tagIds: selectedTagIds.isEmpty ? nil : Array(selectedTagIds),
                                searchText: searchText.isEmpty ? nil : searchText,
                                minScore: useScoreFilter ? minScore : nil,
                                maxScore: useScoreFilter ? maxScore : nil
                            )
                            tagManager.saveFilter(name: filterName, filter: filter)
                            showSaveSheet = false
                        }
                        .disabled(filterName.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
            }
        }
    }

    private var hasActiveCriteria: Bool {
        !searchText.isEmpty || !selectedTagIds.isEmpty || useScoreFilter
    }
}

// MARK: - Tag Chip

public struct TagChip: View {
    let tag: Tag
    let onRemove: (() -> Void)?

    public init(tag: Tag, onRemove: (() -> Void)? = nil) {
        self.tag = tag
        self.onRemove = onRemove
    }

    public var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(tag.color.swiftUIColor.swiftUIColor)
                .frame(width: 8, height: 8)
            Text(tag.name)
                .font(.caption)
            if let onRemove {
                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(String(localized: "tag.remove"))
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(tag.color.swiftUIColor.swiftUIColor.opacity(0.15), in: Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(tag.name)
    }
}

// MARK: - Tag Picker

public struct TagPicker: View {
    @Environment(TagManager.self) private var tagManager
    @Binding var selectedTagIds: Set<String>
    let mode: TagPickerMode

    public init(selectedTagIds: Binding<Set<String>>, mode: TagPickerMode = .single) {
        self._selectedTagIds = selectedTagIds
        self.mode = mode
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(tagManager.tags) { tag in
                Button {
                    switch mode {
                    case .single:
                        selectedTagIds = [tag.id]
                    case .multiple:
                        if selectedTagIds.contains(tag.id) {
                            selectedTagIds.remove(tag.id)
                        } else {
                            selectedTagIds.insert(tag.id)
                        }
                    }
                } label: {
                    HStack {
                        Circle()
                            .fill(tag.color.swiftUIColor.swiftUIColor)
                            .frame(width: 12, height: 12)
                        Text(tag.name)
                        Spacer()
                        if selectedTagIds.contains(tag.id) {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.blue)
                        }
                    }
                }
                .foregroundStyle(.primary)
            }
        }
    }
}

public enum TagPickerMode {
    case single
    case multiple
}

// MARK: - Filter Badge

public struct FilterBadge: View {
    let count: Int

    public init(count: Int) {
        self.count = count
    }

    public var body: some View {
        if count > 0 {
            Text("\(count)")
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundStyle(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(.blue, in: Capsule())
                .accessibilityLabel(String(localized: "tag.filter.active: \(count)"))
        }
    }
}
