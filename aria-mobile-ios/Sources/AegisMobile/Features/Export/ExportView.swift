import SwiftUI

public struct ExportView: View {
    @Environment(AegisImportStore.self) private var importStore
    @Environment(AriaChatStore.self) private var chatStore
    @Environment(InterfaceShutdownStore.self) private var interfaceStore
    @Environment(AriaCoreStore.self) private var coreStore
    @Environment(NodeRPGStore.self) private var rpgStore
    @Environment(TagManager.self) private var tagManager

    @State private var exportManager = ExportManager()
    @State private var selectedModule: ExportModule = .all
    @State private var selectedFormat: ExportFormat = .csv
    @State private var showShareSheet = false
    @State private var exportedURL: URL?

    public init() {}

    public var body: some View {
        List {
            // MARK: - Module Selection
            Section(String(localized: "export.section.module")) {
                ForEach(ExportModule.allCases) { module in
                    Button {
                        selectedModule = module
                    } label: {
                        HStack {
                            Label(module.label, systemImage: module.icon)
                            Spacer()
                            if selectedModule == module {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selectedModule == module ? .isSelected : [])
                }
            }

            // MARK: - Format Selection
            Section(String(localized: "export.section.format")) {
                ForEach(ExportFormat.allCases) { format in
                    Button {
                        selectedFormat = format
                    } label: {
                        HStack {
                            Label(format.label, systemImage: format.icon)
                            Spacer()
                            if selectedFormat == format {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.blue)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selectedFormat == format ? .isSelected : [])
                }
            }

            // MARK: - Preview
            Section(String(localized: "export.section.preview")) {
                LabeledContent(String(localized: "export.preview.module"), value: selectedModule.label)
                LabeledContent(String(localized: "export.preview.format"), value: selectedFormat.label)
                LabeledContent(String(localized: "export.preview.items"), value: "\(itemCount)")
            }

            // MARK: - Export Button
            Section {
                Button {
                    performExport()
                } label: {
                    HStack {
                        Spacer()
                        Label(String(localized: "export.action"), systemImage: "square.and.arrow.up")
                            .fontWeight(.semibold)
                        Spacer()
                    }
                }
                .disabled(exportManager.isInProgress || itemCount == 0)
            }

            // MARK: - History
            if !exportManager.exportHistory.isEmpty {
                Section(String(localized: "export.section.history")) {
                    ForEach(exportHistoryDisplay) { entry in
                        HStack {
                            Image(systemName: entry.format.icon)
                                .foregroundStyle(.secondary)
                                .frame(width: 20)
                            VStack(alignment: .leading) {
                                Text(entry.module.label)
                                    .font(.headline)
                                Text("\(entry.itemCount) \(String(localized: "export.history.items"))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(entry.exportedAt.formatted(.relative(presentation: .named)))
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "export.title"))
        .sheet(isPresented: $showShareSheet) {
            if let url = exportedURL {
                ShareSheetView(url: url)
            }
        }
        .alert(String(localized: "export.error"), isPresented: Binding(
            get: { exportManager.lastError != nil },
            set: { if !$0 { exportManager.lastError = nil } }
        )) {
            Button(String(localized: "common.ok"), role: .cancel) {}
        } message: {
            Text(exportManager.lastError ?? "")
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: - Helpers

    private var itemCount: Int {
        switch selectedModule {
        case .chat: chatStore.messages.count
        case .imports: importStore.totalHosts
        case .interfaces: interfaceStore.entries.count
        case .core: coreStore.interfaceEreignisse.count
        case .training: rpgStore.nodes.count
        case .tags: tagManager.tags.count
        case .all: chatStore.messages.count + importStore.totalHosts + interfaceStore.entries.count + coreStore.interfaceEreignisse.count + rpgStore.nodes.count
        }
    }

    private var exportHistoryDisplay: [ExportHistoryEntry] {
        Array(exportManager.exportHistory.prefix(10))
    }

    private func performExport() {
        let result = exportManager.export(
            module: selectedModule,
            format: selectedFormat,
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore,
            tagManager: tagManager
        )
        if let url = result.fileURL {
            exportedURL = url
            showShareSheet = true
        }
    }
}

// MARK: - Share Sheet

private struct ShareSheetView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
