import XCTest
@testable import AegisMobile

final class TaskTests: XCTestCase {

    // MARK: - TaskItem

    func testTaskItemCreation() {
        let task = TaskItem(title: "Test Task")
        XCTAssertEqual(task.title, "Test Task")
        XCTAssertFalse(task.isCompleted)
        XCTAssertEqual(task.priority, .medium)
        XCTAssertNil(task.dueDate)
        XCTAssertNil(task.completedAt)
        XCTAssertNil(task.linkedModule)
        XCTAssertTrue(task.tags.isEmpty)
    }

    func testTaskItemWithAllFields() {
        let due = Date()
        let task = TaskItem(
            title: "Full Task",
            description: "Description",
            isCompleted: true,
            priority: .high,
            dueDate: due,
            tags: ["tag1"],
            linkedModule: .chat,
            createdAt: Date(),
            completedAt: Date()
        )
        XCTAssertEqual(task.title, "Full Task")
        XCTAssertEqual(task.description, "Description")
        XCTAssertTrue(task.isCompleted)
        XCTAssertEqual(task.priority, .high)
        XCTAssertNotNil(task.dueDate)
        XCTAssertEqual(task.tags, ["tag1"])
        XCTAssertEqual(task.linkedModule, .chat)
        XCTAssertNotNil(task.completedAt)
    }

    func testTaskItemIsOverdue() {
        let past = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let task = TaskItem(title: "Overdue", dueDate: past)
        XCTAssertTrue(task.isOverdue)
    }

    func testTaskItemIsNotOverdueWhenCompleted() {
        let past = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let task = TaskItem(title: "Done", isCompleted: true, dueDate: past)
        XCTAssertFalse(task.isOverdue)
    }

    func testTaskItemIsNotOverdueWithoutDueDate() {
        let task = TaskItem(title: "No Due")
        XCTAssertFalse(task.isOverdue)
    }

    func testTaskItemIsDueToday() {
        let task = TaskItem(title: "Today", dueDate: Date())
        XCTAssertTrue(task.isDueToday)
    }

    func testTaskItemIsNotDueTodayWithoutDate() {
        let task = TaskItem(title: "No Date")
        XCTAssertFalse(task.isDueToday)
    }

    func testTaskItemIsDueSoon() {
        let twoDays = Calendar.current.date(byAdding: .day, value: 2, to: Date())!
        let task = TaskItem(title: "Soon", dueDate: twoDays)
        XCTAssertTrue(task.isDueSoon)
    }

    func testTaskItemIsNotDueSoonWhenFar() {
        let tenDays = Calendar.current.date(byAdding: .day, value: 10, to: Date())!
        let task = TaskItem(title: "Far", dueDate: tenDays)
        XCTAssertFalse(task.isDueSoon)
    }

    // MARK: - TaskItem Codable

    func testTaskItemCodableRoundtrip() throws {
        let task = TaskItem(
            title: "Codable Task",
            description: "Desc",
            priority: .high,
            dueDate: Date(),
            tags: ["a", "b"],
            linkedModule: .core
        )
        let data = try JSONEncoder().encode(task)
        let decoded = try JSONDecoder().decode(TaskItem.self, from: data)
        XCTAssertEqual(task.id, decoded.id)
        XCTAssertEqual(task.title, decoded.title)
        XCTAssertEqual(task.description, decoded.description)
        XCTAssertEqual(task.priority, decoded.priority)
        XCTAssertEqual(task.tags, decoded.tags)
        XCTAssertEqual(task.linkedModule, decoded.linkedModule)
    }

    // MARK: - TaskPriority

    func testTaskPriorityLabels() {
        XCTAssertEqual(TaskPriority.low.label, "Niedrig")
        XCTAssertEqual(TaskPriority.medium.label, "Mittel")
        XCTAssertEqual(TaskPriority.high.label, "Hoch")
    }

    func testTaskPrioritySortWeight() {
        XCTAssertEqual(TaskPriority.high.sortWeight, 0)
        XCTAssertEqual(TaskPriority.medium.sortWeight, 1)
        XCTAssertEqual(TaskPriority.low.sortWeight, 2)
    }

    func testTaskPriorityAllCases() {
        XCTAssertEqual(TaskPriority.allCases.count, 3)
    }

    // MARK: - TaskLinkedModule

    func testTaskLinkedModuleLabels() {
        XCTAssertEqual(TaskLinkedModule.importData.label, "Import")
        XCTAssertEqual(TaskLinkedModule.chat.label, "Chat")
        XCTAssertEqual(TaskLinkedModule.none.label, "Kein Modul")
    }

    func testTaskLinkedModuleAllCases() {
        XCTAssertEqual(TaskLinkedModule.allCases.count, 8)
    }

    // MARK: - TaskSortOption

    func testTaskSortOptionAllCases() {
        XCTAssertEqual(TaskSortOption.allCases.count, 4)
    }

    // MARK: - TaskStats

    func testTaskStats() {
        let stats = TaskStats(
            total: 10,
            completed: 6,
            pending: 4,
            overdue: 2,
            dueToday: 1,
            completionRate: 0.6
        )
        XCTAssertEqual(stats.total, 10)
        XCTAssertEqual(stats.completed, 6)
        XCTAssertEqual(stats.pending, 4)
        XCTAssertEqual(stats.overdue, 2)
        XCTAssertEqual(stats.dueToday, 1)
        XCTAssertEqual(stats.completionRate, 0.6, accuracy: 0.01)
    }

    // MARK: - TaskStore

    func testTaskStoreCreate() {
        let store = TaskStore()
        store.createTask(title: "New Task", priority: .high)
        XCTAssertEqual(store.items.count, 1)
        XCTAssertEqual(store.items.first?.title, "New Task")
        XCTAssertEqual(store.items.first?.priority, .high)
    }

    func testTaskStoreComplete() {
        let store = TaskStore()
        store.createTask(title: "Complete Me")
        let task = store.items.first!
        store.completeTask(task)
        XCTAssertTrue(store.items.first!.isCompleted)
        XCTAssertNotNil(store.items.first!.completedAt)
    }

    func testTaskStoreUncomplete() {
        let store = TaskStore()
        store.createTask(title: "Toggle Me")
        let task = store.items.first!
        store.completeTask(task)
        store.uncompleteTask(store.items.first!)
        XCTAssertFalse(store.items.first!.isCompleted)
        XCTAssertNil(store.items.first!.completedAt)
    }

    func testTaskStoreToggleComplete() {
        let store = TaskStore()
        store.createTask(title: "Toggle")
        let task = store.items.first!
        store.toggleComplete(task)
        XCTAssertTrue(store.items.first!.isCompleted)
        store.toggleComplete(store.items.first!)
        XCTAssertFalse(store.items.first!.isCompleted)
    }

    func testTaskStoreDelete() {
        let store = TaskStore()
        store.createTask(title: "Delete Me")
        XCTAssertEqual(store.items.count, 1)
        store.deleteTask(store.items.first!)
        XCTAssertEqual(store.items.count, 0)
    }

    func testTaskStoreDeleteCompleted() {
        let store = TaskStore()
        store.createTask(title: "Done 1")
        store.createTask(title: "Done 2")
        store.createTask(title: "Pending")
        store.completeTask(store.items[0])
        store.completeTask(store.items[1])
        store.deleteCompleted()
        XCTAssertEqual(store.items.count, 1)
        XCTAssertEqual(store.items.first?.title, "Pending")
    }

    func testTaskStoreDeleteAll() {
        let store = TaskStore()
        store.createTask(title: "A")
        store.createTask(title: "B")
        store.deleteAll()
        XCTAssertEqual(store.items.count, 0)
    }

    func testTaskStoreUpdate() {
        let store = TaskStore()
        store.createTask(title: "Old")
        let task = store.items.first!
        store.updateTask(task, title: "New", priority: .high)
        XCTAssertEqual(store.items.first?.title, "New")
        XCTAssertEqual(store.items.first?.priority, .high)
    }

    func testTaskStoreSortByCreated() {
        let store = TaskStore()
        store.setSortOption(.created)
        XCTAssertEqual(store.sortOption, .created)
    }

    func testTaskStoreSortByPriority() {
        let store = TaskStore()
        store.setSortOption(.priority)
        store.createTask(title: "Low", priority: .low)
        store.createTask(title: "High", priority: .high)
        store.createTask(title: "Med", priority: .medium)
        XCTAssertEqual(store.pendingItems.first?.title, "High")
        XCTAssertEqual(store.pendingItems.last?.title, "Low")
    }

    func testTaskStoreFilterCompleted() {
        let store = TaskStore()
        store.createTask(title: "A")
        store.createTask(title: "B")
        store.completeTask(store.items[0])
        store.filterCompleted = true
        XCTAssertEqual(store.filteredItems.count, 1)
        XCTAssertEqual(store.filteredItems.first?.title, "A")
        store.filterCompleted = false
        XCTAssertEqual(store.filteredItems.count, 1)
        XCTAssertEqual(store.filteredItems.first?.title, "B")
    }

    func testTaskStoreSearch() {
        let store = TaskStore()
        store.createTask(title: "Buy groceries")
        store.createTask(title: "Call dentist")
        store.createTask(title: "Buy flowers")
        store.searchText = "buy"
        XCTAssertEqual(store.filteredItems.count, 2)
    }

    func testTaskStoreStats() {
        let store = TaskStore()
        store.createTask(title: "A")
        store.createTask(title: "B")
        store.createTask(title: "C")
        store.completeTask(store.items[0])
        let stats = store.stats
        XCTAssertEqual(stats.total, 3)
        XCTAssertEqual(stats.completed, 1)
        XCTAssertEqual(stats.pending, 2)
        XCTAssertEqual(stats.completionRate, 1.0 / 3.0, accuracy: 0.01)
    }

    func testTaskStoreTasksForTag() {
        let store = TaskStore()
        store.createTask(title: "Tagged", tags: ["important"])
        store.createTask(title: "Not tagged")
        XCTAssertEqual(store.tasks(forTag: "important").count, 1)
        XCTAssertEqual(store.tasks(forTag: "important").first?.title, "Tagged")
    }

    func testTaskStoreTasksForModule() {
        let store = TaskStore()
        store.createTask(title: "Chat task", linkedModule: .chat)
        store.createTask(title: "Import task", linkedModule: .importData)
        XCTAssertEqual(store.tasks(forModule: .chat).count, 1)
        XCTAssertEqual(store.tasks(forModule: .chat).first?.title, "Chat task")
    }

    func testTaskStoreTaskWithId() {
        let store = TaskStore()
        store.createTask(title: "Find me")
        let id = store.items.first!.id
        XCTAssertNotNil(store.task(withId: id))
        XCTAssertEqual(store.task(withId: id)?.title, "Find me")
    }

    func testTaskStoreIsPersisted() {
        let store = TaskStore()
        store.createTask(title: "Persist")
        XCTAssertTrue(store.isPersisted)
    }

    // MARK: - Edge Cases

    func testTaskItemEmptyTitle() {
        let task = TaskItem(title: "")
        XCTAssertTrue(task.title.isEmpty)
    }

    func testTaskItemLongTitle() {
        let longTitle = String(repeating: "A", count: 1000)
        let task = TaskItem(title: longTitle)
        XCTAssertEqual(task.title.count, 1000)
    }

    func testTaskStoreEmptyStats() {
        let store = TaskStore()
        let stats = store.stats
        XCTAssertEqual(stats.total, 0)
        XCTAssertEqual(stats.completionRate, 0)
    }

    func testTaskStoreSortByDueDate() {
        let store = TaskStore()
        let soon = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
        let later = Calendar.current.date(byAdding: .day, value: 5, to: Date())!
        store.createTask(title: "Later", dueDate: later)
        store.createTask(title: "Soon", dueDate: soon)
        store.setSortOption(.dueDate)
        XCTAssertEqual(store.pendingItems.first?.title, "Soon")
        XCTAssertEqual(store.pendingItems.last?.title, "Later")
    }

    func testTaskStoreSortByTitle() {
        let store = TaskStore()
        store.createTask(title: "Zebra")
        store.createTask(title: "Apple")
        store.createTask(title: "Mango")
        store.setSortOption(.title)
        XCTAssertEqual(store.pendingItems[0].title, "Apple")
        XCTAssertEqual(store.pendingItems[1].title, "Mango")
        XCTAssertEqual(store.pendingItems[2].title, "Zebra")
    }
}
