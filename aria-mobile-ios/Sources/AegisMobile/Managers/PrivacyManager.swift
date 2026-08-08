import Foundation
import Observation
import AVFoundation
import Photos

@MainActor
@Observable
public final class PrivacyManager {
    public private(set) var permissions: [PermissionStatus] = []
    public private(set) var deletionLog: [DeletionLogEntry] = []
    public private(set) var dataRetentionPolicies: [DataRetentionPolicy] = []
    public private(set) var lastPrivacyScan: Date?

    private let deletionLogKey = "aegis_privacy_deletion_log_v1"
    private let lastScanKey = "aegis_privacy_last_scan"
    private let maxDeletionLogCount = 50

    public init() {
        loadDeletionLog()
        lastPrivacyScan = PersistenceHelper.object(forKey: lastScanKey)
        setupRetentionPolicies()
        Task { await checkPermissions() }
    }

    // MARK: - Permissions

    public func checkPermissions() async {
        var statuses: [PermissionStatus] = []

        let cameraStatus = await checkCameraPermission()
        statuses.append(PermissionStatus(
            type: .camera,
            granted: cameraStatus,
            description: String(localized: "privacy.permission.camera"),
            usage: String(localized: "privacy.permission.camera.usage")
        ))

        let photoStatus = await checkPhotoPermission()
        statuses.append(PermissionStatus(
            type: .photos,
            granted: photoStatus,
            description: String(localized: "privacy.permission.photos"),
            usage: String(localized: "privacy.permission.photos.usage")
        ))

        let fileStatus = checkFilePermission()
        statuses.append(PermissionStatus(
            type: .fileAccess,
            granted: fileStatus,
            description: String(localized: "privacy.permission.files"),
            usage: String(localized: "privacy.permission.files.usage")
        ))

        let notificationStatus = await checkNotificationPermission()
        statuses.append(PermissionStatus(
            type: .notifications,
            granted: notificationStatus,
            description: String(localized: "privacy.permission.notifications"),
            usage: String(localized: "privacy.permission.notifications.usage")
        ))

        permissions = statuses
        lastPrivacyScan = Date()
        PersistenceHelper.set(lastPrivacyScan, forKey: lastScanKey)
    }

    private func checkCameraPermission() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .video)
        default: return false
        }
    }

    private func checkPhotoPermission() async -> Bool {
        switch PHPhotoLibrary.authorizationStatus() {
        case .authorized, .limited: return true
        case .notDetermined:
            return await PHPhotoLibrary.requestAuthorization() == .authorized
        default: return false
        }
    }

    private func checkFilePermission() -> Bool {
        return true
    }

    private func checkNotificationPermission() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        return settings.authorizationStatus == .authorized
    }

    // MARK: - Deletion Log

    public func logDeletion(type: DeletionType, details: String) {
        let entry = DeletionLogEntry(
            type: type,
            details: details,
            deletedAt: Date()
        )
        deletionLog.insert(entry, at: 0)
        if deletionLog.count > maxDeletionLogCount {
            deletionLog = Array(deletionLog.prefix(maxDeletionLogCount))
        }
        saveDeletionLog()
    }

    public func clearDeletionLog() {
        deletionLog.removeAll()
        saveDeletionLog()
    }

    // MARK: - Data Summary

    public func dataSummary(
        importStore: AegisImportStore,
        chatStore: AriaChatStore,
        interfaceStore: InterfaceShutdownStore,
        coreStore: AriaCoreStore,
        rpgStore: NodeRPGStore
    ) -> PrivacyDataSummary {
        PrivacyDataSummary(
            totalMessages: chatStore.messages.count,
            totalImports: importStore.bundles.count,
            totalHosts: importStore.totalHosts,
            totalInterfaces: interfaceStore.entries.count,
            totalCoreEvents: coreStore.interfaceEreignisse.count,
            totalNodes: rpgStore.nodes.count,
            imagesInChat: chatStore.messages.filter { $0.imageData != nil }.count,
            networkAccess: false,
            backgroundProcessing: false,
            thirdPartySDKs: false,
            advertising: false,
            analytics: false,
            dataSelling: false
        )
    }

    // MARK: - Retention Policies

    private func setupRetentionPolicies() {
        dataRetentionPolicies = [
            DataRetentionPolicy(
                dataType: String(localized: "privacy.retention.chat"),
                retention: String(localized: "privacy.retention.indefinite"),
                location: String(localized: "privacy.retention.local"),
                encryption: false
            ),
            DataRetentionPolicy(
                dataType: String(localized: "privacy.retention.imports"),
                retention: String(localized: "privacy.retention.indefinite"),
                location: String(localized: "privacy.retention.local"),
                encryption: false
            ),
            DataRetentionPolicy(
                dataType: String(localized: "privacy.retention.interfaces"),
                retention: String(localized: "privacy.retention.indefinite"),
                location: String(localized: "privacy.retention.local"),
                encryption: false
            ),
            DataRetentionPolicy(
                dataType: String(localized: "privacy.retention.core"),
                retention: String(localized: "privacy.retention.indefinite"),
                location: String(localized: "privacy.retention.local"),
                encryption: false
            ),
            DataRetentionPolicy(
                dataType: String(localized: "privacy.retention.training"),
                retention: String(localized: "privacy.retention.indefinite"),
                location: String(localized: "privacy.retention.local"),
                encryption: false
            ),
            DataRetentionPolicy(
                dataType: String(localized: "privacy.retention.analytics"),
                retention: String(localized: "privacy.retention.30days"),
                location: String(localized: "privacy.retention.local"),
                encryption: false
            ),
        ]
    }

    // MARK: - Private

    private func loadDeletionLog() {
        deletionLog = PersistenceHelper.loadOrDefault([DeletionLogEntry].self, forKey: deletionLogKey, defaultValue: [])
    }

    private func saveDeletionLog() {
        PersistenceHelper.save(deletionLog, forKey: deletionLogKey)
    }
}

// MARK: - Privacy Models

public enum PermissionType: String, CaseIterable, Sendable {
    case camera
    case photos
    case fileAccess
    case notifications

    public var icon: String {
        switch self {
        case .camera: "camera"
        case .photos: "photo"
        case .fileAccess: "folder"
        case .notifications: "bell"
        }
    }
}

public struct PermissionStatus: Identifiable, Sendable {
    public let id = UUID()
    public let type: PermissionType
    public let granted: Bool
    public let description: String
    public let usage: String

    public init(type: PermissionType, granted: Bool, description: String, usage: String) {
        self.type = type
        self.granted = granted
        self.description = description
        self.usage = usage
    }
}

public enum DeletionType: String, CaseIterable, Codable, Sendable {
    case chatHistory
    case importData
    case interfaceEntries
    case coreEvents
    case trainingData
    case allData
    case exportHistory
    case searchHistory
    case analytics

    public var label: String {
        switch self {
        case .chatHistory: String(localized: "privacy.deletion.chat")
        case .importData: String(localized: "privacy.deletion.imports")
        case .interfaceEntries: String(localized: "privacy.deletion.interfaces")
        case .coreEvents: String(localized: "privacy.deletion.core")
        case .trainingData: String(localized: "privacy.deletion.training")
        case .allData: String(localized: "privacy.deletion.all")
        case .exportHistory: String(localized: "privacy.deletion.export")
        case .searchHistory: String(localized: "privacy.deletion.search")
        case .analytics: String(localized: "privacy.deletion.analytics")
        }
    }
}

public struct DeletionLogEntry: Codable, Identifiable, Sendable {
    public let id: UUID
    public let type: DeletionType
    public let details: String
    public let deletedAt: Date

    public init(type: DeletionType, details: String, deletedAt: Date) {
        self.id = UUID()
        self.type = type
        self.details = details
        self.deletedAt = deletedAt
    }
}

public struct DataRetentionPolicy: Identifiable, Sendable {
    public let id = UUID()
    public let dataType: String
    public let retention: String
    public let location: String
    public let encryption: Bool

    public init(dataType: String, retention: String, location: String, encryption: Bool) {
        self.dataType = dataType
        self.retention = retention
        self.location = location
        self.encryption = encryption
    }
}

public struct PrivacyDataSummary: Sendable {
    public let totalMessages: Int
    public let totalImports: Int
    public let totalHosts: Int
    public let totalInterfaces: Int
    public let totalCoreEvents: Int
    public let totalNodes: Int
    public let imagesInChat: Int
    public let networkAccess: Bool
    public let backgroundProcessing: Bool
    public let thirdPartySDKs: Bool
    public let advertising: Bool
    public let analytics: Bool
    public let dataSelling: Bool

    public var totalDataItems: Int {
        totalMessages + totalImports + totalHosts + totalInterfaces + totalCoreEvents + totalNodes
    }
}
