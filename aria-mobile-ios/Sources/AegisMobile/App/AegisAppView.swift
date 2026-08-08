import SwiftUI

public struct AegisAppView: View {
    @Environment(AegisImportStore.self) private var importStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var selectedTab: AegisTab = .dashboard
    @State private var chatStore = AriaChatStore()
    @State private var interfaceStore = InterfaceShutdownStore()
    @State private var coreStore = AriaCoreStore()
    @State private var rpgStore = NodeRPGStore()
    @State private var privacyManager = PrivacyManager()
    @State private var onboardingManager = OnboardingManager()
    @State private var tagManager = TagManager()
    @State private var shortcutManager = ShortcutManager()
    @State private var securityManager = SecurityManager()
    @State private var exportScheduler = ExportScheduler()
    @State private var widgetManager = WidgetManager()
    @State private var gamificationManager = GamificationManager()
    @State private var localSyncManager = LocalSyncManager()
    @State private var chartManager = ChartManager()
    @State private var storageAnalyzer = StorageAnalyzer()
    @State private var taskStore = TaskStore()
    @State private var analyticsManager = AnalyticsManager()
    @State private var timelineStore = TimelineStore()
    @State private var journalStore = JournalStore()
    @State private var autoRefreshManager = AutoRefreshManager()
    @State private var hapticManager = HapticManager()
    @State private var showLockScreen = false

    public init() {}

    private var visibleTabs: [AegisTab] {
        horizontalSizeClass == .compact ? AegisTab.compactTabs : AegisTab.allCases
    }

    private func selectTab(_ tab: AegisTab) {
        selectedTab = visibleTabs.contains(tab) ? tab : .tools
    }

    public var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                ForEach(visibleTabs) { tab in
                    NavigationStack {
                        tab.content
                    }
                    .tabItem { tab.label }
                    .tag(tab)
                }
            }
            .environment(chatStore)
            .environment(interfaceStore)
            .environment(coreStore)
            .environment(rpgStore)
            .environment(privacyManager)
            .environment(onboardingManager)
            .environment(tagManager)
            .environment(shortcutManager)
            .environment(securityManager)
            .environment(exportScheduler)
            .environment(widgetManager)
            .environment(gamificationManager)
            .environment(localSyncManager)
            .environment(chartManager)
            .environment(storageAnalyzer)
            .environment(taskStore)
            .environment(analyticsManager)
            .environment(timelineStore)
            .environment(journalStore)
            .environment(autoRefreshManager)
            .environment(hapticManager)

            if showLockScreen {
                Color.black.opacity(0.9)
                    .ignoresSafeArea()
                LockScreenView()
            }
        }
        .onAppear {
            if securityManager.shouldRequireAuthentication() {
                showLockScreen = true
            }
            WidgetDataStore.syncFromStores(
                importStore: importStore,
                chatStore: chatStore,
                interfaceStore: interfaceStore,
                coreStore: coreStore,
                rpgStore: rpgStore
            )
        }
        .onChange(of: securityManager.authenticationState) { _, newState in
            if newState.isAuthenticated {
                withAnimation { showLockScreen = false }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            if securityManager.isAppLockEnabled {
                securityManager.lockApp()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            if securityManager.shouldRequireAuthentication() {
                showLockScreen = true
            }
        }
        .onChange(of: horizontalSizeClass) { _, _ in
            if !visibleTabs.contains(selectedTab) {
                selectedTab = .tools
            }
        }
        .handleDeepLinks()
        .onOpenURL { url in
            if let host = url.host(), let tab = AegisTab(rawValue: host) {
                withAnimation { selectTab(tab) }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("AEGISNavigateToTab"))) { notification in
            if let tabRaw = notification.object as? String, let tab = AegisTab(rawValue: tabRaw) {
                withAnimation { selectTab(tab) }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("AEGISSearchData"))) { notification in
            if let query = notification.object as? String {
                withAnimation { selectedTab = .search }
            }
        }
    }
}

private enum AegisTab: String, CaseIterable, Identifiable {
    case dashboard
    case imports
    case interfaces
    case core
    case training
    case search
    case chat
    case tasks
    case insights
    case visualization
    case tools
    case timeline
    case journal
    case website
    case settings

    var id: String { rawValue }

    static let compactTabs: [AegisTab] = [
        .dashboard,
        .visualization,
        .chat,
        .tools,
        .settings,
    ]

    @ViewBuilder
    var content: some View {
        switch self {
        case .dashboard:
            UnifiedDashboardView()
        case .imports:
            ImportView()
        case .interfaces:
            InterfaceShutdownView()
        case .core:
            AriaCoreView()
        case .training:
            NodeRPGView()
        case .search:
            GlobalSearchView()
        case .chat:
            AriaChatView()
        case .tasks:
            TasksView()
        case .insights:
            InsightsView()
        case .visualization:
            DataVisualizationView()
        case .tools:
            AppHubView()
        case .timeline:
            TimelineView()
        case .journal:
            JournalView()
        case .website:
            WebsiteView()
        case .settings:
            SettingsView()
        }
    }

    @ViewBuilder
    var label: some View {
        switch self {
        case .dashboard:
            Label(aegisLocalized("tab.dashboard"), systemImage: "gauge.with.dots.needle.50percent")
        case .imports:
            Label(aegisLocalized("tab.import"), systemImage: "tray.and.arrow.down")
        case .interfaces:
            Label(aegisLocalized("tab.interfaces"), systemImage: "cable.connector")
        case .core:
            Label(aegisLocalized("tab.ariacore"), systemImage: "brain.head.profile")
        case .training:
            Label(aegisLocalized("tab.training"), systemImage: "sparkles")
        case .search:
            Label(aegisLocalized("tab.search"), systemImage: "magnifyingglass")
        case .chat:
            Label(aegisLocalized("tab.chat"), systemImage: "bubble.left.and.bubble.right")
        case .tasks:
            Label(aegisLocalized("tab.tasks"), systemImage: "checklist")
        case .insights:
            Label(aegisLocalized("tab.insights"), systemImage: "chart.bar.doc.horizontal")
        case .visualization:
            Label(aegisLocalized("tab.visualization"), systemImage: "chart.xyaxis.line")
        case .tools:
            Label(aegisLocalized("tab.tools"), systemImage: "square.grid.2x2")
        case .timeline:
            Label(aegisLocalized("tab.timeline"), systemImage: "clock")
        case .journal:
            Label(aegisLocalized("tab.journal"), systemImage: "book.fill")
        case .website:
            Label(aegisLocalized("tab.website"), systemImage: "globe")
        case .settings:
            Label(aegisLocalized("tab.settings"), systemImage: "gear")
        }
    }
}
