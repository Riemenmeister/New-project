import SwiftUI

public struct AppHubView: View {
    public init() {}

    public var body: some View {
        List {
            Section(aegisLocalized("apphub.section.main")) {
                NavigationLink {
                    UnifiedDashboardView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.dashboard"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "gauge.with.dots.needle.50percent"
                    )
                }
                NavigationLink {
                    ImportView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.import"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "tray.and.arrow.down"
                    )
                }
                NavigationLink {
                    InterfaceShutdownView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.interfaces"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "cable.connector"
                    )
                }
                NavigationLink {
                    AriaCoreView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.ariacore"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "brain.head.profile"
                    )
                }
                NavigationLink {
                    NodeRPGView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.training"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "sparkles"
                    )
                }
            }

            Section(aegisLocalized("apphub.section.data")) {
                NavigationLink {
                    AnalyticsView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.analytics"),
                        subtitle: aegisLocalized("accessibility.settings.analytics.hint"),
                        systemImage: "chart.bar"
                    )
                }
                NavigationLink {
                    DataVisualizationView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.visualization"),
                        subtitle: aegisLocalized("accessibility.settings.visualization.hint"),
                        systemImage: "chart.xyaxis.line"
                    )
                }
                NavigationLink {
                    ExportView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.export"),
                        subtitle: aegisLocalized("accessibility.settings.export.hint"),
                        systemImage: "square.and.arrow.up"
                    )
                }
                NavigationLink {
                    BackupView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.backup"),
                        subtitle: aegisLocalized("accessibility.settings.backup.hint"),
                        systemImage: "arrow.triangle.2.circlepath"
                    )
                }
            }

            Section(aegisLocalized("apphub.section.operations")) {
                NavigationLink {
                    LocalSyncView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.sync"),
                        subtitle: aegisLocalized("accessibility.settings.sync.hint"),
                        systemImage: "antenna.radiowaves.left.and.right"
                    )
                }
                NavigationLink {
                    RefreshSettingsView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.refresh"),
                        subtitle: aegisLocalized("accessibility.settings.refresh.hint"),
                        systemImage: "arrow.clockwise"
                    )
                }
                NavigationLink {
                    ExportSchedulerView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.exportscheduler"),
                        subtitle: aegisLocalized("accessibility.settings.exportscheduler.hint"),
                        systemImage: "arrow.clockwise.circle"
                    )
                }
                NavigationLink {
                    InteractiveWidgetView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.widgets"),
                        subtitle: aegisLocalized("accessibility.settings.widgets.hint"),
                        systemImage: "widget.small"
                    )
                }
            }

            Section(aegisLocalized("apphub.section.organization")) {
                NavigationLink {
                    GlobalSearchView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.search"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "magnifyingglass"
                    )
                }
                NavigationLink {
                    AriaChatView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.chat"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "bubble.left.and.bubble.right"
                    )
                }
                NavigationLink {
                    TasksView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.tasks"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "checklist"
                    )
                }
                NavigationLink {
                    TagFilterView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.tags"),
                        subtitle: aegisLocalized("accessibility.settings.tags.hint"),
                        systemImage: "tag"
                    )
                }
                NavigationLink {
                    ShortcutView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.shortcuts"),
                        subtitle: aegisLocalized("accessibility.settings.shortcuts.hint"),
                        systemImage: "bolt"
                    )
                }
                NavigationLink {
                    HelpView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.help"),
                        subtitle: aegisLocalized("accessibility.settings.help.hint"),
                        systemImage: "questionmark.circle"
                    )
                }
                NavigationLink {
                    NotificationSettingsView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.notifications"),
                        subtitle: aegisLocalized("accessibility.settings.notifications.hint"),
                        systemImage: "bell.badge"
                    )
                }
            }

            Section(aegisLocalized("apphub.section.protection")) {
                NavigationLink {
                    PrivacyView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.privacy"),
                        subtitle: aegisLocalized("accessibility.settings.privacy.hint"),
                        systemImage: "hand.raised"
                    )
                }
                NavigationLink {
                    SecurityView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.security"),
                        subtitle: aegisLocalized("accessibility.settings.security.hint"),
                        systemImage: "lock.shield"
                    )
                }
            }

            Section(aegisLocalized("apphub.section.progress")) {
                NavigationLink {
                    InsightsView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.insights"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "chart.bar.doc.horizontal"
                    )
                }
                NavigationLink {
                    GamificationView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("settings.gamification"),
                        subtitle: aegisLocalized("accessibility.settings.gamification.hint"),
                        systemImage: "star.fill"
                    )
                }
                NavigationLink {
                    TimelineView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.timeline"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "clock"
                    )
                }
                NavigationLink {
                    JournalView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.journal"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "book.fill"
                    )
                }
                NavigationLink {
                    WebsiteView()
                } label: {
                    AppHubRow(
                        title: aegisLocalized("tab.website"),
                        subtitle: aegisLocalized("apphub.openModule"),
                        systemImage: "globe"
                    )
                }
            }
        }
        .navigationTitle(aegisLocalized("tab.tools"))
    }
}

private struct AppHubRow: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } icon: {
            Image(systemName: systemImage)
        }
        .accessibilityElement(children: .combine)
    }
}
