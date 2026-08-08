import SwiftUI

public struct NotificationSettingsView: View {
    @Environment(NotificationManager.self) private var manager

    public init() {}

    public var body: some View {
        List {
            // MARK: - Authorization
            Section(String(localized: "notification.section.permission")) {
                if manager.isAuthorized {
                    Label(String(localized: "notification.permission.granted"), systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                } else {
                    Label(String(localized: "notification.permission.denied"), systemImage: "xmark.circle.fill")
                        .foregroundStyle(.red)
                    Button(String(localized: "notification.permission.request")) {
                        Task { await manager.requestAuthorization() }
                    }
                }
            }

            // MARK: - Import Notifications
            Section(String(localized: "notification.section.imports")) {
                Toggle(String(localized: "notification.import.reminder"), isOn: Binding(
                    get: { manager.preferences.importReminderEnabled },
                    set: { manager.updatePreference(\.importReminderEnabled, value: $0) }
                ))
                .accessibilityHint(String(localized: "notification.import.reminder.hint"))

                if manager.preferences.importReminderEnabled {
                    Stepper(
                        String(localized: "notification.import.interval"),
                        value: Binding(
                            get: { manager.preferences.importReminderDays },
                            set: { manager.updateImportReminderInterval($0) }
                        ),
                        in: 1...30
                    )
                    .accessibilityLabel(String(localized: "notification.import.interval"))
                }

                Toggle(String(localized: "notification.import.completed"), isOn: Binding(
                    get: { manager.preferences.importCompletedEnabled },
                    set: { manager.updatePreference(\.importCompletedEnabled, value: $0) }
                ))
            }

            // MARK: - Training Notifications
            Section(String(localized: "notification.section.training")) {
                Toggle(String(localized: "notification.training.milestone"), isOn: Binding(
                    get: { manager.preferences.trainingMilestoneEnabled },
                    set: { manager.updatePreference(\.trainingMilestoneEnabled, value: $0) }
                ))
                .accessibilityHint(String(localized: "notification.training.milestone.hint"))

                Text(String(localized: "notification.training.description"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            // MARK: - RPG Notifications
            Section(String(localized: "notification.section.rpg")) {
                Toggle(String(localized: "notification.energy.full"), isOn: Binding(
                    get: { manager.preferences.energyFullReminderEnabled },
                    set: { manager.updatePreference(\.energyFullReminderEnabled, value: $0) }
                ))
                .accessibilityHint(String(localized: "notification.energy.full.hint"))
            }

            // MARK: - Interface Notifications
            Section(String(localized: "notification.section.interfaces")) {
                Toggle(String(localized: "notification.interface.alert"), isOn: Binding(
                    get: { manager.preferences.interfaceAlertEnabled },
                    set: { manager.updatePreference(\.interfaceAlertEnabled, value: $0) }
                ))
                .accessibilityHint(String(localized: "notification.interface.alert.hint"))
            }

            // MARK: - Backup Notifications
            Section(String(localized: "notification.section.backup")) {
                Toggle(String(localized: "notification.backup.reminder"), isOn: Binding(
                    get: { manager.preferences.backupReminderEnabled },
                    set: { manager.updatePreference(\.backupReminderEnabled, value: $0) }
                ))
                .accessibilityHint(String(localized: "notification.backup.reminder.hint"))

                if manager.preferences.backupReminderEnabled {
                    Stepper(
                        String(localized: "notification.backup.interval"),
                        value: Binding(
                            get: { manager.preferences.backupReminderDays },
                            set: { manager.updateBackupReminderInterval($0) }
                        ),
                        in: 1...30
                    )
                    .accessibilityLabel(String(localized: "notification.backup.interval"))
                }
            }

            // MARK: - History
            Section(String(localized: "notification.section.history")) {
                if manager.history.isEmpty {
                    ContentUnavailableView(
                        String(localized: "notification.history.empty"),
                        systemImage: "bell.slash",
                        description: Text(String(localized: "notification.history.empty.description"))
                    )
                } else {
                    ForEach(manager.history) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.title)
                                .font(.headline)
                            Text(entry.body)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(entry.sentAt, style: .relative)
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                        .accessibilityElement(children: .combine)
                    }

                    Button(String(localized: "notification.history.clear"), role: .destructive) {
                        manager.clearHistory()
                    }
                }
            }
        }
        .navigationTitle(String(localized: "notification.title"))
        .accessibilityElement(children: .contain)
    }
}
