import Foundation

// MARK: - ExportModule (unified)

public enum ExportModule: String, CaseIterable, Codable, Identifiable, Sendable {
    case chat
    case imports
    case interfaces
    case core
    case training
    case tags
    case all

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .chat: String(localized: "tab.chat")
        case .imports: String(localized: "tab.import")
        case .interfaces: String(localized: "tab.interfaces")
        case .core: String(localized: "tab.ariacore")
        case .training: String(localized: "tab.training")
        case .tags: String(localized: "exportmodule.tags")
        case .all: String(localized: "export.module.all")
        }
    }

    public var icon: String {
        switch self {
        case .chat: "bubble.left.and.bubble.right"
        case .imports: "tray.and.arrow.down"
        case .interfaces: "cable.connector"
        case .core: "brain.head.profile"
        case .training: "sparkles"
        case .tags: "tag"
        case .all: "square.grid.2x2"
        }
    }
}

// MARK: - ExportFormat (unified)

public enum ExportFormat: String, CaseIterable, Codable, Identifiable, Sendable {
    case csv
    case json
    case pdf

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .csv: "CSV"
        case .json: "JSON"
        case .pdf: "PDF"
        }
    }

    public var icon: String {
        switch self {
        case .csv: "doc.text"
        case .json: "doc.text"
        case .pdf: "doc.richtext"
        }
    }
}

// MARK: - ExportResult

public struct ExportResult: Sendable {
    public let fileURL: URL?
    public let itemCount: Int
    public let error: String?
}

// MARK: - ExportHistoryEntry

public struct ExportHistoryEntry: Codable, Identifiable, Sendable {
    public let id: UUID
    public let module: ExportModule
    public let format: ExportFormat
    public let itemCount: Int
    public let exportedAt: Date

    public init(module: ExportModule, format: ExportFormat, itemCount: Int, exportedAt: Date) {
        self.id = UUID()
        self.module = module
        self.format = format
        self.itemCount = itemCount
        self.exportedAt = exportedAt
    }
}

// MARK: - ExportFrequency

public enum ExportFrequency: String, CaseIterable, Codable, Sendable {
    case daily
    case weekly
    case monthly
    case quarterly

    public var label: String {
        switch self {
        case .daily: String(localized: "exportschedule.daily")
        case .weekly: String(localized: "exportschedule.weekly")
        case .monthly: String(localized: "exportschedule.monthly")
        case .quarterly: String(localized: "exportschedule.quarterly")
        }
    }

    public var icon: String {
        switch self {
        case .daily: "calendar"
        case .weekly: "calendar.badge.clock"
        case .monthly: "calendar.badge.plus"
        case .quarterly: "calendar.badge.exclamationmark"
        }
    }
}

// MARK: - ExportSchema

public struct ExportSchema: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let format: ExportFormat
    public let modules: [ExportModule]
    public let includeMetadata: Bool
    public let isPreset: Bool

    public init(id: String, name: String, format: ExportFormat, modules: [ExportModule], includeMetadata: Bool, isPreset: Bool) {
        self.id = id
        self.name = name
        self.format = format
        self.modules = modules
        self.includeMetadata = includeMetadata
        self.isPreset = isPreset
    }
}

// MARK: - ScheduledExport

public struct ScheduledExport: Codable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let schema: ExportSchema
    public let frequency: ExportFrequency
    public let startDate: Date
    public var nextRun: Date?
    public var isEnabled: Bool
    public let createdAt: Date

    public init(id: String, name: String, schema: ExportSchema, frequency: ExportFrequency, startDate: Date, nextRun: Date?, isEnabled: Bool, createdAt: Date) {
        self.id = id
        self.name = name
        self.schema = schema
        self.frequency = frequency
        self.startDate = startDate
        self.nextRun = nextRun
        self.isEnabled = isEnabled
        self.createdAt = createdAt
    }
}

// MARK: - ExportQueueEntry

public struct ExportQueueEntry: Codable, Identifiable, Sendable {
    public let id: String
    public let schema: ExportSchema
    public let scheduledExportId: String?
    public let queuedAt: Date

    public init(id: String, schema: ExportSchema, scheduledExportId: String?, queuedAt: Date) {
        self.id = id
        self.schema = schema
        self.scheduledExportId = scheduledExportId
        self.queuedAt = queuedAt
    }
}

// MARK: - CompletedExport

public struct CompletedExport: Codable, Identifiable, Sendable {
    public let id: String
    public let schema: ExportSchema
    public let format: ExportFormat
    public let completedAt: Date
    public let status: ExportStatus
    public let filePath: String

    public init(id: String, schema: ExportSchema, format: ExportFormat, completedAt: Date, status: ExportStatus, filePath: String) {
        self.id = id
        self.schema = schema
        self.format = format
        self.completedAt = completedAt
        self.status = status
        self.filePath = filePath
    }
}

// MARK: - ExportStatus

public enum ExportStatus: String, Codable, Sendable {
    case success
    case failed
    case pending

    public var label: String {
        switch self {
        case .success: String(localized: "exportstatus.success")
        case .failed: String(localized: "exportstatus.failed")
        case .pending: String(localized: "exportstatus.pending")
        }
    }
}
