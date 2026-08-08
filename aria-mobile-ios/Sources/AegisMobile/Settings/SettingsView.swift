import SwiftUI

public struct SettingsView: View {
    @Environment(AegisImportStore.self) private var store
    @Environment(AriaChatStore.self) private var chat
    @Environment(InterfaceShutdownStore.self) private var interfaceStore
    @Environment(AriaCoreStore.self) private var coreStore
    @Environment(NodeRPGStore.self) private var rpgStore
    @Environment(ThemeManager.self) private var theme
    @Environment(PrivacyManager.self) private var privacy
    @State private var showSafetyDetails = true
    @State private var showFullResetConfirmation = false
    @State private var showStorageDetails = false
    @State private var appReviewHelper = AppReviewHelper()
    @AppStorage("aegis_onboarding_complete") private var onboardingComplete = false
    @AppStorage("aegis_language") private var selectedLanguage = "de"

    public init() {}

    public var body: some View {
        List {
            // MARK: - App Info
            Section(String(localized: "settings.section.appinfo")) {
                LabeledContent(String(localized: "settings.version"), value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?")
                LabeledContent(String(localized: "settings.build"), value: Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?")
                LabeledContent(String(localized: "settings.platform"), value: "iOS 17+")
                LabeledContent(String(localized: "settings.bundlename"), value: Bundle.main.bundleIdentifier ?? "unknown")
            }

            // MARK: - Language
            Section(String(localized: "settings.section.language")) {
                Picker(String(localized: "settings.language"), selection: $selectedLanguage) {
                    Text("Deutsch").tag("de")
                    Text("English").tag("en")
                }
                .pickerStyle(.segmented)
                .accessibilityLabel(String(localized: "accessibility.settings.language"))
                .accessibilityHint(String(localized: "accessibility.settings.language.hint"))
                Text(String(localized: "settings.language.hint"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            // MARK: - Theme
            Section(String(localized: "settings.section.theme")) {
                NavigationLink {
                    ThemeView()
                } label: {
                    HStack {
                        Label(String(localized: "settings.theme"), systemImage: "paintbrush")
                        Spacer()
                        Text(theme.accentColor.label)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .accessibilityHint(String(localized: "accessibility.settings.theme.hint"))
            }

            // MARK: - Dashboard
            Section(String(localized: "settings.section.dashboard")) {
                NavigationLink {
                    DashboardConfigView()
                } label: {
                    Label(String(localized: "settings.dashboard"), systemImage: "rectangle.grid.2x2")
                }
                .accessibilityHint(String(localized: "accessibility.settings.dashboard.hint"))
            }

            // MARK: - Source Status
            Section(String(localized: "settings.section.sourcestatus")) {
                LabeledContent(String(localized: "settings.currentsource"), value: store.sourceStatus.rawValue)
                LabeledContent(String(localized: "settings.imports"), value: "\(store.bundles.count)")
                LabeledContent(String(localized: "settings.hoststotal"), value: "\(store.totalHosts)")
                LabeledContent(String(localized: "settings.alertstotal"), value: "\(store.totalAlerts)")
            }

            // MARK: - Safety Rules
            Section(String(localized: "settings.section.safety")) {
                Toggle(String(localized: "settings.showdetails"), isOn: $showSafetyDetails)
                    .accessibilityHint(String(localized: "accessibility.settings.safety.hint"))
                if showSafetyDetails {
                    SafetyRuleRow(title: String(localized: "settings.safety.nopolling"), systemImage: "timer")
                    SafetyRuleRow(title: String(localized: "settings.safety.noremote"), systemImage: "network.slash")
                    SafetyRuleRow(title: String(localized: "settings.safety.nousb"), systemImage: "cable.connector.slash")
                    SafetyRuleRow(title: String(localized: "settings.safety.noalerts"), systemImage: "bell.slash")
                    SafetyRuleRow(title: String(localized: "settings.safety.nodevice"), systemImage: "hand.raised")
                    SafetyRuleRow(title: String(localized: "settings.safety.unconfirmed"), systemImage: "questionmark.circle")
                }
            }

            // MARK: - Autonomy Guard
            Section(String(localized: "settings.section.autonomy")) {
                if let result = coreStore.lastAutonomyResult {
                    LabeledContent(String(localized: "settings.lastcheck"), value: result.entscheidung.label)
                    Text(result.grund)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } else {
                    Text(String(localized: "settings.norequest"))
                        .foregroundStyle(.secondary)
                }
            }

            // MARK: - Storage Overview
            Section(String(localized: "settings.section.storage")) {
                Toggle(String(localized: "settings.showdetails"), isOn: $showStorageDetails)
                    .accessibilityHint(String(localized: "accessibility.settings.storage.hint"))

                StorageRow(
                    title: String(localized: "settings.importstorage"),
                    isActive: store.isPersisted,
                    count: store.bundles.count,
                    detail: "\(store.totalHosts) \(String(localized: "settings.hosts"))"
                )
                StorageRow(
                    title: String(localized: "settings.chatstorage"),
                    isActive: chat.isPersisted,
                    count: chat.messages.count,
                    detail: "\(chat.messages.filter { $0.imageData != nil }.count) \(String(localized: "settings.images"))"
                )
                StorageRow(
                    title: String(localized: "settings.interfacesstorage"),
                    isActive: interfaceStore.isPersisted,
                    count: 0,
                    detail: nil
                )
                StorageRow(
                    title: String(localized: "settings.ariacore"),
                    isActive: coreStore.isPersisted,
                    count: coreStore.interfaceEreignisse.count,
                    detail: "\(coreStore.interfaceEreignisse.count) \(String(localized: "settings.events"))"
                )
                StorageRow(
                    title: String(localized: "settings.rpgstorage"),
                    isActive: PersistenceHelper.exists(forKey: "aegis_node_rpg_state_v1"),
                    count: rpgStore.nodes.count,
                    detail: "\(rpgStore.fortifiedCount) \(String(localized: "settings.fortified"))"
                )

                if showStorageDetails {
                    StorageDetailsSection(
                        store: store,
                        chat: chat,
                        interfaceStore: interfaceStore,
                        coreStore: coreStore,
                        rpgStore: rpgStore
                    )
                }
            }

            // MARK: - Debug Info
            Section(String(localized: "settings.section.debug")) {
                LabeledContent(String(localized: "settings.onboarding"), value: onboardingComplete ? String(localized: "settings.complete") : String(localized: "settings.pending"))
                LabeledContent(String(localized: "settings.storagelayer"), value: "UserDefaults")
                LabeledContent(String(localized: "settings.datasync"), value: String(localized: "settings.async"))
                LabeledContent(String(localized: "settings.securitymodel"), value: String(localized: "settings.localonly"))
            }

            // MARK: - Performance
            Section(String(localized: "settings.section.performance")) {
                let metrics = PerformanceMonitor.shared.snapshot()
                LabeledContent(String(localized: "settings.uptime"), value: metrics.uptime)
                LabeledContent(String(localized: "settings.memory"), value: metrics.memoryUsage)
                LabeledContent(String(localized: "settings.memwarnings"), value: "\(metrics.memoryWarnings)")
                LabeledContent(String(localized: "settings.cachehits"), value: metrics.cacheHitRate)
                LabeledContent(String(localized: "settings.cacheditems"), value: "\(UserDefaultsCache.cachedCount())")
            }

            // MARK: - Interpretation
            Section(String(localized: "settings.section.interpretation")) {
                Text(String(localized: "settings.interpretation.text"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            // MARK: - Backup & Restore
            Section(String(localized: "settings.section.backup")) {
                NavigationLink {
                    BackupView()
                } label: {
                    Label(String(localized: "settings.backup"), systemImage: "arrow.triangle.2.circlepath")
                }
                .accessibilityHint(String(localized: "accessibility.settings.backup.hint"))
            }

            // MARK: - Notifications
            Section(String(localized: "settings.section.notifications")) {
                NavigationLink {
                    NotificationSettingsView()
                } label: {
                    Label(String(localized: "settings.notifications"), systemImage: "bell.badge")
                }
                .accessibilityHint(String(localized: "accessibility.settings.notifications.hint"))
            }

            // MARK: - Help
            Section(String(localized: "settings.section.help")) {
                NavigationLink {
                    HelpView()
                } label: {
                    Label(String(localized: "settings.help"), systemImage: "questionmark.circle")
                }
                .accessibilityHint(String(localized: "accessibility.settings.help.hint"))
            }

            // MARK: - Export
            Section(String(localized: "settings.section.export")) {
                NavigationLink {
                    ExportView()
                } label: {
                    Label(String(localized: "settings.export"), systemImage: "square.and.arrow.up")
                }
                .accessibilityHint(String(localized: "accessibility.settings.export.hint"))
            }

            // MARK: - Analytics
            Section(String(localized: "settings.section.analytics")) {
                NavigationLink {
                    AnalyticsView()
                } label: {
                    Label(String(localized: "settings.analytics"), systemImage: "chart.bar")
                }
                .accessibilityHint(String(localized: "accessibility.settings.analytics.hint"))
            }

            // MARK: - Refresh
            Section(String(localized: "settings.section.refresh")) {
                NavigationLink {
                    RefreshSettingsView()
                } label: {
                    Label(String(localized: "settings.refresh"), systemImage: "arrow.clockwise")
                }
                .accessibilityHint(String(localized: "accessibility.settings.refresh.hint"))
            }

            // MARK: - Privacy
            Section(String(localized: "settings.section.privacy")) {
                NavigationLink {
                    PrivacyView()
                } label: {
                    Label(String(localized: "settings.privacy"), systemImage: "lock.shield")
                }
                .accessibilityHint(String(localized: "accessibility.settings.privacy.hint"))
            }

            // MARK: - Tags
            Section(String(localized: "settings.section.tags")) {
                NavigationLink {
                    TagFilterView()
                } label: {
                    Label(String(localized: "settings.tags"), systemImage: "tag")
                }
                .accessibilityHint(String(localized: "accessibility.settings.tags.hint"))
            }

            // MARK: - Shortcuts
            Section(String(localized: "settings.section.shortcuts")) {
                NavigationLink {
                    ShortcutView()
                } label: {
                    Label(String(localized: "settings.shortcuts"), systemImage: "bolt")
                }
                .accessibilityHint(String(localized: "accessibility.settings.shortcuts.hint"))
            }

            // MARK: - Security
            Section(String(localized: "settings.section.security")) {
                NavigationLink {
                    SecurityView()
                } label: {
                    Label(String(localized: "settings.security"), systemImage: "lock.shield")
                }
                .accessibilityHint(String(localized: "accessibility.settings.security.hint"))
            }

            // MARK: - Export Automation
            Section(String(localized: "settings.section.exportscheduler")) {
                NavigationLink {
                    ExportSchedulerView()
                } label: {
                    Label(String(localized: "settings.exportscheduler"), systemImage: "arrow.clockwise.circle")
                }
                .accessibilityHint(String(localized: "accessibility.settings.exportscheduler.hint"))
            }

            // MARK: - Widgets
            Section(String(localized: "settings.section.widgets")) {
                NavigationLink {
                    InteractiveWidgetView()
                } label: {
                    Label(String(localized: "settings.widgets"), systemImage: "widget.small")
                }
                .accessibilityHint(String(localized: "accessibility.settings.widgets.hint"))
            }

            // MARK: - Gamification
            Section(String(localized: "settings.section.gamification")) {
                NavigationLink {
                    GamificationView()
                } label: {
                    Label(String(localized: "settings.gamification"), systemImage: "star.fill")
                }
                .accessibilityHint(String(localized: "accessibility.settings.gamification.hint"))
            }

            // MARK: - Local Sync
            Section(String(localized: "settings.section.sync")) {
                NavigationLink {
                    LocalSyncView()
                } label: {
                    Label(String(localized: "settings.sync"), systemImage: "antenna.radiowaves.left.and.right")
                }
                .accessibilityHint(String(localized: "accessibility.settings.sync.hint"))
            }

            // MARK: - Data Visualization
            Section(String(localized: "settings.section.visualization")) {
                NavigationLink {
                    DataVisualizationView()
                } label: {
                    Label(String(localized: "settings.visualization"), systemImage: "chart.xyaxis.line")
                }
                .accessibilityHint(String(localized: "accessibility.settings.visualization.hint"))
            }

            // MARK: - Onboarding
            Section(String(localized: "settings.section.onboarding")) {
                Button(String(localized: "settings.showonboarding")) {
                    onboardingComplete = false
                }
                .accessibilityHint(String(localized: "accessibility.settings.onboarding.hint"))
            }

            // MARK: - App Store
            Section(String(localized: "settings.section.appstore")) {
                LabeledContent(String(localized: "settings.appstore.reviews"), value: "\(appReviewHelper.reviewRequestCount)/3")
                LabeledContent(String(localized: "settings.appstore.category"), value: appReviewHelper.appStoreMetadata.category.rawValue)
                LabeledContent(String(localized: "settings.appstore.network"), value: appReviewHelper.appStoreMetadata.networkRequired ? String(localized: "common.yes") : String(localized: "common.no"))
            }

            // MARK: - Full Reset
            Section(String(localized: "settings.section.reset")) {
                Button(String(localized: "settings.resetall"), role: .destructive) {
                    showFullResetConfirmation = true
                }
                .accessibilityHint(String(localized: "accessibility.settings.reset.hint"))
            }
        }
        .navigationTitle(String(localized: "tab.settings"))
        .alert(String(localized: "settings.resetall.confirm.title"), isPresented: $showFullResetConfirmation) {
            Button(String(localized: "common.cancel"), role: .cancel) {}
            Button(String(localized: "settings.resetall.confirm.yes"), role: .destructive) {
                performFullReset()
            }
        } message: {
            Text(String(localized: "settings.resetall.confirm.message"))
        }
    }

    private func performFullReset() {
        chat.reset()
        store.resetLocalImports()
        interfaceStore.resetDraft()
        coreStore.clearInterfaceEvents()
        rpgStore.resetGame()
        onboardingComplete = false
    }
}

// MARK: - Storage Row

private struct StorageRow: View {
    let title: String
    let isActive: Bool
    let count: Int
    let detail: String?

    var body: some View {
        HStack {
            Label(title, systemImage: isActive ? "internaldrive" : "internaldrive.slash")
                .foregroundStyle(isActive ? .primary : .secondary)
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
            Circle()
                .fill(isActive ? .green : .gray)
                .frame(width: 8, height: 8)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title), \(isActive ? "aktiv" : "inaktiv")\(count > 0 ? ", \(count) Eintraege" : "")")
    }
}

// MARK: - Storage Details Section

private struct StorageDetailsSection: View {
    let store: AegisImportStore
    let chat: AriaChatStore
    let interfaceStore: InterfaceShutdownStore
    let coreStore: AriaCoreStore
    let rpgStore: NodeRPGStore

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "settings.storage.total"))
                .font(.caption)
                .foregroundStyle(.secondary)

            let totalBundles = store.bundles.count
            let totalMessages = chat.messages.count
            let totalEvents = coreStore.interfaceEreignisse.count
            let totalNodes = rpgStore.nodes.count
            let totalItems = totalBundles + totalMessages + totalEvents + totalNodes

            LabeledContent(String(localized: "settings.storage.items"), value: "\(totalItems)")
            LabeledContent(String(localized: "settings.storage.bundles"), value: "\(totalBundles)")
            LabeledContent(String(localized: "settings.storage.messages"), value: "\(totalMessages)")
            LabeledContent(String(localized: "settings.storage.events"), value: "\(totalEvents)")
            LabeledContent(String(localized: "settings.storage.nodes"), value: "\(totalNodes)")
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Safety Rule Row

private struct SafetyRuleRow: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
            .foregroundStyle(.primary)
    }
}
