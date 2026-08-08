import SwiftUI
import UniformTypeIdentifiers

public struct BackupView: View {
    @Environment(AegisImportStore.self) private var importStore
    @Environment(AriaChatStore.self) private var chatStore
    @Environment(InterfaceShutdownStore.self) private var interfaceStore
    @Environment(AriaCoreStore.self) private var coreStore
    @Environment(NodeRPGStore.self) private var rpgStore
    @AppStorage("aegis_onboarding_complete") private var onboardingComplete = false
    @AppStorage("aegis_language") private var selectedLanguage = "de"

    @State private var backupManager = BackupManager()
    @State private var showRestoreConfirmation = false
    @State private var showImportPicker = false
    @State private var importedArchive: BackupArchive?
    @State private var showSuccessAlert = false
    @State private var successMessage = ""

    public init() {}

    public var body: some View {
        List {
            // MARK: - Current Data
            Section(String(localized: "backup.section.currentdata")) {
                DataSummaryRow(
                    icon: "tray.and.arrow.down",
                    title: String(localized: "backup.imports"),
                    count: importStore.bundles.count,
                    detail: "\(importStore.totalHosts) \(String(localized: "backup.hosts"))"
                )
                DataSummaryRow(
                    icon: "bubble.left.and.bubble.right",
                    title: String(localized: "backup.messages"),
                    count: chatStore.messages.count,
                    detail: "\(chatStore.messages.filter { $0.role == .user }.count) \(String(localized: "backup.usermessages"))"
                )
                DataSummaryRow(
                    icon: "cable.connector",
                    title: String(localized: "backup.interfaces"),
                    count: interfaceStore.entries.count,
                    detail: nil
                )
                DataSummaryRow(
                    icon: "brain.head.profile",
                    title: String(localized: "backup.coreevents"),
                    count: coreStore.interfaceEreignisse.count,
                    detail: String(localized: "backup.resonance") + ": \(coreStore.selectedResonanzStufe.rawValue)"
                )
                DataSummaryRow(
                    icon: "sparkles",
                    title: String(localized: "backup.rpg"),
                    count: rpgStore.nodes.count,
                    detail: "\(rpgStore.fortifiedCount) \(String(localized: "backup.fortified"))"
                )

                let totalItems = importStore.bundles.count + chatStore.messages.count + interfaceStore.entries.count + coreStore.interfaceEreignisse.count + rpgStore.nodes.count
                HStack {
                    Text(String(localized: "backup.total"))
                        .font(.headline)
                    Spacer()
                    Text("\(totalItems)")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.blue)
                }
                .accessibilityElement(children: .combine)
            }

            // MARK: - Export
            Section(String(localized: "backup.section.export")) {
                Button {
                    performExport()
                } label: {
                    Label(String(localized: "backup.export"), systemImage: "square.and.arrow.up")
                }
                .accessibilityHint(String(localized: "backup.export.hint"))

                if let lastDate = backupManager.lastBackupDate {
                    LabeledContent(
                        String(localized: "backup.lastexport"),
                        value: formatDate(lastDate)
                    )
                    LabeledContent(
                        String(localized: "backup.lastentries"),
                        value: "\(backupManager.lastBackupEntryCount)"
                    )
                }
            }

            // MARK: - Import
            Section(String(localized: "backup.section.import")) {
                Button {
                    showImportPicker = true
                } label: {
                    Label(String(localized: "backup.importfile"), systemImage: "square.and.arrow.down")
                }
                .accessibilityHint(String(localized: "backup.import.hint"))

                if let archive = importedArchive {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(String(localized: "backup.preview"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(archive.summary)
                            .font(.caption)
                        Text(String(localized: "backup.version") + ": \(archive.version)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(formatDate(archive.createdAt))
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        Button(String(localized: "backup.restore"), role: .destructive) {
                            showRestoreConfirmation = true
                        }
                        .accessibilityHint(String(localized: "backup.restore.hint"))
                    }
                }

                if let lastDate = backupManager.lastRestoreDate {
                    LabeledContent(
                        String(localized: "backup.lastrestore"),
                        value: formatDate(lastDate)
                    )
                }
            }

            // MARK: - Validation Issues
            if let archive = importedArchive {
                let issues = backupManager.validateArchive(archive)
                if !issues.isEmpty {
                    Section(String(localized: "backup.section.issues")) {
                        ForEach(issues) { issue in
                            Label(issue.description, systemImage: issue.isWarning ? "exclamationmark.triangle" : "xmark.circle")
                                .foregroundStyle(issue.isWarning ? .yellow : .red)
                        }
                    }
                }
            }

            // MARK: - Info
            Section(String(localized: "backup.section.info")) {
                Text(String(localized: "backup.info.text"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                LabeledContent(String(localized: "backup.format"), value: "AEGIS Archive v1.0")
                LabeledContent(String(localized: "backup.encoding"), value: "UTF-8 JSON")
            }
        }
        .navigationTitle(String(localized: "backup.title"))
        .fileImporter(
            isPresented: $showImportPicker,
            allowedContentTypes: [UTType.data]
        ) { result in
            handleImport(result)
        }
        .alert(String(localized: "backup.restore.confirm.title"), isPresented: $showRestoreConfirmation) {
            Button(String(localized: "common.cancel"), role: .cancel) {}
            Button(String(localized: "backup.restore.confirm.yes"), role: .destructive) {
                performRestore()
            }
        } message: {
            Text(String(localized: "backup.restore.confirm.message"))
        }
        .alert(successMessage, isPresented: $showSuccessAlert) {
            Button(String(localized: "common.ok"), role: .cancel) {}
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: - Actions

    private func performExport() {
        let archive = backupManager.createArchive(
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore,
            onboardingComplete: onboardingComplete,
            selectedLanguage: selectedLanguage
        )

        guard let url = try? backupManager.exportToTempFile(archive) else { return }

        successMessage = String(localized: "backup.export.success")
        showSuccessAlert = true
    }

    private func handleImport(_ result: Result<URL, Error>) {
        guard let url = try? result.get() else { return }
        guard let archive = try? backupManager.importFromURL(url) else {
            backupManager.lastError = String(localized: "backup.import.failed")
            return
        }
        importedArchive = archive
    }

    private func performRestore() {
        guard let archive = importedArchive else { return }
        backupManager.restore(
            archive,
            importStore: importStore,
            chatStore: chatStore,
            interfaceStore: interfaceStore,
            coreStore: coreStore,
            rpgStore: rpgStore
        )
        importedArchive = nil
        successMessage = String(localized: "backup.restore.success")
        showSuccessAlert = true
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Data Summary Row

private struct DataSummaryRow: View {
    let icon: String
    let title: String
    let count: Int
    let detail: String?

    var body: some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            if count > 0 {
                Text("\(count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if let detail {
                Text(detail)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(count)\(detail != nil ? ", \(detail!)" : "")")
    }
}
