import SwiftUI
import SwiftData

public struct AegisMobileApp: App {
    @AppStorage("aegis_onboarding_complete") private var onboardingComplete = false
    @State private var store = AegisImportStore()
    @State private var themeManager = ThemeManager()
    @State private var notificationManager = NotificationManager()
    @State private var dashboardConfig = DashboardConfig()
    @State private var helpManager = HelpManager()
    @State private var showTipOfTheDay = false
    @State private var migrationComplete = false

    public init() {}

    public var body: some Scene {
        WindowGroup {
            if onboardingComplete {
                AegisAppView()
                    .environment(store)
                    .environment(themeManager)
                    .environment(notificationManager)
                    .environment(dashboardConfig)
                    .environment(helpManager)
                    .preferredColorScheme(themeManager.resolvedColorScheme)
                    .tint(themeManager.resolvedAccentColor)
                    .font(.system(size: 17 * themeManager.resolvedFontMultiplier))
                    .task {
                        await notificationManager.checkAuthorization()
                        notificationManager.updateScheduledNotifications()
                    }
                    .onAppear {
                        if !migrationComplete {
                            UserDefaultsMigration.runIfNeeded()
                            migrationComplete = true
                        }
                        if helpManager.shouldShowTipOnLaunch() {
                            showTipOfTheDay = true
                        }
                    }
                    .sheet(isPresented: $showTipOfTheDay) {
                        TipOfTheDayView()
                    }
            } else {
                OnboardingView()
            }
        }
    }
}
