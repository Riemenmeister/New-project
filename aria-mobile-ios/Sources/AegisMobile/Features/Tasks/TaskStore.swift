import Foundation
import Observation

@MainActor
@Observable
public final class TaskStore {
    public private(set) var items: [TaskItem] = []
    public private(set) var sortOption: TaskSortOption = .created
    public var searchText: String = ""
    public var filterCompleted: Bool? = nil

    private let storageKey = "aegis_task_items_v1"
    private let sortKey = "aegis_task_sort_v1"

    public init() {
        items = PersistenceHelper.loadOrDefault([TaskItem].self, forKey: storageKey, defaultValue: [])
        sortOption = PersistenceHelper.loadOrDefault(TaskSortOption.self, forKey: sortKey, defaultValue: .created)
    }

    // MARK: - Computed

    public var pendingItems: [TaskItem] {
        sortedItems.filter { !$0.isCompleted }
    }

    public var completedItems: [TaskItem] {
        sortedItems.filter(\.isCompleted)
    }

    public var overdueItems: [TaskItem] {
        sortedItems.filter(\.isOverdue)
    }

    public var dueTodayItems: [TaskItem] {
        sortedItems.filter(\.isDueToday)
    }

    public var filteredItems: [TaskItem] {
        var result = sortedItems

        if let filterCompleted {
            result = result.filter { $0.isCompleted == filterCompleted }
        }

        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter {
                $0.title.lowercased().contains(query) ||
                $0.description.lowercased().contains(query)
            }
        }

        return result
    }

    public var stats: TaskStats {
        let total = items.count
        let completed = items.filter(\.isCompleted).count
        let pending = total - completed
        let overdue = items.filter(\.isOverdue).count
        let dueToday = items.filter(\.isDueToday).count
        let rate = total > 0 ? Double(completed) / Double(total) : 0
        return TaskStats(total: total, completed: completed, pending: pending, overdue: overdue, dueToday: dueToday, completionRate: rate)
    }

    public var isPersisted: Bool {
        PersistenceHelper.exists(forKey: storageKey)
    }

    // MARK: - CRUD

    public func createTask(
        title: String,
        description: String = "",
        priority: TaskPriority = .medium,
        dueDate: Date? = nil,
        tags: [String] = [],
        linkedModule: TaskLinkedModule? = nil
    ) {
        let task = TaskItem(
            title: title,
            description: description,
            priority: priority,
            dueDate: dueDate,
            tags: tags,
            linkedModule: linkedModule
        )
        items.append(task)
        save()
    }

    public func updateTask(_ task: TaskItem, title: String? = nil, description: String? = nil, priority: TaskPriority? = nil, dueDate: Date?? = nil, linkedModule: TaskLinkedModule? = nil) {
        guard let index = items.firstIndex(where: { $0.id == task.id }) else { return }
        var updated = task
        if let title { updated.title = title }
        if let description { updated.description = description }
        if let priority { updated.priority = priority }
        if let dueDate { updated.dueDate = dueDate }
        if linkedModule != nil { updated.linkedModule = linkedModule }
        items[index] = updated
        save()
    }

    public func completeTask(_ task: TaskItem) {
        guard let index = items.firstIndex(where: { $0.id == task.id }) else { return }
        items[index].isCompleted = true
        items[index].completedAt = Date()
        save()
    }

    public func uncompleteTask(_ task: TaskItem) {
        guard let index = items.firstIndex(where: { $0.id == task.id }) else { return }
        items[index].isCompleted = false
        items[index].completedAt = nil
        save()
    }

    public func toggleComplete(_ task: TaskItem) {
        if task.isCompleted {
            uncompleteTask(task)
        } else {
            completeTask(task)
        }
    }

    public func deleteTask(_ task: TaskItem) {
        items.removeAll { $0.id == task.id }
        save()
    }

    public func deleteCompleted() {
        items.removeAll(\.isCompleted)
        save()
    }

    public func deleteAll() {
        items.removeAll()
        save()
    }

    // MARK: - Sorting

    public func setSortOption(_ option: TaskSortOption) {
        sortOption = option
        PersistenceHelper.save(sortOption, forKey: sortKey)
    }

    // MARK: - Helpers

    public func task(withId id: UUID) -> TaskItem? {
        items.first { $0.id == id }
    }

    public func tasks(forTag tag: String) -> [TaskItem] {
        items.filter { $0.tags.contains(tag) }
    }

    public func tasks(forModule module: TaskLinkedModule) -> [TaskItem] {
        items.filter { $0.linkedModule == module }
    }

    // MARK: - Private

    private var sortedItems: [TaskItem] {
        switch sortOption {
        case .created:
            items.sorted { $0.createdAt > $1.createdAt }
        case .dueDate:
            items.sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
        case .priority:
            items.sorted { $0.priority.sortWeight < $1.priority.sortWeight }
        case .title:
            items.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }

    private func save() {
        PersistenceHelper.saveAsync(items, forKey: storageKey)
    }
}
