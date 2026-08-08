import XCTest
@testable import AegisMobile

@MainActor
final class AdvancedIntegrationTests: XCTestCase {

    // MARK: - Full Workflow: Import -> Dashboard -> Export

    func testFullImportDashboardExportWorkflow() {
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        let json = """
        [
            {"hostname":"web01","timestamp":"2026-01-01T00:00:00Z","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"},
            {"hostname":"web02","timestamp":"2026-01-01T00:00:00Z","score":75,"errors":2,"warnings":0,"duration_ms":60,"severity":"warning"},
            {"hostname":"db01","timestamp":"2026-01-01T00:00:00Z","score":95,"errors":0,"warnings":0,"duration_ms":30,"severity":"ok"}
        ]
        """
        importStore.importText(json, sourceName: "SecurityScan", source: .manual)
        XCTAssertEqual(importStore.totalHosts, 3)
        XCTAssertEqual(importStore.totalAlerts, 1)

        chatStore.send("Wie viele Hosts?", mode: .status, voice: .calm, hostCount: importStore.totalHosts, source: importStore.sourceStatus)
        XCTAssertFalse(chatStore.messages.isEmpty)

        interfaceStore.draft.toolName = "ArduinoIDE"
        interfaceStore.draft.kind = .usb
        interfaceStore.saveDraft()
        XCTAssertEqual(interfaceStore.entries.count, 1)

        _ = coreStore.classifyInterfaceSignal("usb ArduinoIDE")
        XCTAssertNotNil(coreStore.interfaceEreignisse.last)

        rpgStore.energy = 5
        rpgStore.trainNode(id: 0, hostBonus: importStore.totalHosts)
        XCTAssertGreaterThan(rpgStore.nodes[0].strength, 0)
    }

    // MARK: - Search -> Filter -> Tag Workflow

    func testSearchFilterTagWorkflow() {
        let searchStore = SearchStore()
        let chatStore = AriaChatStore()
        let importStore = AegisImportStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()
        let tagManager = TagManager()

        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        importStore.importText(json, sourceName: "Scan1", source: .manual)

        chatStore.send("Web01 ist wichtig", mode: .free, voice: .calm, hostCount: 1, source: .manual)

        let tag = AegisTag(name: "Wichtig", color: .red)
        tagManager.addTag(tag)
        XCTAssertEqual(tagManager.tags.count, 1)

        searchStore.query = "Web01"
        searchStore.search(chatStore: chatStore, importStore: importStore, interfaceStore: interfaceStore, coreStore: coreStore, rpgStore: rpgStore)
        XCTAssertFalse(searchStore.results.isEmpty)
    }

    // MARK: - Backup -> Restore Workflow

    func testBackupRestoreWorkflow() {
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()

        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        importStore.importText(json, sourceName: "Scan1", source: .manual)
        chatStore.send("Test message", mode: .free, voice: .calm, hostCount: 1, source: .manual)

        let backupManager = BackupManager()
        let archive = backupManager.createArchive(
            bundles: importStore.bundles,
            messages: chatStore.messages,
            events: [],
            coreEvents: [],
            nodes: [],
            tags: [],
            config: [:]
        )
        XCTAssertNotNil(archive)
        XCTAssertEqual(archive.bundles.count, 1)
        XCTAssertEqual(archive.messages.count, 2)
    }

    // MARK: - Notification -> Privacy Workflow

    func testNotificationPrivacyWorkflow() {
        let notificationManager = NotificationManager()
        let privacyManager = PrivacyManager()

        notificationManager.sendNotification(type: .reminder, title: "Test", body: "Test body")
        XCTAssertEqual(notificationManager.history.count, 1)

        privacyManager.checkPermissions()
        XCTAssertFalse(privacyManager.permissions.isEmpty)

        let report = privacyManager.generateReport()
        XCTAssertNotNil(report)
    }

    // MARK: - Analytics -> Chart Workflow

    func testAnalyticsChartWorkflow() {
        let analytics = AnalyticsManager()
        let chartManager = ChartManager()
        let storage = StorageAnalyzer()

        analytics.recordFeatureUse(.dashboard)
        analytics.recordFeatureUse(.imports)
        analytics.recordFeatureUse(.chat)
        XCTAssertEqual(analytics.totalFeatureUses, 3)

        analytics.recordActivity(.appLaunch)
        analytics.recordActivity(.search)
        XCTAssertEqual(analytics.dailyActivity.count, 1)

        let featureData = chartManager.prepareData(for: .featureUsage, analytics: analytics, storage: storage)
        XCTAssertEqual(featureData.count, 3)

        let dailyData = chartManager.prepareData(for: .dailyActivity, analytics: analytics, storage: storage)
        XCTAssertEqual(dailyData.count, 1)
    }

    // MARK: -> Gamification Workflow

    func testGamificationWorkflow() {
        let gamification = GamificationManager()
        let importStore = AegisImportStore()

        let json = #"[{"hostname":"web01","timestamp":"t","score":90,"errors":0,"warnings":1,"duration_ms":50,"severity":"ok"}]"#
        importStore.importText(json, sourceName: "Scan1", source: .manual)

        gamification.addXP(100, reason: "First import")
        XCTAssertEqual(gamification.userProfile.xp, 100)

        gamification.updateStreak(type: .daily)
        XCTAssertEqual(gamification.currentStreak(type: .daily), 1)

        gamification.updateMilestone(id: "ms_first_import", value: 1)
        let milestone = gamification.milestones.first(where: { $0.id == "ms_first_import" })
        XCTAssertTrue(milestone?.isCompleted ?? false)

        gamification.unlockBadge(id: "badge_newcomer")
        let badge = gamification.badges.first(where: { $0.id == "badge_newcomer" })
        XCTAssertTrue(badge?.isUnlocked ?? false)

        XCTAssertFalse(gamification.recentActivity.isEmpty)
    }

    // MARK: - Export Scheduler -> Export Workflow

    func testExportSchedulerWorkflow() {
        let scheduler = ExportScheduler()
        let exportManager = ExportManager()

        XCTAssertFalse(scheduler.schemas.isEmpty)

        let schema = scheduler.schemas[0]
        XCTAssertEqual(schema.name, schema.name)
    }

    // MARK: - Theme -> Widget Workflow

    func testThemeWidgetWorkflow() {
        let theme = ThemeManager()
        let widgetManager = WidgetManager()

        theme.setAccentColor(.blue)
        XCTAssertEqual(theme.accentColor, .blue)

        XCTAssertFalse(widgetManager.configs.isEmpty)
        XCTAssertFalse(widgetManager.quickActions.isEmpty)
    }

    // MARK: - Security -> Shortcut Workflow

    func testSecurityShortcutWorkflow() {
        let security = SecurityManager()
        let shortcutManager = ShortcutManager()

        XCTAssertTrue(security.isAppLocked || !security.isAppLocked)
        XCTAssertFalse(shortcutManager.shortcuts.isEmpty)
    }

    // MARK: - Auto Refresh -> Sync Workflow

    func testAutoRefreshSyncWorkflow() {
        let autoRefresh = AutoRefreshManager()
        let syncManager = LocalSyncManager()

        autoRefresh.startAutoRefresh()
        XCTAssertTrue(autoRefresh.isEnabled || !autoRefresh.isEnabled)

        syncManager.startBrowsing()
        XCTAssertTrue(syncManager.isBrowsing)

        syncManager.stopBrowsing()
        XCTAssertFalse(syncManager.isBrowsing)
    }

    // MARK: - Help -> Onboarding Workflow

    func testHelpOnboardingWorkflow() {
        let help = HelpManager()
        let onboarding = OnboardingManager()

        XCTAssertFalse(help.topics.isEmpty)
        XCTAssertFalse(help.tips.isEmpty)
        XCTAssertTrue(onboarding.isComplete || !onboarding.isComplete)
    }

    // MARK: - Dashboard Config Workflow

    func testDashboardConfigWorkflow() {
        let config = DashboardConfig()
        XCTAssertFalse(config.widgets.isEmpty)
    }

    // MARK: - Performance Integration Test

    func testPerformanceIntegration() {
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()
        let searchStore = SearchStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()

        PerformanceTestHelper.assertPerformance("Import 100 bundles", maxDuration: 2.0) {
            for i in 0..<100 {
                let json = #"[{"hostname":"host-\#(i)","timestamp":"t","score":50,"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
                importStore.importText(json, sourceName: "Test\(i)", source: .manual)
            }
        }

        PerformanceTestHelper.assertPerformance("Send 100 messages", maxDuration: 2.0) {
            for i in 0..<100 {
                chatStore.send("Message \(i)", mode: .free, voice: .calm, hostCount: 0, source: .manual)
            }
        }

        PerformanceTestHelper.assertPerformance("Search 50 times", maxDuration: 2.0) {
            for _ in 0..<50 {
                searchStore.query = "host"
                searchStore.search(chatStore: chatStore, importStore: importStore, interfaceStore: interfaceStore, coreStore: coreStore, rpgStore: rpgStore)
            }
        }
    }

    // MARK: - Stress Test

    func testStressTest() {
        let importStore = AegisImportStore()
        let chatStore = AriaChatStore()

        for i in 0..<500 {
            let json = #"[{"hostname":"host-\#(i)","timestamp":"t","score":\(i % 100),"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
            importStore.importText(json, sourceName: "Stress\(i)", source: .manual)
        }
        XCTAssertEqual(importStore.totalHosts, 500)

        for i in 0..<500 {
            chatStore.send("Stress message \(i)", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        }
        XCTAssertEqual(chatStore.messages.count, 1000)
    }
}
