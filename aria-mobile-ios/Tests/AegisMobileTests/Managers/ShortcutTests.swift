import XCTest
@testable import AegisMobile

@MainActor
final class ShortcutTests: XCTestCase {

    // MARK: - ShortcutManager

    func testShortcutManagerInitialization() {
        let manager = ShortcutManager()
        XCTAssertFalse(manager.shortcuts.isEmpty)
        XCTAssertEqual(manager.shortcuts.count, 8)
    }

    func testDefaultShortcutsCount() {
        let manager = ShortcutManager()
        XCTAssertEqual(manager.shortcuts.count, 8)
    }

    func testQuickActionsCount() {
        let manager = ShortcutManager()
        XCTAssertEqual(manager.quickActions.count, 4)
    }

    func testToggleShortcut() {
        let manager = ShortcutManager()
        let shortcut = manager.shortcuts.first!
        let initial = shortcut.isEnabled
        manager.toggleShortcut(shortcut)
        let updated = manager.shortcuts.first(where: { $0.id == shortcut.id })
        XCTAssertEqual(updated?.isEnabled, !initial)
    }

    func testEnableAllShortcuts() {
        let manager = ShortcutManager()
        manager.enableAllShortcuts()
        XCTAssertEqual(manager.enabledCount, manager.shortcuts.count)
    }

    func testDisableAllShortcuts() {
        let manager = ShortcutManager()
        manager.disableAllShortcuts()
        XCTAssertEqual(manager.enabledCount, 0)
    }

    func testExecuteDashboardShortcut() {
        let manager = ShortcutManager()
        let shortcut = manager.shortcuts.first(where: { $0.id == "open_dashboard" })!
        let result = manager.executeShortcut(shortcut)
        if case .navigateTo(let dest) = result {
            XCTAssertEqual(dest, .dashboard)
        } else {
            XCTFail("Expected navigateTo result")
        }
    }

    func testExecuteExportShortcut() {
        let manager = ShortcutManager()
        let shortcut = manager.shortcuts.first(where: { $0.id == "export_data" })!
        let result = manager.executeShortcut(shortcut, parameters: ["format": "JSON"])
        if case .performAction(let action) = result {
            if case .export(let format) = action {
                XCTAssertEqual(format, "JSON")
            } else {
                XCTFail("Expected export action")
            }
        } else {
            XCTFail("Expected performAction result")
        }
    }

    func testExecuteSearchShortcut() {
        let manager = ShortcutManager()
        let shortcut = manager.shortcuts.first(where: { $0.id == "search_data" })!
        let result = manager.executeShortcut(shortcut, parameters: ["query": "test"])
        if case .performAction(let action) = result {
            if case .search(let query) = action {
                XCTAssertEqual(query, "test")
            } else {
                XCTFail("Expected search action")
            }
        } else {
            XCTFail("Expected performAction result")
        }
    }

    func testShortcutHistory() {
        let manager = ShortcutManager()
        manager.clearHistory()
        let shortcut = manager.shortcuts.first!
        manager.executeShortcut(shortcut)
        XCTAssertEqual(manager.shortcutHistory.count, 1)
        XCTAssertEqual(manager.shortcutHistory.first?.shortcutId, shortcut.id)
    }

    func testClearHistory() {
        let manager = ShortcutManager()
        manager.clearHistory()
        XCTAssertTrue(manager.shortcutHistory.isEmpty)
    }

    func testShortcutsForCategory() {
        let manager = ShortcutManager()
        let navShortcuts = manager.shortcuts(for: .navigation)
        XCTAssertFalse(navShortcuts.isEmpty)
        let actionShortcuts = manager.shortcuts(for: .action)
        XCTAssertFalse(actionShortcuts.isEmpty)
    }

    func testRecentShortcuts() {
        let manager = ShortcutManager()
        manager.clearHistory()
        let shortcut = manager.shortcuts.first!
        manager.executeShortcut(shortcut)
        let recent = manager.recentShortcuts(limit: 5)
        XCTAssertFalse(recent.isEmpty)
    }

    func testEnabledCount() {
        let manager = ShortcutManager()
        manager.enableAllShortcuts()
        XCTAssertEqual(manager.enabledCount, manager.shortcuts.count)
        XCTAssertEqual(manager.disabledCount, 0)
    }

    // MARK: - AppShortcut

    func testAppShortcutProperties() {
        let param = ShortcutParameter(name: "format", type: .string, options: ["CSV", "JSON"])
        let shortcut = AppShortcut(
            id: "test",
            name: "Test",
            description: "Desc",
            icon: "star",
            category: .action,
            parameters: [param],
            isEnabled: true
        )
        XCTAssertEqual(shortcut.id, "test")
        XCTAssertEqual(shortcut.name, "Test")
        XCTAssertEqual(shortcut.icon, "star")
        XCTAssertEqual(shortcut.category, .action)
        XCTAssertTrue(shortcut.isEnabled)
        XCTAssertEqual(shortcut.parameters.count, 1)
    }

    // MARK: - ShortcutCategory

    func testShortcutCategoryRawValues() {
        XCTAssertEqual(ShortcutCategory.navigation.rawValue, "navigation")
        XCTAssertEqual(ShortcutCategory.action.rawValue, "action")
        XCTAssertEqual(ShortcutCategory.information.rawValue, "information")
    }

    func testShortcutCategoryLabels() {
        XCTAssertFalse(ShortcutCategory.navigation.label.isEmpty)
        XCTAssertFalse(ShortcutCategory.action.label.isEmpty)
        XCTAssertFalse(ShortcutCategory.information.label.isEmpty)
    }

    func testShortcutCategoryIcons() {
        XCTAssertFalse(ShortcutCategory.navigation.icon.isEmpty)
        XCTAssertFalse(ShortcutCategory.action.icon.isEmpty)
        XCTAssertFalse(ShortcutCategory.information.icon.isEmpty)
    }

    func testShortcutCategoryAllCases() {
        XCTAssertEqual(ShortcutCategory.allCases.count, 3)
    }

    // MARK: - ShortcutParameter

    func testShortcutParameterProperties() {
        let param = ShortcutParameter(name: "query", type: .string, options: ["a", "b"])
        XCTAssertEqual(param.name, "query")
        XCTAssertEqual(param.type, .string)
        XCTAssertEqual(param.options.count, 2)
    }

    func testShortcutParameterTypeRawValues() {
        XCTAssertEqual(ShortcutParameterType.string.rawValue, "string")
        XCTAssertEqual(ShortcutParameterType.number.rawValue, "number")
        XCTAssertEqual(ShortcutParameterType.boolean.rawValue, "boolean")
    }

    func testShortcutParameterTypeLabels() {
        XCTAssertFalse(ShortcutParameterType.string.label.isEmpty)
        XCTAssertFalse(ShortcutParameterType.number.label.isEmpty)
        XCTAssertFalse(ShortcutParameterType.boolean.label.isEmpty)
    }

    func testShortcutParameterTypeAllCases() {
        XCTAssertEqual(ShortcutParameterType.allCases.count, 3)
    }

    // MARK: - QuickAction

    func testQuickActionProperties() {
        let action = QuickAction(id: "qa1", name: "Test", icon: "star", shortcutId: "test", parameters: ["key": "value"])
        XCTAssertEqual(action.id, "qa1")
        XCTAssertEqual(action.name, "Test")
        XCTAssertEqual(action.shortcutId, "test")
        XCTAssertEqual(action.parameters["key"], "value")
    }

    // MARK: - ShortcutResult

    func testShortcutResultNavigation() {
        let result = ShortcutResult.navigateTo(.dashboard)
        if case .navigateTo(let dest) = result {
            XCTAssertEqual(dest, .dashboard)
        } else {
            XCTFail("Expected navigateTo")
        }
    }

    func testShortcutResultAction() {
        let result = ShortcutResult.performAction(.export(format: "CSV"))
        if case .performAction(let action) = result {
            if case .export(let format) = action {
                XCTAssertEqual(format, "CSV")
            } else {
                XCTFail("Expected export")
            }
        } else {
            XCTFail("Expected performAction")
        }
    }

    func testShortcutResultFailure() {
        let result = ShortcutResult.failure("Error")
        if case .failure(let msg) = result {
            XCTAssertEqual(msg, "Error")
        } else {
            XCTFail("Expected failure")
        }
    }

    func testShortcutDestinationRawValues() {
        XCTAssertEqual(ShortcutResult.ShortcutDestination.dashboard.rawValue, "dashboard")
        XCTAssertEqual(ShortcutResult.ShortcutDestination.imports.rawValue, "imports")
        XCTAssertEqual(ShortcutResult.ShortcutDestination.core.rawValue, "core")
        XCTAssertEqual(ShortcutResult.ShortcutDestination.chat.rawValue, "chat")
        XCTAssertEqual(ShortcutResult.ShortcutDestination.privacy.rawValue, "privacy")
        XCTAssertEqual(ShortcutResult.ShortcutDestination.analytics.rawValue, "analytics")
    }

    // MARK: - ShortcutHistoryEntry

    func testShortcutHistoryEntryProperties() {
        let entry = ShortcutHistoryEntry(
            shortcutId: "test",
            shortcutName: "Test",
            parameters: ["key": "value"],
            executedAt: Date()
        )
        XCTAssertEqual(entry.shortcutId, "test")
        XCTAssertEqual(entry.shortcutName, "Test")
        XCTAssertEqual(entry.parameters["key"], "value")
    }

    func testShortcutHistoryEntryCodable() throws {
        let entry = ShortcutHistoryEntry(shortcutId: "test", shortcutName: "Test", parameters: [:], executedAt: Date())
        let data = try JSONEncoder().encode(entry)
        let decoded = try JSONDecoder().decode(ShortcutHistoryEntry.self, from: data)
        XCTAssertEqual(decoded.shortcutId, entry.shortcutId)
    }
}
