import Foundation
import UserNotifications
import Observation

@MainActor
@Observable
public final class NotificationManager {
    public private(set) var isAuthorized = false
    public private(set) var authorizationStatus: UNAuthorizationStatus = .notDetermined
    public private(set) var preferences: NotificationPreferences
    public private(set) var history: [NotificationEntry] = []

    private let preferencesKey = "aegis_notification_preferences"
    private let historyKey = "aegis_notification_history"

    public init() {
        self.preferences = Self.loadPreferences()
        self.history = Self.loadHistory()
        Task { await checkAuthorization() }
    }

    // MARK: - Authorization

    public func requestAuthorization() async {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound])
            isAuthorized = granted
            await checkAuthorization()
        } catch {
            isAuthorized = false
        }
    }

    public func checkAuthorization() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        authorizationStatus = settings.authorizationStatus
        isAuthorized = settings.authorizationStatus == .authorized
    }

    // MARK: - Preferences

    public func updatePreference(_ keyPath: WritableKeyPath<NotificationPreferences, Bool>, value: Bool) {
        preferences[keyPath: keyPath] = value
        savePreferences()
        updateScheduledNotifications()
    }

    public func updateImportReminderInterval(_ days: Int) {
        preferences.importReminderDays = max(1, min(30, days))
        savePreferences()
        updateScheduledNotifications()
    }

    public func updateBackupReminderInterval(_ days: Int) {
        preferences.backupReminderDays = max(1, min(30, days))
        savePreferences()
        updateScheduledNotifications()
    }

    // MARK: - Scheduling

    public func updateScheduledNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()

        guard isAuthorized else { return }

        if preferences.importReminderEnabled {
            scheduleRepeating(
                identifier: "import_reminder",
                title: String(localized: "notification.import.title"),
                body: String(localized: "notification.import.body"),
                interval: TimeInterval(preferences.importReminderDays * 86400)
            )
        }

        if preferences.backupReminderEnabled {
            scheduleRepeating(
                identifier: "backup_reminder",
                title: String(localized: "notification.backup.title"),
                body: String(localized: "notification.backup.body"),
                interval: TimeInterval(preferences.backupReminderDays * 86400)
            )
        }

        if preferences.energyFullReminderEnabled {
            scheduleRepeating(
                identifier: "energy_full_reminder",
                title: String(localized: "notification.energy.title"),
                body: String(localized: "notification.energy.body"),
                interval: TimeInterval(3600 * 4)
            )
        }
    }

    // MARK: - Immediate Notifications

    public func sendTrainingMilestone(count: Int) {
        guard preferences.trainingMilestoneEnabled, isAuthorized else { return }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notification.training.title")
        content.body = String(localized: "notification.training.body.\(count)")
        content.sound = .default

        let request = UNNotificationRequest(identifier: "training_\(count)", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
        recordHistory(title: content.title, body: content.body)
    }

    public func sendImportCompleted(hostCount: Int) {
        guard preferences.importCompletedEnabled, isAuthorized else { return }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notification.importcompleted.title")
        content.body = String(localized: "notification.importcompleted.body.\(hostCount)")
        content.sound = .default

        let request = UNNotificationRequest(identifier: "import_\(UUID().uuidString)", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
        recordHistory(title: content.title, body: content.body)
    }

    public func sendInterfaceAlert(toolName: String) {
        guard preferences.interfaceAlertEnabled, isAuthorized else { return }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notification.interface.title")
        content.body = String(localized: "notification.interface.body.\(toolName)")
        content.sound = .default

        let request = UNNotificationRequest(identifier: "interface_\(UUID().uuidString)", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
        recordHistory(title: content.title, body: content.body)
    }

    public func sendBackupReminder() {
        guard preferences.backupReminderEnabled, isAuthorized else { return }
        let content = UNMutableNotificationContent()
        content.title = String(localized: "notification.backup.title")
        content.body = String(localized: "notification.backup.body")
        content.sound = .default

        let request = UNNotificationRequest(identifier: "backup_\(UUID().uuidString)", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
        recordHistory(title: content.title, body: content.body)
    }

    // MARK: - History

    public func clearHistory() {
        history.removeAll()
        saveHistory()
    }

    private func recordHistory(title: String, body: String) {
        let entry = NotificationEntry(title: title, body: body, sentAt: Date())
        history.insert(entry, at: 0)
        if history.count > 50 {
            history = Array(history.prefix(50))
        }
        saveHistory()
    }

    // MARK: - Private

    private func scheduleRepeating(identifier: String, title: String, body: String, interval: TimeInterval) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(interval, 60), repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func savePreferences() {
        PersistenceHelper.save(preferences, forKey: preferencesKey)
    }

    private static func loadPreferences() -> NotificationPreferences {
        PersistenceHelper.loadOrDefault(NotificationPreferences.self, forKey: preferencesKey, defaultValue: NotificationPreferences())
    }

    private func saveHistory() {
        PersistenceHelper.save(history, forKey: historyKey)
    }

    private static func loadHistory() -> [NotificationEntry] {
        PersistenceHelper.loadOrDefault([NotificationEntry].self, forKey: historyKey, defaultValue: [])
    }
}

// MARK: - Models

public struct NotificationPreferences: Codable, Sendable {
    public var importReminderEnabled = true
    public var importReminderDays = 7
    public var trainingMilestoneEnabled = true
    public var energyFullReminderEnabled = true
    public var interfaceAlertEnabled = true
    public var backupReminderEnabled = true
    public var backupReminderDays = 14

    public init() {}
}

public struct NotificationEntry: Codable, Identifiable, Sendable {
    public let id = UUID()
    public let title: String
    public let body: String
    public let sentAt: Date

    public init(title: String, body: String, sentAt: Date) {
        self.title = title
        self.body = body
        self.sentAt = sentAt
    }
}
