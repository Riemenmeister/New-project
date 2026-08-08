import SwiftUI

public struct InterfaceShutdownView: View {
    @Environment(InterfaceShutdownStore.self) private var store
    @Environment(AriaCoreStore.self) private var coreStore

    public init() {}

    public var body: some View {
        @Bindable var store = store

        List {
            Section(String(localized: "interfaces.section.status")) {
                StatusBand(status: store.draft.status)
                Text(nextStep(for: store.draft.status))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section(String(localized: "interfaces.section.core")) {
                let signal = "\(store.draft.kind.rawValue) \(store.draft.toolName)"
                let ergebnis = coreStore.classifyInterfaceSignal(signal, manuellBestaetigt: store.draft.status == .manualConfirmed)
                Label(ergebnis.status.label, systemImage: "brain.head.profile")
                    .foregroundStyle(ergebnis.status.color)
                Text(ergebnis.grund)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                if !ergebnis.getroffeneRegeln.isEmpty {
                    Text("\(String(localized: "interfaces.rules"))\(ergebnis.getroffeneRegeln.joined(separator: ", "))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)

            Section(String(localized: "interfaces.section.connection")) {
                Picker(String(localized: "interfaces.type"), selection: $store.draft.kind) {
                    ForEach(InterfaceKind.allCases) { kind in
                        Text(kind.rawValue).tag(kind)
                    }
                }

                TextField(String(localized: "interfaces.toolplaceholder"), text: $store.draft.toolName)
                    .textInputAutocapitalization(.words)
            }

            Section(String(localized: "interfaces.section.checklist")) {
                Toggle(String(localized: "interfaces.check.software"), isOn: $store.draft.softwareDisconnected)
                    .accessibilityHint(String(localized: "accessibility.interfaces.check.software.hint"))
                Toggle(String(localized: "interfaces.check.port"), isOn: $store.draft.portReleased)
                    .accessibilityHint(String(localized: "accessibility.interfaces.check.port.hint"))
                Toggle(String(localized: "interfaces.check.os"), isOn: $store.draft.osAccessClear)
                    .accessibilityHint(String(localized: "accessibility.interfaces.check.os.hint"))
                Toggle(String(localized: "interfaces.check.physical"), isOn: $store.draft.physicallyDisconnected)
                    .accessibilityHint(String(localized: "accessibility.interfaces.check.physical.hint"))
                Toggle(String(localized: "interfaces.check.localdata"), isOn: $store.draft.localDataReadable)
                    .accessibilityHint(String(localized: "accessibility.interfaces.check.localdata.hint"))
                Toggle(String(localized: "interfaces.check.server"), isOn: $store.draft.toolingHealthy)
                    .accessibilityHint(String(localized: "accessibility.interfaces.check.server.hint"))
                Toggle(String(localized: "interfaces.check.fault"), isOn: $store.draft.unclearOrFault)
                    .foregroundStyle(.red)
                    .accessibilityHint(String(localized: "accessibility.interfaces.check.fault.hint"))
            }

            Section(String(localized: "interfaces.section.note")) {
                TextField(String(localized: "interfaces.notiz.placeholder"), text: $store.draft.notes, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section(String(localized: "interfaces.section.protocol")) {
                Button {
                    store.saveDraft()
                } label: {
                    Label(String(localized: "interfaces.save"), systemImage: "square.and.arrow.down")
                }
                .accessibilityHint(String(localized: "accessibility.interfaces.save.hint"))

                Button(role: .destructive) {
                    store.resetDraft()
                } label: {
                    Label(String(localized: "interfaces.clear"), systemImage: "xmark.circle")
                }
                .accessibilityHint(String(localized: "accessibility.interfaces.clear.hint"))
            }

            Section(String(localized: "interfaces.section.recent")) {
                if store.entries.isEmpty {
                    Text(String(localized: "interfaces.empty"))
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(store.entries.reversed()) { entry in
                        InterfaceEntryRow(entry: entry)
                    }

                    Button(role: .destructive) {
                        store.clearEntries()
                    } label: {
                        Label(String(localized: "interfaces.clearall"), systemImage: "trash")
                    }
                }
            }

            Section(String(localized: "interfaces.section.export")) {
                if store.entries.isEmpty {
                    Text(String(localized: "interfaces.export.empty"))
                        .foregroundStyle(.secondary)
                } else {
                    Text(store.analyticsJSONL)
                        .font(.caption.monospaced())
                        .textSelection(.enabled)
                        .lineLimit(6)

                    ShareLink(
                        item: store.analyticsJSONL,
                        subject: Text(String(localized: "interfaces.export.subject")),
                        message: Text(String(localized: "interfaces.export.message"))
                    ) {
                        Label(String(localized: "interfaces.export.share"), systemImage: "square.and.arrow.up")
                    }
                }
            }

            Section(String(localized: "interfaces.section.safety")) {
                Text(String(localized: "interfaces.safety.text"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle(String(localized: "tab.interfaces"))
    }

    private func nextStep(for status: InterfaceStatus) -> String {
        switch status {
        case .pending:
            String(localized: "interfaces.status.pending")
        case .softwareDisconnected:
            String(localized: "interfaces.status.disconnected")
        case .portReleased:
            String(localized: "interfaces.status.portreleased")
        case .physicalDisconnected:
            String(localized: "interfaces.status.physical")
        case .manualConfirmed:
            String(localized: "interfaces.status.confirmed")
        case .fault:
            String(localized: "interfaces.status.fault")
        }
    }
}

private struct StatusBand: View {
    let status: InterfaceStatus

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: iconName)
                .foregroundStyle(status.color)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(status.label)
                    .font(.headline)
                Text(status.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(status.label)")
    }

    private var iconName: String {
        switch status {
        case .pending: "hourglass"
        case .softwareDisconnected: "powerplug"
        case .portReleased: "checkmark.seal"
        case .physicalDisconnected: "cable.connector.slash"
        case .manualConfirmed: "checkmark.circle.fill"
        case .fault: "exclamationmark.triangle.fill"
        }
    }
}

private struct InterfaceEntryRow: View {
    let entry: InterfaceShutdownEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(entry.kind.rawValue)
                    .font(.headline)
                Spacer()
                Text(entry.status.label)
                    .font(.caption)
                    .foregroundStyle(entry.status.color)
            }

            if !entry.toolName.isEmpty {
                Text(entry.toolName)
                    .font(.subheadline)
            }

            Text(entry.status.rawValue)
                .font(.caption)
                .foregroundStyle(.secondary)

            if !entry.notes.isEmpty {
                Text(entry.notes)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(entry.kind.rawValue), \(entry.status.label)")
    }
}
