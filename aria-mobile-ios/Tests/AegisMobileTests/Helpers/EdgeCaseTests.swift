import XCTest
@testable import AegisMobile

@MainActor
final class EdgeCaseTests: XCTestCase {

    // MARK: - Empty State Tests

    func testEmptyImportStore() {
        let store = AegisImportStore()
        XCTAssertTrue(store.bundles.isEmpty)
        XCTAssertEqual(store.totalHosts, 0)
        XCTAssertEqual(store.totalAlerts, 0)
    }

    func testEmptyChatStore() {
        let store = AriaChatStore()
        XCTAssertTrue(store.messages.isEmpty)
    }

    func testEmptyInterfaceStore() {
        let store = InterfaceShutdownStore()
        XCTAssertTrue(store.entries.isEmpty)
    }

    func testEmptyCoreStore() {
        let store = AriaCoreStore()
        XCTAssertTrue(store.interfaceEreignisse.isEmpty)
        XCTAssertNil(store.lastAutonomyResult)
    }

    func testEmptyRPGStore() {
        let store = NodeRPGStore()
        XCTAssertEqual(store.nodes.count, 64)
        XCTAssertEqual(store.fortifiedCount, 0)
    }

    func testEmptySearchStore() {
        let store = SearchStore()
        XCTAssertTrue(store.results.isEmpty)
        XCTAssertEqual(store.query, "")
    }

    // MARK: - Boundary Value Tests

    func testImportWithZeroScore() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"test","timestamp":"t","score":0,"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        XCTAssertEqual(store.bundles.first?.hosts.first?.score, 0)
    }

    func testImportWithMaxScore() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"test","timestamp":"t","score":100,"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        XCTAssertEqual(store.bundles.first?.hosts.first?.score, 100)
    }

    func testImportWithNegativeScore() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"test","timestamp":"t","score":-1,"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        XCTAssertEqual(store.bundles.first?.hosts.first?.score, -1)
    }

    func testImportWithEmptyHostname() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"","timestamp":"t","score":50,"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        XCTAssertEqual(store.bundles.first?.hosts.first?.hostname, "")
    }

    func testImportWithSpecialCharacters() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"host with spaces & special chars!@#$%","timestamp":"t","score":50,"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        XCTAssertFalse(store.bundles.isEmpty)
    }

    func testImportWithUnicodeHostname() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"サーバー-01","timestamp":"t","score":50,"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        XCTAssertFalse(store.bundles.isEmpty)
    }

    // MARK: - Large Data Tests

    func testImportLargeBundle() {
        let store = AegisImportStore()
        let hosts = (0..<1000).map { i in
            "\"hostname\":\"host-\(i)\",\"timestamp\":\"t\",\"score\":\(i % 100),\"errors\":0,\"warnings\":0,\"duration_ms\":\(i),\"severity\":\"ok\""
        }
        let json = "[\(hosts.joined(separator: ","))]"
        store.importText(json, sourceName: "LargeImport", source: .manual)
        XCTAssertEqual(store.bundles.first?.hosts.count, 1000)
        XCTAssertEqual(store.totalHosts, 1000)
    }

    func testChatWithLongMessage() {
        let store = AriaChatStore()
        let longMessage = String(repeating: "A", count: 10000)
        store.send(longMessage, mode: .free, voice: .calm, hostCount: 0, source: .manual)
        XCTAssertEqual(store.messages.last?.content.count, 10000)
    }

    func testSearchWithEmptyQuery() {
        let store = SearchStore()
        store.query = ""
        let chatStore = AriaChatStore()
        let importStore = AegisImportStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()
        store.search(chatStore: chatStore, importStore: importStore, interfaceStore: interfaceStore, coreStore: coreStore, rpgStore: rpgStore)
        XCTAssertTrue(store.results.isEmpty)
    }

    func testSearchWithVeryLongQuery() {
        let store = SearchStore()
        store.query = String(repeating: "a", count: 1000)
        let chatStore = AriaChatStore()
        let importStore = AegisImportStore()
        let interfaceStore = InterfaceShutdownStore()
        let coreStore = AriaCoreStore()
        let rpgStore = NodeRPGStore()
        store.search(chatStore: chatStore, importStore: importStore, interfaceStore: interfaceStore, coreStore: coreStore, rpgStore: rpgStore)
        XCTAssertTrue(store.results.isEmpty)
    }

    // MARK: - Duplicate Detection Tests

    func testDuplicateImportBundles() {
        let store = AegisImportStore()
        let json = #"[{"hostname":"test","timestamp":"t","score":50,"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        store.importText(json, sourceName: "Test", source: .manual)
        XCTAssertEqual(store.bundles.count, 2)
    }

    func testDuplicateChatMessages() {
        let store = AriaChatStore()
        store.send("Hello", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        store.send("Hello", mode: .free, voice: .calm, hostCount: 0, source: .manual)
        XCTAssertEqual(store.messages.count, 4)
    }

    // MARK: - Date Edge Cases

    func testImportWithFutureTimestamp() {
        let store = AegisImportStore()
        let futureDate = Date().addingTimeInterval(86400 * 365)
        let json = #"[{"hostname":"test","timestamp":"\(ISO8601DateFormatter().string(from: futureDate))","score":50,"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        XCTAssertFalse(store.bundles.isEmpty)
    }

    func testImportWithOldTimestamp() {
        let store = AegisImportStore()
        let oldDate = Date().addingTimeInterval(-86400 * 365 * 10)
        let json = #"[{"hostname":"test","timestamp":"\(ISO8601DateFormatter().string(from: oldDate))","score":50,"errors":0,"warnings":0,"duration_ms":0,"severity":"ok"}]"#
        store.importText(json, sourceName: "Test", source: .manual)
        XCTAssertFalse(store.bundles.isEmpty)
    }

    // MARK: - RPG Edge Cases

    func testRPGTrainingWithZeroEnergy() {
        let store = NodeRPGStore()
        store.energy = 0
        let strengthBefore = store.nodes[0].strength
        store.trainNode(id: 0, hostBonus: 0)
        XCTAssertEqual(store.nodes[0].strength, strengthBefore)
    }

    func testRPGTrainingWithNegativeEnergy() {
        let store = NodeRPGStore()
        store.energy = -5
        let strengthBefore = store.nodes[0].strength
        store.trainNode(id: 0, hostBonus: 0)
        XCTAssertEqual(store.nodes[0].strength, strengthBefore)
    }

    func testRPGStabilizeNode() {
        let store = NodeRPGStore()
        store.stabilizeNode(id: 0)
        XCTAssertNotNil(store.nodes[0])
    }

    func testRPGRest() {
        let store = NodeRPGStore()
        let energyBefore = store.energy
        store.rest()
        XCTAssertGreaterThanOrEqual(store.energy, energyBefore)
    }

    func testRPGResetGame() {
        let store = NodeRPGStore()
        store.trainNode(id: 0, hostBonus: 0)
        store.resetGame()
        XCTAssertEqual(store.fortifiedCount, 0)
    }

    // MARK: - Core Edge Cases

    func testCoreAutonomyCheckWithEmptyString() {
        let store = AriaCoreStore()
        let result = store.checkAutonomy("")
        XCTAssertNotNil(result)
    }

    func testCoreClassifySignalWithEmptyString() {
        let store = AriaCoreStore()
        let result = store.classifyInterfaceSignal("")
        XCTAssertNotNil(result)
    }

    func testCoreClearEvents() {
        let store = AriaCoreStore()
        store.clearInterfaceEvents()
        XCTAssertTrue(store.interfaceEreignisse.isEmpty)
    }

    // MARK: - Theme Edge Cases

    func testThemeManagerColorSchemes() {
        let manager = ThemeManager()
        for scheme in ColorSchemeMode.allCases {
            manager.setColorScheme(scheme)
            XCTAssertEqual(manager.colorScheme, scheme)
        }
    }

    func testThemeManagerAccentColors() {
        let manager = ThemeManager()
        for color in AccentColor.allCases {
            manager.setAccentColor(color)
            XCTAssertEqual(manager.accentColor, color)
        }
    }

    func testThemeManagerFontScales() {
        let manager = ThemeManager()
        for scale in FontScale.allCases {
            manager.setFontScale(scale)
            XCTAssertEqual(manager.fontScale, scale)
        }
    }

    // MARK: - Notification Edge Cases

    func testNotificationManagerPreferences() {
        let manager = NotificationManager()
        let prefs = manager.preferences
        XCTAssertNotNil(prefs)
    }

    func testNotificationManagerHistory() {
        let manager = NotificationManager()
        XCTAssertTrue(manager.history.isEmpty)
    }

    // MARK: - Help Edge Cases

    func testHelpManagerTopics() {
        let manager = HelpManager()
        XCTAssertFalse(manager.topics.isEmpty)
    }

    func testHelpManagerTips() {
        let manager = HelpManager()
        XCTAssertFalse(manager.tips.isEmpty)
    }

    // MARK: - Export Edge Cases

    func testExportManagerFormats() {
        let manager = ExportManager()
        XCTAssertFalse(ExportFormat.allCases.isEmpty)
        XCTAssertFalse(ExportModule.allCases.isEmpty)
    }

    // MARK: - Privacy Edge Cases

    func testPrivacyManagerPermissions() {
        let manager = PrivacyManager()
        XCTAssertFalse(manager.permissions.isEmpty)
    }

    func testPrivacyManagerRetentionPolicies() {
        let manager = PrivacyManager()
        XCTAssertFalse(manager.retentionPolicies.isEmpty)
    }

    // MARK: - Tag Edge Cases

    func testTagManagerPresets() {
        let manager = TagManager()
        manager.loadPresetTags()
        XCTAssertFalse(manager.tags.isEmpty)
    }

    func testTagManagerSavedFilters() {
        let manager = TagManager()
        XCTAssertTrue(manager.savedFilters.isEmpty)
    }

    // MARK: - Shortcut Edge Cases

    func testShortcutManagerShortcuts() {
        let manager = ShortcutManager()
        XCTAssertFalse(manager.shortcuts.isEmpty)
    }

    func testShortcutManagerQuickActions() {
        let manager = ShortcutManager()
        XCTAssertFalse(manager.quickActions.isEmpty)
    }

    // MARK: - Security Edge Cases

    func testSecurityManagerBiometryAvailability() {
        let manager = SecurityManager()
        XCTAssertNotNil(manager.biometryType)
    }

    func testSecurityManagerAppLockTimeout() {
        let manager = SecurityManager()
        XCTAssertGreaterThan(manager.appLockTimeout, 0)
    }

    // MARK: - Export Scheduler Edge Cases

    func testExportSchedulerSchemas() {
        let manager = ExportScheduler()
        XCTAssertFalse(manager.schemas.isEmpty)
    }

    func testExportSchedulerQueue() {
        let manager = ExportScheduler()
        XCTAssertTrue(manager.queue.isEmpty)
    }

    // MARK: - Widget Manager Edge Cases

    func testWidgetManagerConfigs() {
        let manager = WidgetManager()
        XCTAssertFalse(manager.configs.isEmpty)
    }

    func testWidgetManagerHistory() {
        let manager = WidgetManager()
        XCTAssertTrue(manager.interactionHistory.isEmpty)
    }

    // MARK: - Gamification Edge Cases

    func testGamificationManagerMilestones() {
        let manager = GamificationManager()
        XCTAssertFalse(manager.milestones.isEmpty)
    }

    func testGamificationManagerBadges() {
        let manager = GamificationManager()
        XCTAssertFalse(manager.badges.isEmpty)
    }

    func testGamificationManagerStreaks() {
        let manager = GamificationManager()
        XCTAssertEqual(manager.currentStreak(type: .daily), 0)
    }

    // MARK: - Local Sync Edge Cases

    func testLocalSyncManagerDeviceName() {
        let manager = LocalSyncManager(deviceName: "TestDevice")
        XCTAssertFalse(manager.deviceName.isEmpty)
    }

    func testLocalSyncManagerEnabledModules() {
        let manager = LocalSyncManager()
        XCTAssertEqual(manager.enabledModules.count, SyncModule.allCases.count)
    }

    func testLocalSyncManagerConflictResolution() {
        let manager = LocalSyncManager()
        XCTAssertEqual(manager.conflictResolution, .keepRemote)
    }

    // MARK: - Chart Manager Edge Cases

    func testChartManagerEmptyData() {
        let manager = ChartManager()
        let analytics = AnalyticsManager()
        let storage = StorageAnalyzer()
        let data = manager.prepareData(for: .dailyActivity, analytics: analytics, storage: storage)
        XCTAssertTrue(data.isEmpty)
    }

    func testChartManagerAggregationWithEmptyData() {
        let manager = ChartManager()
        let data: [ChartDataPoint] = []
        let aggregated = manager.aggregate(data, using: .sum)
        XCTAssertTrue(aggregated.isEmpty)
    }

    // MARK: - Storage Analyzer Edge Cases

    func testStorageAnalyzerFormattedSize() {
        let analyzer = StorageAnalyzer()
        XCTAssertEqual(analyzer.formattedSize(0), "0 bytes")
        XCTAssertFalse(analyzer.formattedSize(1024).isEmpty)
        XCTAssertFalse(analyzer.formattedSize(1048576).isEmpty)
    }

    func testStorageAnalyzerPercentageWithZeroTotal() {
        let analyzer = StorageAnalyzer()
        let entry = ModuleStorageEntry(module: .chat, byteSize: 100, itemCount: 10, itemLabel: "Messages")
        XCTAssertEqual(analyzer.percentage(of: entry), 0)
    }

    // MARK: - Date Helper Tests

    func testDateHelperDaysAgo() {
        let date = DateTestHelper.date(daysAgo: 7)
        let now = Date()
        let diff = now.timeIntervalSince(date)
        XCTAssertGreaterThanOrEqual(diff, 7 * 86400 - 1)
        XCTAssertLessThanOrEqual(diff, 7 * 86400 + 1)
    }

    func testDateHelperHoursAgo() {
        let date = DateTestHelper.date(hoursAgo: 2)
        let now = Date()
        let diff = now.timeIntervalSince(date)
        XCTAssertGreaterThanOrEqual(diff, 2 * 3600 - 1)
        XCTAssertLessThanOrEqual(diff, 2 * 3600 + 1)
    }

    func testDateHelperStartOfDay() {
        let date = DateTestHelper.startOfDay(daysAgo: 0)
        let calendar = Calendar.current
        XCTAssertTrue(calendar.isDateInToday(date))
    }

    // MARK: - Test Data Generator Tests

    func testRandomHostSnapshot() {
        let snapshot = TestDataGenerator.randomHostSnapshot()
        XCTAssertFalse(snapshot.hostname.isEmpty)
        XCTAssertGreaterThanOrEqual(snapshot.score, 0)
        XCTAssertLessThanOrEqual(snapshot.score, 100)
    }

    func testRandomHostSnapshots() {
        let snapshots = TestDataGenerator.randomHostSnapshots(count: 10)
        XCTAssertEqual(snapshots.count, 10)
    }

    func testRandomImportBundle() {
        let bundle = TestDataGenerator.randomImportBundle()
        XCTAssertFalse(bundle.sourceName.isEmpty)
    }

    func testRandomChatMessage() {
        let message = TestDataGenerator.randomChatMessage()
        XCTAssertFalse(message.content.isEmpty)
    }

    func testRandomChartDataPoints() {
        let points = TestDataGenerator.randomChartDataPoints(count: 5)
        XCTAssertEqual(points.count, 5)
    }

    func testRandomChartDataPointsWithCategories() {
        let points = TestDataGenerator.randomChartDataPoints(categories: 3, pointsPerCategory: 4)
        XCTAssertEqual(points.count, 12)
    }

    func testRandomSyncHistoryEntry() {
        let entry = TestDataGenerator.randomSyncHistoryEntry()
        XCTAssertFalse(entry.peerName.isEmpty)
    }

    func testRandomExportHistoryEntry() {
        let entry = TestDataGenerator.randomExportHistoryEntry()
        XCTAssertNotNil(entry.format)
    }

    func testRandomUserProfile() {
        let profile = TestDataGenerator.randomUserProfile()
        XCTAssertGreaterThanOrEqual(profile.level, 1)
        XCTAssertGreaterThanOrEqual(profile.xp, 0)
    }

    func testRandomTags() {
        let tags = TestDataGenerator.randomTags(count: 5)
        XCTAssertEqual(tags.count, 5)
    }
}
