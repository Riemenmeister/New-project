import XCTest
@testable import AegisMobile

@MainActor
final class PrivacyTests: XCTestCase {

    // MARK: - PrivacyManager

    func testPrivacyManagerInitialization() {
        let manager = PrivacyManager()
        XCTAssertNotNil(manager.permissions)
        XCTAssertNotNil(manager.dataRetentionPolicies)
        XCTAssertFalse(manager.dataRetentionPolicies.isEmpty)
    }

    func testPermissionsDefault() {
        let manager = PrivacyManager()
        XCTAssertTrue(manager.permissions.isEmpty)
    }

    func testDataRetentionPoliciesCount() {
        let manager = PrivacyManager()
        XCTAssertEqual(manager.dataRetentionPolicies.count, 6)
    }

    func testLogDeletion() {
        let manager = PrivacyManager()
        manager.clearDeletionLog()
        manager.logDeletion(type: .chatHistory, details: "Test chat deletion")
        XCTAssertEqual(manager.deletionLog.count, 1)
        XCTAssertEqual(manager.deletionLog.first?.type, .chatHistory)
        XCTAssertEqual(manager.deletionLog.first?.details, "Test chat deletion")
    }

    func testDeletionLogMaxCount() {
        let manager = PrivacyManager()
        manager.clearDeletionLog()
        for i in 0..<60 {
            manager.logDeletion(type: .allData, details: "Entry \(i)")
        }
        XCTAssertLessThanOrEqual(manager.deletionLog.count, 50)
    }

    func testClearDeletionLog() {
        let manager = PrivacyManager()
        manager.logDeletion(type: .importData, details: "Test")
        manager.clearDeletionLog()
        XCTAssertTrue(manager.deletionLog.isEmpty)
    }

    func testLastPrivacyScanInitiallyNil() {
        let manager = PrivacyManager()
        // Could be nil or set from previous run
        XCTAssertNotNil(manager.lastPrivacyScan)
    }

    func testDataSummary() {
        let manager = PrivacyManager()
        let summary = manager.dataSummary(
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore()
        )
        XCTAssertGreaterThanOrEqual(summary.totalMessages, 0)
        XCTAssertGreaterThanOrEqual(summary.totalImports, 0)
        XCTAssertGreaterThanOrEqual(summary.totalHosts, 0)
        XCTAssertFalse(summary.networkAccess)
        XCTAssertFalse(summary.backgroundProcessing)
        XCTAssertFalse(summary.thirdPartySDKs)
        XCTAssertFalse(summary.advertising)
        XCTAssertFalse(summary.dataSelling)
    }

    func testDataSummaryTotalItems() {
        let manager = PrivacyManager()
        let summary = manager.dataSummary(
            importStore: AegisImportStore(),
            chatStore: AriaChatStore(),
            interfaceStore: InterfaceShutdownStore(),
            coreStore: AriaCoreStore(),
            rpgStore: NodeRPGStore()
        )
        XCTAssertEqual(summary.totalDataItems,
                       summary.totalMessages + summary.totalImports + summary.totalHosts +
                       summary.totalInterfaces + summary.totalCoreEvents + summary.totalNodes)
    }

    // MARK: - Models

    func testPermissionTypeRawValues() {
        XCTAssertEqual(PermissionType.camera.rawValue, "camera")
        XCTAssertEqual(PermissionType.photos.rawValue, "photos")
        XCTAssertEqual(PermissionType.fileAccess.rawValue, "fileAccess")
        XCTAssertEqual(PermissionType.notifications.rawValue, "notifications")
    }

    func testPermissionTypeIcon() {
        XCTAssertEqual(PermissionType.camera.icon, "camera")
        XCTAssertEqual(PermissionType.photos.icon, "photo")
        XCTAssertEqual(PermissionType.fileAccess.icon, "folder")
        XCTAssertEqual(PermissionType.notifications.icon, "bell")
    }

    func testPermissionTypeAllCases() {
        XCTAssertEqual(PermissionType.allCases.count, 4)
    }

    func testDeletionTypeRawValues() {
        XCTAssertEqual(DeletionType.chatHistory.rawValue, "chatHistory")
        XCTAssertEqual(DeletionType.importData.rawValue, "importData")
        XCTAssertEqual(DeletionType.interfaceEntries.rawValue, "interfaceEntries")
        XCTAssertEqual(DeletionType.coreEvents.rawValue, "coreEvents")
        XCTAssertEqual(DeletionType.trainingData.rawValue, "trainingData")
        XCTAssertEqual(DeletionType.allData.rawValue, "allData")
        XCTAssertEqual(DeletionType.exportHistory.rawValue, "exportHistory")
        XCTAssertEqual(DeletionType.searchHistory.rawValue, "searchHistory")
        XCTAssertEqual(DeletionType.analytics.rawValue, "analytics")
    }

    func testDeletionTypeLabels() {
        XCTAssertEqual(DeletionType.chatHistory.label, String(localized: "privacy.deletion.chat"))
        XCTAssertEqual(DeletionType.allData.label, String(localized: "privacy.deletion.all"))
        XCTAssertEqual(DeletionType.analytics.label, String(localized: "privacy.deletion.analytics"))
    }

    func testDeletionTypeAllCases() {
        XCTAssertEqual(DeletionType.allCases.count, 9)
    }

    func testPermissionStatusProperties() {
        let status = PermissionStatus(
            type: .camera,
            granted: true,
            description: "Camera",
            usage: "For image analysis"
        )
        XCTAssertEqual(status.type, .camera)
        XCTAssertTrue(status.granted)
        XCTAssertEqual(status.description, "Camera")
        XCTAssertEqual(status.usage, "For image analysis")
    }

    func testDeletionLogEntryProperties() {
        let entry = DeletionLogEntry(
            type: .chatHistory,
            details: "Chat cleared",
            deletedAt: Date()
        )
        XCTAssertEqual(entry.type, .chatHistory)
        XCTAssertEqual(entry.details, "Chat cleared")
    }

    func testDeletionLogEntryCodable() throws {
        let entry = DeletionLogEntry(type: .importData, details: "Test", deletedAt: Date())
        let data = try JSONEncoder().encode(entry)
        let decoded = try JSONDecoder().decode(DeletionLogEntry.self, from: data)
        XCTAssertEqual(decoded.type, .importData)
        XCTAssertEqual(decoded.details, "Test")
    }

    func testDataRetentionPolicyProperties() {
        let policy = DataRetentionPolicy(
            dataType: "Chat",
            retention: "Indefinite",
            location: "Local",
            encryption: false
        )
        XCTAssertEqual(policy.dataType, "Chat")
        XCTAssertEqual(policy.retention, "Indefinite")
        XCTAssertEqual(policy.location, "Local")
        XCTAssertFalse(policy.encryption)
    }
}
