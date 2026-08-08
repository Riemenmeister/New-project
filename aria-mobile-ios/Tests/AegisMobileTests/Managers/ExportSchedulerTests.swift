import XCTest
@testable import AegisMobile

@MainActor
final class ExportSchedulerTests: XCTestCase {

    // MARK: - ExportScheduler

    func testExportSchedulerInitialization() {
        let scheduler = ExportScheduler()
        XCTAssertFalse(scheduler.exportSchemas.isEmpty)
        XCTAssertEqual(scheduler.exportSchemas.count, 6)
    }

    func testDefaultSchemasLoaded() {
        let scheduler = ExportScheduler()
        XCTAssertGreaterThanOrEqual(scheduler.exportSchemas.count, 6)
    }

    func testScheduleExport() {
        let scheduler = ExportScheduler()
        let schema = scheduler.exportSchemas.first!
        scheduler.scheduleExport(name: "Test Export", schema: schema, frequency: .daily, startDate: Date())
        XCTAssertEqual(scheduler.scheduledExports.count, 1)
        XCTAssertEqual(scheduler.scheduledExports.first?.name, "Test Export")
    }

    func testDeleteScheduledExport() {
        let scheduler = ExportScheduler()
        let schema = scheduler.exportSchemas.first!
        scheduler.scheduleExport(name: "To Delete", schema: schema, frequency: .daily, startDate: Date())
        let export = scheduler.scheduledExports.first!
        scheduler.deleteScheduledExport(export)
        XCTAssertTrue(scheduler.scheduledExports.isEmpty)
    }

    func testToggleScheduledExport() {
        let scheduler = ExportScheduler()
        let schema = scheduler.exportSchemas.first!
        scheduler.scheduleExport(name: "Toggle", schema: schema, frequency: .daily, startDate: Date())
        let export = scheduler.scheduledExports.first!
        scheduler.toggleScheduledExport(export)
        XCTAssertFalse(scheduler.scheduledExports.first?.isEnabled ?? true)
    }

    func testActiveSchedulesCount() {
        let scheduler = ExportScheduler()
        let schema = scheduler.exportSchemas.first!
        scheduler.scheduleExport(name: "Active", schema: schema, frequency: .daily, startDate: Date())
        XCTAssertEqual(scheduler.activeSchedulesCount, 1)
    }

    func testAddToQueue() {
        let scheduler = ExportScheduler()
        let schema = scheduler.exportSchemas.first!
        scheduler.addToQueue(schema: schema)
        XCTAssertEqual(scheduler.queueCount, 1)
    }

    func testClearQueue() {
        let scheduler = ExportScheduler()
        let schema = scheduler.exportSchemas.first!
        scheduler.addToQueue(schema: schema)
        scheduler.clearQueue()
        XCTAssertEqual(scheduler.queueCount, 0)
    }

    func testCreateSchema() {
        let scheduler = ExportScheduler()
        let initialCount = scheduler.exportSchemas.count
        scheduler.createSchema(name: "Custom", format: .csv, modules: [.chat], includeMetadata: false)
        XCTAssertEqual(scheduler.exportSchemas.count, initialCount + 1)
    }

    func testDeleteCustomSchema() {
        let scheduler = ExportScheduler()
        scheduler.createSchema(name: "ToDelete", format: .json, modules: [.chat], includeMetadata: false)
        let schema = scheduler.exportSchemas.last!
        scheduler.deleteSchema(schema)
        XCTAssertFalse(scheduler.exportSchemas.contains(where: { $0.id == schema.id }))
    }

    func testCannotDeletePresetSchema() {
        let scheduler = ExportScheduler()
        let preset = scheduler.exportSchemas.first!
        scheduler.deleteSchema(preset)
        XCTAssertTrue(scheduler.exportSchemas.contains(where: { $0.id == preset.id }))
    }

    func testSchemasForFormat() {
        let scheduler = ExportScheduler()
        let csvSchemas = scheduler.schemas(for: .csv)
        XCTAssertFalse(csvSchemas.isEmpty)
        for schema in csvSchemas {
            XCTAssertEqual(schema.format, .csv)
        }
    }

    // MARK: - ScheduledExport

    func testScheduledExportProperties() {
        let schema = ExportSchema(id: "s1", name: "Test", format: .csv, modules: [.chat], includeMetadata: false, isPreset: true)
        let export = ScheduledExport(
            id: "e1", name: "Test", schema: schema, frequency: .daily,
            startDate: Date(), nextRun: Date(), isEnabled: true, createdAt: Date()
        )
        XCTAssertEqual(export.id, "e1")
        XCTAssertEqual(export.name, "Test")
        XCTAssertEqual(export.frequency, .daily)
        XCTAssertTrue(export.isEnabled)
    }

    func testScheduledExportCodable() throws {
        let schema = ExportSchema(id: "s1", name: "Test", format: .csv, modules: [.chat], includeMetadata: false, isPreset: true)
        let export = ScheduledExport(
            id: "e1", name: "Test", schema: schema, frequency: .weekly,
            startDate: Date(), nextRun: nil, isEnabled: false, createdAt: Date()
        )
        let data = try JSONEncoder().encode(export)
        let decoded = try JSONDecoder().decode(ScheduledExport.self, from: data)
        XCTAssertEqual(decoded.id, export.id)
        XCTAssertEqual(decoded.frequency, .weekly)
    }

    // MARK: - ExportFrequency

    func testExportFrequencyRawValues() {
        XCTAssertEqual(ExportFrequency.daily.rawValue, "daily")
        XCTAssertEqual(ExportFrequency.weekly.rawValue, "weekly")
        XCTAssertEqual(ExportFrequency.monthly.rawValue, "monthly")
        XCTAssertEqual(ExportFrequency.quarterly.rawValue, "quarterly")
    }

    func testExportFrequencyLabels() {
        XCTAssertFalse(ExportFrequency.daily.label.isEmpty)
        XCTAssertFalse(ExportFrequency.weekly.label.isEmpty)
        XCTAssertFalse(ExportFrequency.monthly.label.isEmpty)
        XCTAssertFalse(ExportFrequency.quarterly.label.isEmpty)
    }

    func testExportFrequencyIcons() {
        XCTAssertFalse(ExportFrequency.daily.icon.isEmpty)
        XCTAssertFalse(ExportFrequency.weekly.icon.isEmpty)
        XCTAssertFalse(ExportFrequency.monthly.icon.isEmpty)
        XCTAssertFalse(ExportFrequency.quarterly.icon.isEmpty)
    }

    func testExportFrequencyAllCases() {
        XCTAssertEqual(ExportFrequency.allCases.count, 4)
    }

    // MARK: - ExportSchema

    func testExportSchemaProperties() {
        let schema = ExportSchema(id: "s1", name: "Test", format: .json, modules: [.chat, .imports], includeMetadata: true, isPreset: false)
        XCTAssertEqual(schema.id, "s1")
        XCTAssertEqual(schema.name, "Test")
        XCTAssertEqual(schema.format, .json)
        XCTAssertEqual(schema.modules.count, 2)
        XCTAssertTrue(schema.includeMetadata)
        XCTAssertFalse(schema.isPreset)
    }

    func testExportSchemaCodable() throws {
        let schema = ExportSchema(id: "s1", name: "Test", format: .pdf, modules: [.core], includeMetadata: true, isPreset: true)
        let data = try JSONEncoder().encode(schema)
        let decoded = try JSONDecoder().decode(ExportSchema.self, from: data)
        XCTAssertEqual(decoded.format, .pdf)
    }

    // MARK: - ExportFormat

    func testExportFormatRawValues() {
        XCTAssertEqual(ExportFormat.csv.rawValue, "csv")
        XCTAssertEqual(ExportFormat.json.rawValue, "json")
        XCTAssertEqual(ExportFormat.pdf.rawValue, "pdf")
    }

    func testExportFormatLabels() {
        XCTAssertEqual(ExportFormat.csv.label, "CSV")
        XCTAssertEqual(ExportFormat.json.label, "JSON")
        XCTAssertEqual(ExportFormat.pdf.label, "PDF")
    }

    func testExportFormatAllCases() {
        XCTAssertEqual(ExportFormat.allCases.count, 3)
    }

    // MARK: - ExportModule

    func testExportModuleRawValues() {
        XCTAssertEqual(ExportModule.chat.rawValue, "chat")
        XCTAssertEqual(ExportModule.imports.rawValue, "imports")
        XCTAssertEqual(ExportModule.interfaces.rawValue, "interfaces")
        XCTAssertEqual(ExportModule.core.rawValue, "core")
        XCTAssertEqual(ExportModule.training.rawValue, "training")
        XCTAssertEqual(ExportModule.tags.rawValue, "tags")
    }

    func testExportModuleLabels() {
        XCTAssertFalse(ExportModule.chat.label.isEmpty)
        XCTAssertFalse(ExportModule.imports.label.isEmpty)
        XCTAssertFalse(ExportModule.interfaces.label.isEmpty)
        XCTAssertFalse(ExportModule.core.label.isEmpty)
        XCTAssertFalse(ExportModule.training.label.isEmpty)
        XCTAssertFalse(ExportModule.tags.label.isEmpty)
    }

    func testExportModuleAllCases() {
        XCTAssertEqual(ExportModule.allCases.count, 6)
    }

    // MARK: - ExportQueueEntry

    func testExportQueueEntryProperties() {
        let schema = ExportSchema(id: "s1", name: "Test", format: .csv, modules: [.chat], includeMetadata: false, isPreset: true)
        let entry = ExportQueueEntry(id: "q1", schema: schema, scheduledExportId: "e1", queuedAt: Date())
        XCTAssertEqual(entry.id, "q1")
        XCTAssertEqual(entry.scheduledExportId, "e1")
    }

    // MARK: - CompletedExport

    func testCompletedExportProperties() {
        let schema = ExportSchema(id: "s1", name: "Test", format: .csv, modules: [.chat], includeMetadata: false, isPreset: true)
        let completed = CompletedExport(id: "c1", schema: schema, format: .csv, completedAt: Date(), status: .success, filePath: "/path/file.csv")
        XCTAssertEqual(completed.status, .success)
        XCTAssertEqual(completed.filePath, "/path/file.csv")
    }

    // MARK: - ExportStatus

    func testExportStatusRawValues() {
        XCTAssertEqual(ExportStatus.success.rawValue, "success")
        XCTAssertEqual(ExportStatus.failed.rawValue, "failed")
        XCTAssertEqual(ExportStatus.pending.rawValue, "pending")
    }

    func testExportStatusLabels() {
        XCTAssertFalse(ExportStatus.success.label.isEmpty)
        XCTAssertFalse(ExportStatus.failed.label.isEmpty)
        XCTAssertFalse(ExportStatus.pending.label.isEmpty)
    }

    // MARK: - Process Scheduled

    func testProcessScheduledExports() {
        let scheduler = ExportScheduler()
        let schema = scheduler.exportSchemas.first!
        scheduler.scheduleExport(name: "Process Test", schema: schema, frequency: .daily, startDate: Date().addingTimeInterval(-86400))
        scheduler.processScheduledExports()
        XCTAssertGreaterThan(scheduler.exportQueue.count, 0)
    }
}
