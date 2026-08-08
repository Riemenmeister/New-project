import SwiftUI
import UniformTypeIdentifiers

public struct ImportView: View {
    @Environment(AegisImportStore.self) private var store
    @Environment(NotificationManager.self) private var notificationManager
    @State private var importerPresented = false
    @State private var selectedSource: AegisSource = .localFile
    @State private var showResetConfirm = false
    @State private var importSuccess = false
    @State private var lastImportSummary = ""

    public init() {}

    public var body: some View {
        List {
            Section(String(localized: "import.section.manual")) {
                Picker(String(localized: "import.source"), selection: $selectedSource) {
                    ForEach(AegisSource.allCases.filter { $0 != .unclear }) { source in
                        Text(source.label).tag(source)
                    }
                }
                .accessibilityLabel(String(localized: "accessibility.import.source"))

                Button {
                    importerPresented = true
                } label: {
                    Label(String(localized: "import.selectfile"), systemImage: "doc.badge.plus")
                }
                .accessibilityHint(String(localized: "accessibility.import.selectfile.hint"))
            }

            if let error = store.lastError {
                Section(String(localized: "import.section.error")) {
                    Text(error)
                        .foregroundStyle(.red)
                }
            }

            if importSuccess {
                Section(String(localized: "import.section.success")) {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                        Text(lastImportSummary)
                    }
                }
            }

            Section(String(localized: "import.section.stats")) {
                LabeledContent(String(localized: "import.count"), value: "\(store.bundles.count)")
                LabeledContent(String(localized: "import.hoststotal"), value: "\(store.totalHosts)")
                LabeledContent(String(localized: "import.alertstotal"), value: "\(store.totalAlerts)")
            }

            Section(String(localized: "import.section.history")) {
                if store.bundles.isEmpty {
                    ContentUnavailableView(
                        String(localized: "import.empty"),
                        systemImage: "tray",
                        description: Text(String(localized: "import.empty.description"))
                    )
                } else {
                    ForEach(store.bundles) { bundle in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(bundle.sourceName)
                                    .font(.headline)
                                Spacer()
                                Button {
                                    store.removeBundle(id: bundle.id)
                                } label: {
                                    Image(systemName: "trash")
                                        .foregroundStyle(.red)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(String(localized: "accessibility.import.delete"))
                                .accessibilityHint("\(bundle.sourceName)")
                            }
                            Text("\(bundle.hosts.count) Hosts, \(bundle.baselines.count) Baselines, \(bundle.predictiveAlerts.count) \(String(localized: "import.hints"))")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            Text("\(String(localized: "import.sourceprefix"))\(bundle.source.rawValue)")
                                .font(.caption)
                                .foregroundStyle(bundle.source == .unclear ? .orange : .green)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }

            Section(String(localized: "import.section.workbench")) {
                if store.bundles.count >= 2 {
                    NavigationLink {
                        MergeView()
                    } label: {
                        Label(String(localized: "import.merge"), systemImage: "arrow.triangle.merge")
                    }
                    .accessibilityHint(String(localized: "accessibility.import.merge.hint"))
                }

                Button(role: .destructive) {
                    showResetConfirm = true
                } label: {
                    Label(String(localized: "import.clearall"), systemImage: "trash")
                }
                .disabled(store.bundles.isEmpty)
            }

            Section(String(localized: "import.section.export")) {
                if store.bundles.isEmpty {
                    Text(String(localized: "import.export.empty"))
                        .foregroundStyle(.secondary)
                } else {
                    ShareLink(
                        item: store.hostsCSVExport,
                        subject: Text(String(localized: "import.export.hosts.subject")),
                        message: Text(String(localized: "import.export.hosts.message"))
                    ) {
                        Label(String(localized: "import.export.hosts"), systemImage: "square.and.arrow.up")
                    }
                    .accessibilityHint(String(localized: "accessibility.import.export.hint"))

                    ShareLink(
                        item: store.alertsCSVExport,
                        subject: Text(String(localized: "import.export.alerts.subject")),
                        message: Text(String(localized: "import.export.alerts.message"))
                    ) {
                        Label(String(localized: "import.export.alerts"), systemImage: "square.and.arrow.up")
                    }
                    .accessibilityHint(String(localized: "accessibility.import.export.hint"))

                    ShareLink(
                        item: store.jsonExport,
                        subject: Text(String(localized: "import.export.json.subject")),
                        message: Text(String(localized: "import.export.json.message"))
                    ) {
                        Label(String(localized: "import.export.json"), systemImage: "square.and.arrow.up")
                    }
                    .accessibilityHint(String(localized: "accessibility.import.export.hint"))
                }
            }
        }
        .navigationTitle(String(localized: "tab.import"))
        .fileImporter(
            isPresented: $importerPresented,
            allowedContentTypes: [.json, .plainText, .text, .html],
            allowsMultipleSelection: false
        ) { result in
            handleImport(result)
        }
        .alert(String(localized: "import.clearall.confirm"), isPresented: $showResetConfirm) {
            Button(String(localized: "common.cancel"), role: .cancel) {}
            Button(String(localized: "import.clearall.button"), role: .destructive) {
                store.resetLocalImports()
            }
        } message: {
            Text(String(localized: "import.clearall.message"))
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        do {
            guard let url = try result.get().first else { return }
            guard url.startAccessingSecurityScopedResource() else {
                store.importText("", sourceName: url.lastPathComponent, source: .unclear)
                return
            }
            defer { url.stopAccessingSecurityScopedResource() }

            let text = try String(contentsOf: url, encoding: .utf8)
            store.importText(text, sourceName: url.lastPathComponent, source: selectedSource)

            if store.lastError == nil {
                importSuccess = true
                lastImportSummary = "\(url.lastPathComponent) \(String(localized: "import.imported"))"
                notificationManager.sendImportCompleted(hostCount: store.latestHosts.count)
            }
        } catch {
            store.importText("", sourceName: "Import", source: .unclear)
        }
    }
}
