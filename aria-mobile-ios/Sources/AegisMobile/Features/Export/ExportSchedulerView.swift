import SwiftUI

public struct ExportSchedulerView: View {
    @Environment(ExportScheduler.self) private var scheduler
    @State private var showScheduleSheet = false
    @State private var showSchemaSheet = false

    public init() {}

    public var body: some View {
        List {
            Section(String(localized: "exportscheduler.section.stats")) {
                HStack {
                    StatTile(title: String(localized: "exportscheduler.stats.scheduled"), value: "\(scheduler.activeSchedulesCount)", icon: "calendar")
                    StatTile(title: String(localized: "exportscheduler.stats.queue"), value: "\(scheduler.queueCount)", icon: "tray.full")
                    StatTile(title: String(localized: "exportscheduler.stats.completed"), value: "\(scheduler.completedCount)", icon: "checkmark.circle")
                }
            }

            Section(String(localized: "exportscheduler.section.scheduled")) {
                if scheduler.scheduledExports.isEmpty {
                    Text(String(localized: "exportscheduler.scheduled.empty"))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(scheduler.scheduledExports) { export in
                        ScheduledExportRow(export: export)
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            scheduler.deleteScheduledExport(scheduler.scheduledExports[index])
                        }
                    }
                }

                Button {
                    showScheduleSheet = true
                } label: {
                    Label(String(localized: "exportscheduler.schedule.create"), systemImage: "plus")
                }
            }

            Section(String(localized: "exportscheduler.section.schemas")) {
                ForEach(scheduler.exportSchemas) { schema in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(schema.name)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            HStack {
                                Text(schema.format.label)
                                    .font(.caption)
                                    .foregroundStyle(.blue)
                                Text("\(schema.modules.count) \(String(localized: "exportscheduler.modules"))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        if schema.isPreset {
                            Text(String(localized: "exportscheduler.preset"))
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Button {
                    showSchemaSheet = true
                } label: {
                    Label(String(localized: "exportscheduler.schema.create"), systemImage: "plus")
                }
            }

            if !scheduler.exportQueue.isEmpty {
                Section(String(localized: "exportscheduler.section.queue")) {
                    ForEach(scheduler.exportQueue) { entry in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(entry.schema.name)
                                    .font(.subheadline)
                                Text(entry.queuedAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button {
                                Task {
                                    _ = await scheduler.executeExport(entry)
                                }
                            } label: {
                                Image(systemName: "play.circle.fill")
                                    .foregroundStyle(.green)
                            }
                            .buttonStyle(.plain)
                            .disabled(scheduler.isProcessing)
                        }
                    }

                    Button(String(localized: "exportscheduler.queue.clear")) {
                        scheduler.clearQueue()
                    }
                    .foregroundStyle(.red)
                }
            }

            if !scheduler.completedExports.isEmpty {
                Section(String(localized: "exportscheduler.section.history")) {
                    ForEach(scheduler.completedExports.prefix(10)) { export in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(export.schema.name)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Spacer()
                                Text(export.status.label)
                                    .font(.caption)
                                    .foregroundStyle(export.status == .success ? .green : .red)
                            }
                            HStack {
                                Text(export.format.label)
                                    .font(.caption)
                                    .foregroundStyle(.blue)
                                Text(export.completedAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "exportscheduler.title"))
        .sheet(isPresented: $showScheduleSheet) {
            ScheduleExportSheet()
        }
        .sheet(isPresented: $showSchemaSheet) {
            CreateSchemaSheet()
        }
    }
}

// MARK: - Scheduled Export Row

private struct ScheduledExportRow: View {
    let export: ScheduledExport
    @Environment(ExportScheduler.self) private var scheduler

    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(export.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                HStack {
                    Label(export.frequency.label, systemImage: export.frequency.icon)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(export.schema.format.label)
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
                if let nextRun = export.nextRun {
                    Text(String(localized: "exportscheduler.nextrun: \(nextRun.formatted(date: .abbreviated, time: .shortened))"))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            Spacer()
            Toggle("", isOn: Binding(
                get: { export.isEnabled },
                set: { _ in scheduler.toggleScheduledExport(export) }
            ))
            .labelsHidden()
            .tint(.green)
        }
    }
}

// MARK: - Schedule Export Sheet

private struct ScheduleExportSheet: View {
    @Environment(ExportScheduler.self) private var scheduler
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var selectedSchemaIndex = 0
    @State private var frequency: ExportFrequency = .daily
    @State private var startDate = Date()

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "exportscheduler.schedule.name")) {
                    TextField(String(localized: "exportscheduler.schedule.name.placeholder"), text: $name)
                }

                Section(String(localized: "exportscheduler.schedule.schema")) {
                    Picker(String(localized: "exportscheduler.schedule.schema"), selection: $selectedSchemaIndex) {
                        ForEach(0..<scheduler.exportSchemas.count, id: \.self) { index in
                            Text(scheduler.exportSchemas[index].name).tag(index)
                        }
                    }
                }

                Section(String(localized: "exportscheduler.schedule.frequency")) {
                    Picker(String(localized: "exportscheduler.schedule.frequency"), selection: $frequency) {
                        ForEach(ExportFrequency.allCases) { freq in
                            Label(freq.label, systemImage: freq.icon).tag(freq)
                        }
                    }
                    .pickerStyle(.inline)
                }

                Section(String(localized: "exportscheduler.schedule.start")) {
                    DatePicker(String(localized: "exportscheduler.schedule.start"), selection: $startDate, displayedComponents: .date)
                }
            }
            .navigationTitle(String(localized: "exportscheduler.schedule.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "common.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "exportscheduler.schedule.save")) {
                        let schema = scheduler.exportSchemas[selectedSchemaIndex]
                        scheduler.scheduleExport(name: name, schema: schema, frequency: frequency, startDate: startDate)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

// MARK: - Create Schema Sheet

private struct CreateSchemaSheet: View {
    @Environment(ExportScheduler.self) private var scheduler
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var format: ExportFormat = .csv
    @State private var selectedModules: Set<ExportModule> = [.chat]
    @State private var includeMetadata = true

    var body: some View {
        NavigationStack {
            Form {
                Section(String(localized: "exportscheduler.schema.name")) {
                    TextField(String(localized: "exportscheduler.schema.name.placeholder"), text: $name)
                }

                Section(String(localized: "exportscheduler.schema.format")) {
                    Picker(String(localized: "exportscheduler.schema.format"), selection: $format) {
                        ForEach(ExportFormat.allCases) { fmt in
                            Text(fmt.label).tag(fmt)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section(String(localized: "exportscheduler.schema.modules")) {
                    ForEach(ExportModule.allCases) { module in
                        Button {
                            if selectedModules.contains(module) {
                                selectedModules.remove(module)
                            } else {
                                selectedModules.insert(module)
                            }
                        } label: {
                            HStack {
                                Text(module.label)
                                Spacer()
                                if selectedModules.contains(module) {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.blue)
                                }
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }

                Section {
                    Toggle(String(localized: "exportscheduler.schema.metadata"), isOn: $includeMetadata)
                }
            }
            .navigationTitle(String(localized: "exportscheduler.schema.title"))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "common.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "exportscheduler.schema.save")) {
                        scheduler.createSchema(name: name, format: format, modules: Array(selectedModules), includeMetadata: includeMetadata)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || selectedModules.isEmpty)
                }
            }
        }
    }
}
