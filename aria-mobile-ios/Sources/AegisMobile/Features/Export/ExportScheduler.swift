import Foundation
import Observation

@MainActor
@Observable
public final class ExportScheduler {
    public private(set) var scheduledExports: [ScheduledExport] = []
    public private(set) var exportSchemas: [ExportSchema] = []
    public private(set) var exportQueue: [ExportQueueEntry] = []
    public private(set) var completedExports: [CompletedExport] = []
    public private(set) var isProcessing = false

    private let scheduledKey = "aegis_scheduled_exports_v1"
    private let schemasKey = "aegis_export_schemas_v1"
    private let queueKey = "aegis_export_queue_v1"
    private let completedKey = "aegis_completed_exports_v1"
    private let maxCompletedCount = 30

    public init() {
        scheduledExports = PersistenceHelper.loadOrDefault([ScheduledExport].self, forKey: scheduledKey, defaultValue: [])
        exportSchemas = PersistenceHelper.loadOrDefault([ExportSchema].self, forKey: schemasKey, defaultValue: [])
        exportQueue = PersistenceHelper.loadOrDefault([ExportQueueEntry].self, forKey: queueKey, defaultValue: [])
        completedExports = PersistenceHelper.loadOrDefault([CompletedExport].self, forKey: completedKey, defaultValue: [])
        loadDefaultSchemas()
    }

    // MARK: - Schemas

    private func loadDefaultSchemas() {
        if exportSchemas.isEmpty {
            exportSchemas = [
                ExportSchema(
                    id: "schema_full_csv",
                    name: String(localized: "exportschema.full.csv"),
                    format: .csv,
                    modules: [.chat, .imports, .interfaces, .core, .training, .tags],
                    includeMetadata: true,
                    isPreset: true
                ),
                ExportSchema(
                    id: "schema_full_json",
                    name: String(localized: "exportschema.full.json"),
                    format: .json,
                    modules: [.chat, .imports, .interfaces, .core, .training, .tags],
                    includeMetadata: true,
                    isPreset: true
                ),
                ExportSchema(
                    id: "schema_full_pdf",
                    name: String(localized: "exportschema.full.pdf"),
                    format: .pdf,
                    modules: [.chat, .imports, .interfaces, .core, .training, .tags],
                    includeMetadata: true,
                    isPreset: true
                ),
                ExportSchema(
                    id: "schema_chat_only",
                    name: String(localized: "exportschema.chat"),
                    format: .csv,
                    modules: [.chat],
                    includeMetadata: false,
                    isPreset: true
                ),
                ExportSchema(
                    id: "schema_imports_only",
                    name: String(localized: "exportschema.imports"),
                    format: .json,
                    modules: [.imports],
                    includeMetadata: false,
                    isPreset: true
                ),
                ExportSchema(
                    id: "schema_core_report",
                    name: String(localized: "exportschema.core"),
                    format: .pdf,
                    modules: [.core],
                    includeMetadata: true,
                    isPreset: true
                ),
            ]
            save()
        }
    }

    // MARK: - Scheduled Exports

    public func scheduleExport(name: String, schema: ExportSchema, frequency: ExportFrequency, startDate: Date) {
        let export = ScheduledExport(
            id: UUID().uuidString,
            name: name,
            schema: schema,
            frequency: frequency,
            startDate: startDate,
            nextRun: calculateNextRun(frequency: frequency, from: startDate),
            isEnabled: true,
            createdAt: Date()
        )
        scheduledExports.append(export)
        save()
    }

    public func updateScheduledExport(_ export: ScheduledExport, name: String, frequency: ExportFrequency, isEnabled: Bool) {
        if let index = scheduledExports.firstIndex(where: { $0.id == export.id }) {
            scheduledExports[index] = ScheduledExport(
                id: export.id,
                name: name,
                schema: export.schema,
                frequency: frequency,
                startDate: export.startDate,
                nextRun: calculateNextRun(frequency: frequency, from: export.startDate),
                isEnabled: isEnabled,
                createdAt: export.createdAt
            )
            save()
        }
    }

    public func deleteScheduledExport(_ export: ScheduledExport) {
        scheduledExports.removeAll { $0.id == export.id }
        save()
    }

    public func toggleScheduledExport(_ export: ScheduledExport) {
        if let index = scheduledExports.firstIndex(where: { $0.id == export.id }) {
            scheduledExports[index].isEnabled.toggle()
            save()
        }
    }

    private func calculateNextRun(frequency: ExportFrequency, from date: Date) -> Date {
        let calendar = Calendar.current
        switch frequency {
        case .daily:
            return calendar.date(byAdding: .day, value: 1, to: date) ?? date
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: 1, to: date) ?? date
        case .monthly:
            return calendar.date(byAdding: .month, value: 1, to: date) ?? date
        case .quarterly:
            return calendar.date(byAdding: .month, value: 3, to: date) ?? date
        }
    }

    public func processScheduledExports() {
        let now = Date()
        for i in scheduledExports.indices {
            guard scheduledExports[i].isEnabled else { continue }
            guard let nextRun = scheduledExports[i].nextRun, nextRun <= now else { continue }

            let entry = ExportQueueEntry(
                id: UUID().uuidString,
                schema: scheduledExports[i].schema,
                scheduledExportId: scheduledExports[i].id,
                queuedAt: now
            )
            exportQueue.append(entry)

            scheduledExports[i] = ScheduledExport(
                id: scheduledExports[i].id,
                name: scheduledExports[i].name,
                schema: scheduledExports[i].schema,
                frequency: scheduledExports[i].frequency,
                startDate: scheduledExports[i].startDate,
                nextRun: calculateNextRun(frequency: scheduledExports[i].frequency, from: now),
                isEnabled: scheduledExports[i].isEnabled,
                createdAt: scheduledExports[i].createdAt
            )
        }
        save()
    }

    // MARK: - Queue

    public func addToQueue(schema: ExportSchema) {
        let entry = ExportQueueEntry(
            id: UUID().uuidString,
            schema: schema,
            scheduledExportId: nil,
            queuedAt: Date()
        )
        exportQueue.append(entry)
        save()
    }

    public func removeFromQueue(_ entry: ExportQueueEntry) {
        exportQueue.removeAll { $0.id == entry.id }
        save()
    }

    public func clearQueue() {
        exportQueue.removeAll()
        save()
    }

    // MARK: - Execute

    public func executeExport(_ entry: ExportQueueEntry) async -> CompletedExport {
        isProcessing = true
        defer { isProcessing = false }

        let completed = CompletedExport(
            id: UUID().uuidString,
            schema: entry.schema,
            format: entry.schema.format,
            completedAt: Date(),
            status: .success,
            filePath: "exports/\(entry.schema.name)_\(Date().timeIntervalSince1970).\(entry.schema.format.rawValue)"
        )

        completedExports.insert(completed, at: 0)
        if completedExports.count > maxCompletedCount {
            completedExports = Array(completedExports.prefix(maxCompletedCount))
        }
        removeFromQueue(entry)
        save()

        return completed
    }

    // MARK: - Custom Schemas

    public func createSchema(name: String, format: ExportFormat, modules: [ExportModule], includeMetadata: Bool) {
        let schema = ExportSchema(
            id: UUID().uuidString,
            name: name,
            format: format,
            modules: modules,
            includeMetadata: includeMetadata,
            isPreset: false
        )
        exportSchemas.append(schema)
        save()
    }

    public func deleteSchema(_ schema: ExportSchema) {
        guard !schema.isPreset else { return }
        exportSchemas.removeAll { $0.id == schema.id }
        save()
    }

    // MARK: - Computed

    public var activeSchedulesCount: Int { scheduledExports.filter(\.isEnabled).count }
    public var queueCount: Int { exportQueue.count }
    public var completedCount: Int { completedExports.count }

    public func schemas(for format: ExportFormat) -> [ExportSchema] {
        exportSchemas.filter { $0.format == format }
    }

    // MARK: - Private

    private func save() {
        PersistenceHelper.save(scheduledExports, forKey: scheduledKey)
        PersistenceHelper.save(exportSchemas, forKey: schemasKey)
        PersistenceHelper.save(exportQueue, forKey: queueKey)
        PersistenceHelper.save(completedExports, forKey: completedKey)
    }
}


