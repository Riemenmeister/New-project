import SwiftUI

public struct RefreshSettingsView: View {
    @Environment(AutoRefreshManager.self) private var refreshManager
    @Environment(AegisImportStore.self) private var importStore
    @Environment(AriaChatStore.self) private var chatStore
    @Environment(InterfaceShutdownStore.self) private var interfaceStore
    @Environment(AriaCoreStore.self) private var coreStore
    @Environment(NodeRPGStore.self) private var rpgStore
    @State private var refreshTrigger = false

    public init() {}

    public var body: some View {
        List {
            // MARK: - Auto Refresh Toggle
            Section(String(localized: "refresh.section.settings")) {
                Toggle(String(localized: "refresh.auto"), isOn: Binding(
                    get: { refreshManager.isAutoRefreshEnabled },
                    set: { refreshManager.setAutoRefreshEnabled($0) }
                ))
                .accessibilityHint(String(localized: "refresh.auto.hint"))

                if refreshManager.isAutoRefreshEnabled {
                    Picker(String(localized: "refresh.interval"), selection: Binding(
                        get: { refreshManager.refreshInterval },
                        set: { refreshManager.setRefreshInterval($0) }
                    )) {
                        ForEach(RefreshInterval.allCases) { interval in
                            Text(interval.label).tag(interval)
                        }
                    }
                    .accessibilityHint(String(localized: "refresh.interval.hint"))

                    LabeledContent(String(localized: "refresh.next"), value: refreshManager.formattedNextRefresh)
                }
            }

            // MARK: - Manual Refresh
            Section(String(localized: "refresh.section.manual")) {
                Button {
                    refreshManager.manualRefresh(
                        importStore: importStore,
                        chatStore: chatStore,
                        interfaceStore: interfaceStore,
                        coreStore: coreStore,
                        rpgStore: rpgStore,
                        onRefresh: { refreshTrigger.toggle() }
                    )
                } label: {
                    HStack {
                        Spacer()
                        Label(String(localized: "refresh.action"), systemImage: "arrow.clockwise")
                            .fontWeight(.semibold)
                        Spacer()
                    }
                }
                .disabled(refreshManager.isRefreshing)
            }

            // MARK: - Status
            Section(String(localized: "refresh.section.status")) {
                LabeledContent(String(localized: "refresh.status.last"), value: refreshManager.timeSinceLastRefresh)
                LabeledContent(String(localized: "refresh.status.count"), value: "\(refreshManager.refreshCount)")

                if refreshManager.isRefreshing {
                    HStack {
                        ProgressView()
                            .controlSize(.small)
                        Text(String(localized: "refresh.status.active"))
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // MARK: - History
            if !refreshManager.refreshHistory.isEmpty {
                Section(String(localized: "refresh.section.history")) {
                    ForEach(refreshManager.refreshHistory.prefix(10)) { entry in
                        HStack {
                            Image(systemName: entry.type == .auto ? "arrow.clockwise" : "hand.tap")
                                .foregroundStyle(entry.type == .auto ? .blue : .green)
                                .frame(width: 20)
                            VStack(alignment: .leading) {
                                Text(entry.type == .auto ? String(localized: "refresh.type.auto") : String(localized: "refresh.type.manual"))
                                    .font(.headline)
                                Text(entry.refreshedAt.formatted(.relative(presentation: .named)))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "refresh.title"))
        .accessibilityElement(children: .contain)
    }
}
