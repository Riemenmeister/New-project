import XCTest
@testable import AegisMobile

@MainActor
final class InteractiveWidgetTests: XCTestCase {

    // MARK: - WidgetManager

    func testWidgetManagerInitialization() {
        let manager = WidgetManager()
        XCTAssertFalse(manager.widgetConfigs.isEmpty)
        XCTAssertFalse(manager.widgetActions.isEmpty)
    }

    func testDefaultConfigsCount() {
        let manager = WidgetManager()
        XCTAssertEqual(manager.widgetConfigs.count, 5)
    }

    func testDefaultActionsCount() {
        let manager = WidgetManager()
        XCTAssertEqual(manager.widgetActions.count, 7)
    }

    func testToggleWidget() {
        let manager = WidgetManager()
        let config = manager.widgetConfigs.first!
        let initial = config.isEnabled
        manager.toggleWidget(config)
        let updated = manager.widgetConfigs.first(where: { $0.id == config.id })
        XCTAssertEqual(updated?.isEnabled, !initial)
    }

    func testEnabledWidgetCount() {
        let manager = WidgetManager()
        XCTAssertEqual(manager.enabledWidgetCount, manager.widgetConfigs.filter(\.isEnabled).count)
    }

    func testExecuteAction() {
        let manager = WidgetManager()
        let action = manager.widgetActions.first!
        let result = manager.executeAction(action)
        if case .navigateTo(let dest) = result {
            XCTAssertNotNil(dest)
        } else {
            XCTFail("Expected navigateTo result")
        }
    }

    func testExecuteDeepLink() {
        let manager = WidgetManager()
        let url = URL(string: "aegismobile://dashboard")!
        let result = manager.executeDeepLink(url)
        if case .navigateTo(let dest) = result {
            XCTAssertEqual(dest, .dashboard)
        } else {
            XCTFail("Expected navigateTo for dashboard")
        }
    }

    func testExecuteDeepLinkUnknown() {
        let manager = WidgetManager()
        let url = URL(string: "aegismobile://unknown")!
        let result = manager.executeDeepLink(url)
        if case .failure(let msg) = result {
            XCTAssertFalse(msg.isEmpty)
        } else {
            XCTFail("Expected failure for unknown route")
        }
    }

    func testWidgetHistory() {
        let manager = WidgetManager()
        manager.clearHistory()
        let action = manager.widgetActions.first!
        _ = manager.executeAction(action)
        XCTAssertEqual(manager.widgetHistory.count, 1)
    }

    func testClearHistory() {
        let manager = WidgetManager()
        manager.clearHistory()
        XCTAssertTrue(manager.widgetHistory.isEmpty)
    }

    func testStartLiveActivity() {
        let manager = WidgetManager()
        manager.startLiveActivity(type: .export, title: "Export", subtitle: "Starting...")
        XCTAssertEqual(manager.liveActivities.count, 1)
        XCTAssertTrue(manager.liveActivities.first?.isActive ?? false)
    }

    func testEndLiveActivity() {
        let manager = WidgetManager()
        manager.startLiveActivity(type: .training, title: "Training", subtitle: "Running...")
        let id = manager.liveActivities.first!.id
        manager.endLiveActivity(id: id)
        XCTAssertFalse(manager.liveActivities.first?.isActive ?? true)
    }

    func testRemoveLiveActivity() {
        let manager = WidgetManager()
        manager.startLiveActivity(type: .analysis, title: "Analysis", subtitle: "Done")
        let id = manager.liveActivities.first!.id
        manager.removeLiveActivity(id: id)
        XCTAssertTrue(manager.liveActivities.isEmpty)
    }

    func testActiveLiveActivityCount() {
        let manager = WidgetManager()
        manager.startLiveActivity(type: .export, title: "Test", subtitle: "Sub")
        XCTAssertEqual(manager.activeLiveActivityCount, 1)
    }

    func testActionsForDestination() {
        let manager = WidgetManager()
        let dashboardActions = manager.actions(for: .dashboard)
        XCTAssertFalse(dashboardActions.isEmpty)
    }

    // MARK: - WidgetConfig

    func testWidgetConfigProperties() {
        let config = WidgetConfig(id: "w1", name: "Test", description: "Desc", icon: "star", family: .systemSmall, isEnabled: true)
        XCTAssertEqual(config.id, "w1")
        XCTAssertEqual(config.name, "Test")
        XCTAssertEqual(config.family, .systemSmall)
        XCTAssertTrue(config.isEnabled)
    }

    func testWidgetConfigCodable() throws {
        let config = WidgetConfig(id: "w1", name: "Test", description: "Desc", icon: "star", family: .systemMedium, isEnabled: false)
        let data = try JSONEncoder().encode(config)
        let decoded = try JSONDecoder().decode(WidgetConfig.self, from: data)
        XCTAssertEqual(decoded.family, .systemMedium)
    }

    // MARK: - WidgetFamily

    func testWidgetFamilyRawValues() {
        XCTAssertEqual(WidgetFamily.systemSmall.rawValue, "systemSmall")
        XCTAssertEqual(WidgetFamily.systemMedium.rawValue, "systemMedium")
        XCTAssertEqual(WidgetFamily.systemLarge.rawValue, "systemLarge")
    }

    func testWidgetFamilyLabels() {
        XCTAssertFalse(WidgetFamily.systemSmall.label.isEmpty)
        XCTAssertFalse(WidgetFamily.systemMedium.label.isEmpty)
        XCTAssertFalse(WidgetFamily.systemLarge.label.isEmpty)
    }

    func testWidgetFamilyAllCases() {
        XCTAssertEqual(WidgetFamily.allCases.count, 3)
    }

    // MARK: - WidgetAction

    func testWidgetActionProperties() {
        let action = WidgetAction(id: "a1", name: "Test", icon: "star", destination: .dashboard, shortcutId: "test")
        XCTAssertEqual(action.id, "a1")
        XCTAssertEqual(action.name, "Test")
        XCTAssertEqual(action.destination, .dashboard)
        XCTAssertEqual(action.shortcutId, "test")
    }

    func testWidgetActionCodable() throws {
        let action = WidgetAction(id: "a1", name: "Test", icon: "star", destination: .chat, shortcutId: "test")
        let data = try JSONEncoder().encode(action)
        let decoded = try JSONDecoder().decode(WidgetAction.self, from: data)
        XCTAssertEqual(decoded.destination, .chat)
    }

    // MARK: - WidgetActionResult

    func testWidgetActionResultNavigate() {
        let result = WidgetActionResult.navigateTo(.dashboard)
        if case .navigateTo(let dest) = result {
            XCTAssertEqual(dest, .dashboard)
        } else {
            XCTFail("Expected navigateTo")
        }
    }

    func testWidgetActionResultFailure() {
        let result = WidgetActionResult.failure("Error")
        if case .failure(let msg) = result {
            XCTAssertEqual(msg, "Error")
        } else {
            XCTFail("Expected failure")
        }
    }

    func testWidgetDestinationRawValues() {
        XCTAssertEqual(WidgetActionResult.WidgetDestination.dashboard.rawValue, "dashboard")
        XCTAssertEqual(WidgetActionResult.WidgetDestination.imports.rawValue, "imports")
        XCTAssertEqual(WidgetActionResult.WidgetDestination.core.rawValue, "core")
        XCTAssertEqual(WidgetActionResult.WidgetDestination.chat.rawValue, "chat")
        XCTAssertEqual(WidgetActionResult.WidgetDestination.privacy.rawValue, "privacy")
        XCTAssertEqual(WidgetActionResult.WidgetDestination.analytics.rawValue, "analytics")
        XCTAssertEqual(WidgetActionResult.WidgetDestination.search.rawValue, "search")
    }

    // MARK: - WidgetInteractionEntry

    func testWidgetInteractionEntryProperties() {
        let entry = WidgetInteractionEntry(id: "ie1", actionId: "a1", actionName: "Test", executedAt: Date())
        XCTAssertEqual(entry.id, "ie1")
        XCTAssertEqual(entry.actionId, "a1")
    }

    func testWidgetInteractionEntryCodable() throws {
        let entry = WidgetInteractionEntry(id: "ie1", actionId: "a1", actionName: "Test", executedAt: Date())
        let data = try JSONEncoder().encode(entry)
        let decoded = try JSONDecoder().decode(WidgetInteractionEntry.self, from: data)
        XCTAssertEqual(decoded.actionName, "Test")
    }

    // MARK: - LiveActivity

    func testLiveActivityProperties() {
        let activity = LiveActivity(id: "la1", type: .export, title: "Export", subtitle: "Running", startDate: Date(), isActive: true)
        XCTAssertEqual(activity.id, "la1")
        XCTAssertEqual(activity.type, .export)
        XCTAssertTrue(activity.isActive)
    }

    func testLiveActivityCodable() throws {
        let activity = LiveActivity(id: "la1", type: .training, title: "Training", subtitle: "Done", startDate: Date(), isActive: false)
        let data = try JSONEncoder().encode(activity)
        let decoded = try JSONDecoder().decode(LiveActivity.self, from: data)
        XCTAssertEqual(decoded.type, .training)
        XCTAssertFalse(decoded.isActive)
    }

    // MARK: - LiveActivityType

    func testLiveActivityTypeRawValues() {
        XCTAssertEqual(LiveActivityType.export.rawValue, "export")
        XCTAssertEqual(LiveActivityType.import_data.rawValue, "import_data")
        XCTAssertEqual(LiveActivityType.training.rawValue, "training")
        XCTAssertEqual(LiveActivityType.analysis.rawValue, "analysis")
    }

    func testLiveActivityTypeLabels() {
        XCTAssertFalse(LiveActivityType.export.label.isEmpty)
        XCTAssertFalse(LiveActivityType.import_data.label.isEmpty)
        XCTAssertFalse(LiveActivityType.training.label.isEmpty)
        XCTAssertFalse(LiveActivityType.analysis.label.isEmpty)
    }

    func testLiveActivityTypeIcons() {
        XCTAssertFalse(LiveActivityType.export.icon.isEmpty)
        XCTAssertFalse(LiveActivityType.import_data.icon.isEmpty)
        XCTAssertFalse(LiveActivityType.training.icon.isEmpty)
        XCTAssertFalse(LiveActivityType.analysis.icon.isEmpty)
    }

    func testLiveActivityTypeAllCases() {
        XCTAssertEqual(LiveActivityType.allCases.count, 4)
    }
}
