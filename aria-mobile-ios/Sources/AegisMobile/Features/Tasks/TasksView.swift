import SwiftUI

public struct TasksView: View {
    @Environment(TaskStore.self) private var taskStore
    @State private var showingNewTask = false
    @State private var editingTask: TaskItem?

    public init() {}

    public var body: some View {
        List {
            statsSection

            if !taskStore.overdueItems.isEmpty {
                Section(String(localized: "tasks.section.overdue")) {
                    ForEach(taskStore.overdueItems) { task in
                        TaskRow(task: task) {
                            taskStore.toggleComplete(task)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                taskStore.deleteTask(task)
                            } label: {
                                Label(String(localized: "tasks.delete"), systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .leading) {
                            Button {
                                taskStore.completeTask(task)
                            } label: {
                                Label(String(localized: "tasks.complete"), systemImage: "checkmark")
                            }
                            .tint(.green)
                        }
                    }
                }
            }

            if !taskStore.dueTodayItems.isEmpty && taskStore.overdueItems.isEmpty {
                Section(String(localized: "tasks.section.duetoday")) {
                    ForEach(taskStore.dueTodayItems) { task in
                        TaskRow(task: task) {
                            taskStore.toggleComplete(task)
                        }
                    }
                }
            }

            Section(String(localized: "tasks.section.pending")) {
                if taskStore.pendingItems.isEmpty {
                    Text(String(localized: "tasks.empty"))
                        .foregroundStyle(.secondary)
                        .font(.footnote)
                } else {
                    ForEach(taskStore.pendingItems) { task in
                        TaskRow(task: task) {
                            taskStore.toggleComplete(task)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                taskStore.deleteTask(task)
                            } label: {
                                Label(String(localized: "tasks.delete"), systemImage: "trash")
                            }
                        }
                        .swipeActions(edge: .leading) {
                            Button {
                                taskStore.completeTask(task)
                            } label: {
                                Label(String(localized: "tasks.complete"), systemImage: "checkmark")
                            }
                            .tint(.green)
                        }
                    }
                }
            }

            if !taskStore.completedItems.isEmpty {
                Section(String(localized: "tasks.section.completed")) {
                    ForEach(taskStore.completedItems) { task in
                        TaskRow(task: task) {
                            taskStore.uncompleteTask(task)
                        }
                    }
                    .onDelete { indexSet in
                        let toDelete = indexSet.map { taskStore.completedItems[$0] }
                        for task in toDelete {
                            taskStore.deleteTask(task)
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "tasks.title"))
        .searchable(text: $taskStore.searchText, prompt: String(localized: "tasks.search.prompt"))
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    ForEach(TaskSortOption.allCases, id: \.self) { option in
                        Button {
                            taskStore.setSortOption(option)
                        } label: {
                            HStack {
                                Text(option.label)
                                if taskStore.sortOption == option {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                    Divider()
                    Button(role: .destructive) {
                        taskStore.deleteCompleted()
                    } label: {
                        Label(String(localized: "tasks.deletecompleted"), systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .accessibilityLabel(String(localized: "tasks.options"))
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingNewTask = true
                } label: {
                    Image(systemName: "plus")
                        .accessibilityLabel(String(localized: "tasks.new"))
                }
            }
        }
        .sheet(isPresented: $showingNewTask) {
            NewTaskSheet()
        }
        .sheet(item: $editingTask) { task in
            EditTaskSheet(task: task)
        }
    }

    private var statsSection: some View {
        Section(String(localized: "tasks.stats")) {
            HStack {
                StatTile(label: String(localized: "tasks.stats.total"), value: "\(taskStore.stats.total)")
                StatTile(label: String(localized: "tasks.stats.pending"), value: "\(taskStore.stats.pending)")
                StatTile(label: String(localized: "tasks.stats.overdue"), value: "\(taskStore.stats.overdue)",
                         color: taskStore.stats.overdue > 0 ? .red : .secondary)
            }
            HStack {
                StatTile(label: String(localized: "tasks.stats.completed"), value: "\(taskStore.stats.completed)")
                StatTile(label: String(localized: "tasks.stats.rate"), value: String(format: "%.0f%%", taskStore.stats.completionRate * 100))
                StatTile(label: String(localized: "tasks.stats.duetoday"), value: "\(taskStore.stats.dueToday)",
                         color: taskStore.stats.dueToday > 0 ? .orange : .secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Task Row

private struct TaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(task.isCompleted ? .green : .secondary)
                    .font(.title3)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 2) {
                    Text(task.title)
                        .strikethrough(task.isCompleted)
                        .foregroundStyle(task.isCompleted ? .secondary : .primary)

                    HStack(spacing: 6) {
                        Image(systemName: task.priority.systemImage)
                            .font(.caption2)
                            .foregroundStyle(priorityColor)

                        if let dueDate = task.dueDate {
                            Text(dueDate.formatted(.dateTime.day().month()))
                                .font(.caption)
                                .foregroundStyle(task.isOverdue ? .red : .secondary)
                        }

                        if let module = task.linkedModule {
                            Image(systemName: module.systemImage)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Spacer()

                if task.isOverdue {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.red)
                        .font(.caption)
                        .accessibilityLabel(String(localized: "tasks.overdue"))
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(String(localized: "tasks.row.hint"))
    }

    private var priorityColor: Color {
        switch task.priority {
        case .high: .red
        case .medium: .orange
        case .low: .green
        }
    }

    private var accessibilityLabel: String {
        var parts = [task.title, task.priority.label]
        if task.isCompleted { parts.append(String(localized: "tasks.completed")) }
        if task.isOverdue { parts.append(String(localized: "tasks.overdue")) }
        if let dueDate = task.dueDate {
            parts.append(String(localized: "tasks.due \(dueDate.formatted(.dateTime.day().month()))"))
        }
        return parts.joined(separator: ", ")
    }
}

// MARK: - New Task Sheet

private struct NewTaskSheet: View {
    @Environment(TaskStore.self) private var taskStore
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var description = ""
    @State private var priority: TaskPriority = .medium
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    @State private var linkedModule: TaskLinkedModule = .none

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "tasks.new.details")) {
                    TextField(String(localized: "tasks.new.title.placeholder"), text: $title)
                    TextField(String(localized: "tasks.new.description.placeholder"), text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section(String(localized: "tasks.new.options")) {
                    Picker(String(localized: "tasks.new.priority"), selection: $priority) {
                        ForEach(TaskPriority.allCases, id: \.self) { p in
                            Text(p.label).tag(p)
                        }
                    }

                    Toggle(String(localized: "tasks.new.duedate"), isOn: $hasDueDate)

                    if hasDueDate {
                        DatePicker(String(localized: "tasks.new.date"), selection: $dueDate, displayedComponents: .date)
                    }

                    Picker(String(localized: "tasks.new.module"), selection: $linkedModule) {
                        ForEach(TaskLinkedModule.allCases, id: \.self) { m in
                            Label(m.label, systemImage: m.systemImage).tag(m)
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "tasks.new.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "tasks.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "tasks.save")) {
                        taskStore.createTask(
                            title: title,
                            description: description,
                            priority: priority,
                            dueDate: hasDueDate ? dueDate : nil,
                            linkedModule: linkedModule == .none ? nil : linkedModule
                        )
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - Edit Task Sheet

private struct EditTaskSheet: View {
    @Environment(TaskStore.self) private var taskStore
    @Environment(\.dismiss) private var dismiss

    let task: TaskItem
    @State private var title: String
    @State private var description: String
    @State private var priority: TaskPriority
    @State private var dueDate: Date
    @State private var hasDueDate: Bool
    @State private var linkedModule: TaskLinkedModule

    init(task: TaskItem) {
        self.task = task
        _title = State(initialValue: task.title)
        _description = State(initialValue: task.description)
        _priority = State(initialValue: task.priority)
        _dueDate = State(initialValue: task.dueDate ?? Date())
        _hasDueDate = State(initialValue: task.dueDate != nil)
        _linkedModule = State(initialValue: task.linkedModule ?? .none)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "tasks.edit.details")) {
                    TextField(String(localized: "tasks.new.title.placeholder"), text: $title)
                    TextField(String(localized: "tasks.new.description.placeholder"), text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section(String(localized: "tasks.new.options")) {
                    Picker(String(localized: "tasks.new.priority"), selection: $priority) {
                        ForEach(TaskPriority.allCases, id: \.self) { p in
                            Text(p.label).tag(p)
                        }
                    }

                    Toggle(String(localized: "tasks.new.duedate"), isOn: $hasDueDate)

                    if hasDueDate {
                        DatePicker(String(localized: "tasks.new.date"), selection: $dueDate, displayedComponents: .date)
                    }

                    Picker(String(localized: "tasks.new.module"), selection: $linkedModule) {
                        ForEach(TaskLinkedModule.allCases, id: \.self) { m in
                            Label(m.label, systemImage: m.systemImage).tag(m)
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "tasks.edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "tasks.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "tasks.save")) {
                        taskStore.updateTask(
                            task,
                            title: title,
                            description: description,
                            priority: priority,
                            dueDate: hasDueDate ? dueDate : nil,
                            linkedModule: linkedModule == .none ? nil : linkedModule
                        )
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
