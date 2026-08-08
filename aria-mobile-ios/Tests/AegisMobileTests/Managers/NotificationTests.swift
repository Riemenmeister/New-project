import Testing
import Foundation
@testable import AegisMobile

@Suite("NotificationPreferences Tests")
struct NotificationPreferencesTests {

    @Test("Default preferences have correct values")
    func defaults() {
        let prefs = NotificationPreferences()
        #expect(prefs.importReminderEnabled)
        #expect(prefs.importReminderDays == 7)
        #expect(prefs.trainingMilestoneEnabled)
        #expect(prefs.energyFullReminderEnabled)
        #expect(prefs.interfaceAlertEnabled)
        #expect(prefs.backupReminderEnabled)
        #expect(prefs.backupReminderDays == 14)
    }

    @Test("Preferences codable roundtrip")
    func codableRoundtrip() throws {
        var prefs = NotificationPreferences()
        prefs.importReminderEnabled = false
        prefs.importReminderDays = 14
        prefs.trainingMilestoneEnabled = false
        prefs.backupReminderDays = 7

        let data = try JSONEncoder().encode(prefs)
        let decoded = try JSONDecoder().decode(NotificationPreferences.self, from: data)

        #expect(!decoded.importReminderEnabled)
        #expect(decoded.importReminderDays == 14)
        #expect(!decoded.trainingMilestoneEnabled)
        #expect(decoded.backupReminderDays == 7)
    }

    @Test("Modify preferences")
    func modify() {
        var prefs = NotificationPreferences()
        prefs.importReminderEnabled = false
        prefs.trainingMilestoneEnabled = false
        prefs.backupReminderDays = 21

        #expect(!prefs.importReminderEnabled)
        #expect(!prefs.trainingMilestoneEnabled)
        #expect(prefs.backupReminderDays == 21)
    }
}

@Suite("NotificationEntry Tests")
struct NotificationEntryTests {

    @Test("Entry has correct values")
    func entryValues() {
        let entry = NotificationEntry(title: "Test Title", body: "Test Body", sentAt: Date())
        #expect(entry.title == "Test Title")
        #expect(entry.body == "Test Body")
    }

    @Test("Entry has unique ID")
    func entryUniqueID() {
        let entry1 = NotificationEntry(title: "A", body: "A", sentAt: Date())
        let entry2 = NotificationEntry(title: "B", body: "B", sentAt: Date())
        #expect(entry1.id != entry2.id)
    }

    @Test("Entry codable roundtrip")
    func codableRoundtrip() throws {
        let entry = NotificationEntry(title: "Title", body: "Body", sentAt: Date())
        let data = try JSONEncoder().encode(entry)
        let decoded = try JSONDecoder().decode(NotificationEntry.self, from: data)

        #expect(decoded.title == "Title")
        #expect(decoded.body == "Body")
    }
}

@Suite("NotificationManager Tests")
struct NotificationManagerTests {

    @Test("Manager initializes with default preferences")
    @MainActor
    func initialization() {
        let manager = NotificationManager()
        #expect(manager.preferences.importReminderEnabled)
        #expect(manager.preferences.trainingMilestoneEnabled)
        #expect(manager.preferences.energyFullReminderEnabled)
        #expect(manager.preferences.interfaceAlertEnabled)
        #expect(manager.preferences.backupReminderEnabled)
    }

    @Test("Manager initializes with empty history")
    @MainActor
    func emptyHistory() {
        let manager = NotificationManager()
        #expect(manager.history.isEmpty)
    }

    @Test("Update preference persists")
    @MainActor
    func updatePreference() {
        let manager = NotificationManager()
        manager.updatePreference(\.importReminderEnabled, value: false)
        #expect(!manager.preferences.importReminderEnabled)
    }

    @Test("Update import reminder interval clamps values")
    @MainActor
    func updateImportInterval() {
        let manager = NotificationManager()
        manager.updateImportReminderInterval(5)
        #expect(manager.preferences.importReminderDays == 5)
        manager.updateImportReminderInterval(0)
        #expect(manager.preferences.importReminderDays == 1)
        manager.updateImportReminderInterval(50)
        #expect(manager.preferences.importReminderDays == 30)
    }

    @Test("Update backup reminder interval clamps values")
    @MainActor
    func updateBackupInterval() {
        let manager = NotificationManager()
        manager.updateBackupReminderInterval(10)
        #expect(manager.preferences.backupReminderDays == 10)
        manager.updateBackupReminderInterval(-5)
        #expect(manager.preferences.backupReminderDays == 1)
        manager.updateBackupReminderInterval(100)
        #expect(manager.preferences.backupReminderDays == 30)
    }

    @Test("Clear history empties array")
    @MainActor
    func clearHistory() {
        let manager = NotificationManager()
        manager.clearHistory()
        #expect(manager.history.isEmpty)
    }

    @Test("History is codable")
    @MainActor
    func historyCodable() throws {
        let entry = NotificationEntry(title: "Test", body: "Body", sentAt: Date())
        let data = try JSONEncoder().encode([entry])
        let decoded = try JSONDecoder().decode([NotificationEntry].self, from: data)
        #expect(decoded.count == 1)
        #expect(decoded[0].title == "Test")
    }
}

@Suite("Notification Localization Tests")
struct NotificationLocalizationTests {

    @Test("All notification keys have translations")
    func notificationKeys() {
        let keys = [
            "notification.title",
            "notification.section.permission",
            "notification.section.imports",
            "notification.section.training",
            "notification.section.rpg",
            "notification.section.interfaces",
            "notification.section.backup",
            "notification.section.history",
            "notification.permission.granted",
            "notification.permission.denied",
            "notification.permission.request",
            "notification.import.reminder",
            "notification.import.interval",
            "notification.import.completed",
            "notification.training.milestone",
            "notification.training.description",
            "notification.energy.full",
            "notification.interface.alert",
            "notification.backup.reminder",
            "notification.backup.interval",
            "notification.history.empty",
            "notification.history.clear",
            "notification.import.title",
            "notification.import.body",
            "notification.backup.title",
            "notification.backup.body",
            "notification.energy.title",
            "notification.energy.body",
            "notification.training.title",
            "notification.importcompleted.title",
            "notification.interface.title",
            "notification.interface.body"
        ]

        for key in keys {
            let value = String(localized: .init(stringLiteral: key))
            #expect(!value.isEmpty, "Key '\(key)' has no translation")
        }
    }
}
