import Foundation
import Observation
@testable import AegisMobile

// MARK: - Mock SearchStore

@MainActor
public final class MockSearchStore: SearchStore {
    public var searchCalled = false
    public var lastQuery = ""
    public var searchResultCount = 0

    public override func search(
        chatStore: AriaChatStore,
        importStore: AegisImportStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore
    ) {
        searchCalled = true
        lastQuery = query
        super.search(chatStore: chatStore, importStore: importStore, interfaceStore: intfStore, coreStore: coreStore, rpgStore: rpgStore)
        searchResultCount = results.count
    }
}

// MARK: - Mock ThemeManager

@MainActor
public final class MockThemeManager: ThemeManager {
    public var setColorSchemeCalled = false
    public var setAccentColorCalled = false
    public var setHighContrastCalled = false
    public var setFontScaleCalled = false

    public override func setColorScheme(_ scheme: ColorSchemeMode) {
        setColorSchemeCalled = true
        super.setColorScheme(scheme)
    }

    public override func setAccentColor(_ color: AccentColor) {
        setAccentColorCalled = true
        super.setAccentColor(color)
    }

    public override func setHighContrast(_ enabled: Bool) {
        setHighContrastCalled = true
        super.setHighContrast(enabled)
    }

    public override func setFontScale(_ scale: FontScale) {
        setFontScaleCalled = true
        super.setFontScale(scale)
    }
}

// MARK: - Mock NotificationManager

@MainActor
public final class MockNotificationManager: NotificationManager {
    public var requestPermissionCalled = false
    public var sendNotificationCalled = false
    public var lastNotificationType: NotificationType?
    public var clearHistoryCalled = false

    public override func requestPermission() {
        requestPermissionCalled = true
        super.requestPermission()
    }

    public override func sendNotification(type: NotificationType, title: String, body: String) {
        sendNotificationCalled = true
        lastNotificationType = type
        super.sendNotification(type: type, title: title, body: body)
    }

    public override func clearHistory() {
        clearHistoryCalled = true
        super.clearHistory()
    }
}

// MARK: - Mock HelpManager

@MainActor
public final class MockHelpManager: HelpManager {
    public var showTipCalled = false
    public var dismissTipCalled = false
    public var openTopicCalledWith: String?

    public override func showTipOfTheDay() {
        showTipCalled = true
        super.showTipOfTheDay()
    }

    public override func dismissTip() {
        dismissTipCalled = true
        super.dismissTip()
    }

    public override func openTopic(_ id: String) {
        openTopicCalledWith = id
        super.openTopic(id)
    }
}

// MARK: - Mock ExportManager

@MainActor
public final class MockExportManager {
    public var exportCalled = false
    public var lastExportFormat: ExportFormat?
    public var lastExportModule: ExportModule?

    public init() {}

    public func export(
        module: ExportModule,
        format: ExportFormat,
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore,
        tagManager: TagManager
    ) -> ExportResult {
        exportCalled = true
        lastExportFormat = format
        lastExportModule = module
        return ExportResult(fileURL: nil, itemCount: 0, error: nil)
    }
}

// MARK: - Mock AnalyticsManager

@MainActor
public final class MockAnalyticsManager: AnalyticsManager {
    public var recordFeatureUseCalled = false
    public var lastFeatureUsed: AppFeature?
    public var recordActivityCalled = false
    public var lastActivityType: ActivityType?
    public var resetAnalyticsCalled = false

    public override func recordFeatureUse(_ feature: AppFeature) {
        recordFeatureUseCalled = true
        lastFeatureUsed = feature
        super.recordFeatureUse(feature)
    }

    public override func recordActivity(_ activity: ActivityType) {
        recordActivityCalled = true
        lastActivityType = activity
        super.recordActivity(activity)
    }

    public override func resetAnalytics() {
        resetAnalyticsCalled = true
        super.resetAnalytics()
    }
}

// MARK: - Mock AutoRefreshManager

@MainActor
public final class MockAutoRefreshManager: AutoRefreshManager {
    public var startAutoRefreshCalled = false
    public var stopAutoRefreshCalled = false
    public var manualRefreshCalled = false

    public override func startAutoRefresh() {
        startAutoRefreshCalled = true
        super.startAutoRefresh()
    }

    public override func stopAutoRefresh() {
        stopAutoRefreshCalled = true
        super.stopAutoRefresh()
    }

    public override func manualRefresh() {
        manualRefreshCalled = true
        super.manualRefresh()
    }
}

// MARK: - Mock PrivacyManager

@MainActor
public final class MockPrivacyManager: PrivacyManager {
    public var checkPermissionsCalled = false
    public var generateReportCalled = false
    public var addDeletionLogCalled = false
    public var lastDeletionEntry: String?

    public override func checkPermissions() {
        checkPermissionsCalled = true
        super.checkPermissions()
    }

    public override func generateReport() -> PrivacyReport {
        generateReportCalled = true
        return super.generateReport()
    }

    public override func addDeletionLog(_ entry: DeletionLogEntry) {
        addDeletionLogCalled = true
        lastDeletionEntry = entry.reason
        super.addDeletionLog(entry)
    }
}

// MARK: - Mock TagManager

@MainActor
public final class MockTagManager: TagManager {
    public var addTagCalled = false
    public var removeTagCalled = false
    public var lastAddedTag: String?

    public override func addTag(_ tag: AegisTag) {
        addTagCalled = true
        lastAddedTag = tag.name
        super.addTag(tag)
    }

    public override func removeTag(id: UUID) {
        removeTagCalled = true
        super.removeTag(id: id)
    }
}

// MARK: - Mock ShortcutManager

@MainActor
public final class MockShortcutManager: ShortcutManager {
    public var executeShortcutCalled = false
    public var lastExecutedShortcut: String?

    public override func executeShortcut(id: String) {
        executeShortcutCalled = true
        lastExecutedShortcut = id
        super.executeShortcut(id: id)
    }
}

// MARK: - Mock SecurityManager

@MainActor
public final class MockSecurityManager: SecurityManager {
    public var authenticateCalled = false
    public var lockAppCalled = false
    public var unlockAppCalled = false

    public override func authenticate() async -> Bool {
        authenticateCalled = true
        return await super.authenticate()
    }

    public override func lockApp() {
        lockAppCalled = true
        super.lockApp()
    }

    public override func unlockApp() {
        unlockAppCalled = true
        super.unlockApp()
    }
}

// MARK: - Mock ExportScheduler

@MainActor
public final class MockExportScheduler: ExportScheduler {
    public var scheduleExportCalled = false
    public var cancelExportCalled = false
    public var lastScheduledSchema: String?

    public override func scheduleExport(schemaId: String) {
        scheduleExportCalled = true
        lastScheduledSchema = schemaId
        super.scheduleExport(schemaId: schemaId)
    }

    public override func cancelExport(id: UUID) {
        cancelExportCalled = true
        super.cancelExport(id: id)
    }
}

// MARK: - Mock WidgetManager

@MainActor
public final class MockWidgetManager: WidgetManager {
    public var executeActionCalled = false
    public var lastAction: WidgetAction?

    public override func executeAction(_ action: WidgetAction) {
        executeActionCalled = true
        lastAction = action
        super.executeAction(action)
    }
}

// MARK: - Mock GamificationManager

@MainActor
public final class MockGamificationManager: GamificationManager {
    public var addXPCalled = false
    public var lastXPAmount = 0
    public var unlockBadgeCalled = false
    public var lastUnlockedBadge: String?

    public override func addXP(_ amount: Int, reason: String) {
        addXPCalled = true
        lastXPAmount = amount
        super.addXP(amount, reason: reason)
    }

    public override func unlockBadge(id: String) {
        unlockBadgeCalled = true
        lastUnlockedBadge = id
        super.unlockBadge(id: id)
    }
}

// MARK: - Mock LocalSyncManager

@MainActor
public final class MockLocalSyncManager: LocalSyncManager {
    public var syncAllCalled = false
    public var startBrowsingCalled = false
    public var stopBrowsingCalled = false

    public override func syncAll() async {
        syncAllCalled = true
        await super.syncAll()
    }

    public override func startBrowsing() {
        startBrowsingCalled = true
        super.startBrowsing()
    }

    public override func stopBrowsing() {
        stopBrowsingCalled = true
        super.stopBrowsing()
    }
}

// MARK: - Mock ChartManager

@MainActor
public final class MockChartManager: ChartManager {
    public var addConfigCalled = false
    public var resetToDefaultsCalled = false
    public var lastAddedConfigTitle: String?

    public override func addConfig(_ config: ChartConfig) {
        addConfigCalled = true
        lastAddedConfigTitle = config.title
        super.addConfig(config)
    }

    public override func resetToDefaults() {
        resetToDefaultsCalled = true
        super.resetToDefaults()
    }
}

// MARK: - Mock StorageAnalyzer

@MainActor
public final class MockStorageAnalyzer: StorageAnalyzer {
    public var analyzeCalled = false

    public override func analyze(
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore
    ) {
        analyzeCalled = true
        super.analyze(importStore: importStore, chatStore: chatStore, interfaceStore: interfaceStore, coreStore: coreStore, rpgStore: rpgStore)
    }
}
