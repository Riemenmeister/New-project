import SwiftUI

public struct InteractiveWidgetView: View {
    @Environment(WidgetManager.self) private var widgetManager
    @State private var showActionSheet = false
    @State private var selectedAction: WidgetAction?

    public init() {}

    public var body: some View {
        List {
            Section(String(localized: "widget.section.widgets")) {
                ForEach(widgetManager.widgetConfigs) { config in
                    HStack {
                        Image(systemName: config.icon)
                            .frame(width: 24)
                            .foregroundStyle(config.isEnabled ? .blue : .secondary)
                        VStack(alignment: .leading) {
                            Text(config.name)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text(config.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text(config.family.label)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                        Toggle("", isOn: Binding(
                            get: { config.isEnabled },
                            set: { _ in widgetManager.toggleWidget(config) }
                        ))
                        .labelsHidden()
                        .tint(.green)
                    }
                }
            }

            Section(String(localized: "widget.section.actions")) {
                ForEach(widgetManager.widgetActions) { action in
                    Button {
                        selectedAction = action
                        showActionSheet = true
                    } label: {
                        HStack {
                            Image(systemName: action.icon)
                                .frame(width: 24)
                                .foregroundStyle(.blue)
                            Text(action.name)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.primary)
                }
            }

            if !widgetManager.liveActivities.isEmpty {
                Section(String(localized: "widget.section.liveactivities")) {
                    ForEach(widgetManager.liveActivities) { activity in
                        HStack {
                            Image(systemName: activity.type.icon)
                                .foregroundStyle(activity.isActive ? .blue : .secondary)
                            VStack(alignment: .leading) {
                                Text(activity.title)
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                Text(activity.subtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if activity.isActive {
                                Text(String(localized: "widget.liveactivity.active"))
                                    .font(.caption2)
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                }
            }

            if !widgetManager.widgetHistory.isEmpty {
                Section(String(localized: "widget.section.history")) {
                    ForEach(widgetManager.widgetHistory.prefix(10)) { entry in
                        HStack {
                            Text(entry.actionName)
                                .font(.subheadline)
                            Spacer()
                            Text(entry.executedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Button(String(localized: "widget.history.clear")) {
                        widgetManager.clearHistory()
                    }
                    .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle(String(localized: "widget.title"))
        .confirmationDialog(
            String(localized: "widget.action.confirm.title"),
            isPresented: $showActionSheet,
            titleVisibility: .visible
        ) {
            if let action = selectedAction {
                Button(action.name) {
                    let result = widgetManager.executeAction(action)
                    handleResult(result)
                }
            }
            Button(String(localized: "common.cancel"), role: .cancel) {}
        }
    }

    private func handleResult(_ result: WidgetActionResult) {
        // Navigation would be handled by the app coordinator
    }
}

// MARK: - Deep Link Handler

public struct DeepLinkHandler: ViewModifier {
    @Environment(WidgetManager.self) private var widgetManager

    public func body(content: Content) -> some View {
        content
            .onOpenURL { url in
                _ = widgetManager.executeDeepLink(url)
            }
    }
}

public extension View {
    func handleDeepLinks() -> some View {
        modifier(DeepLinkHandler())
    }
}

// MARK: - Widget Stats Card

public struct WidgetStatsCard: View {
    @Environment(WidgetManager.self) private var widgetManager

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "widget.stats.title"))
                .font(.headline)
            HStack {
                StatTile(title: String(localized: "widget.stats.widgets"), value: "\(widgetManager.enabledWidgetCount)", icon: "widget.small")
                StatTile(title: String(localized: "widget.stats.actions"), value: "\(widgetManager.widgetActions.count)", icon: "bolt.fill")
                StatTile(title: String(localized: "widget.stats.interactions"), value: "\(widgetManager.widgetHistory.count)", icon: "hand.tap")
            }
            if widgetManager.activeLiveActivityCount > 0 {
                HStack {
                    Image(systemName: "antenna.radiowaves.left.and.right")
                        .foregroundStyle(.green)
                    Text(String(localized: "widget.stats.liveactivities: \(widgetManager.activeLiveActivityCount)"))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Widget Configuration Row

public struct WidgetConfigRow: View {
    let config: WidgetConfig
    let onToggle: () -> Void

    public init(config: WidgetConfig, onToggle: @escaping () -> Void) {
        self.config = config
        self.onToggle = onToggle
    }

    public var body: some View {
        HStack {
            Image(systemName: config.icon)
                .frame(width: 32, height: 32)
                .foregroundStyle(config.isEnabled ? .blue : .secondary)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(config.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(config.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(config.family.label)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                Toggle("", isOn: Binding(
                    get: { config.isEnabled },
                    set: { _ in onToggle() }
                ))
                .labelsHidden()
                .tint(.green)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(config.name), \(config.family.label)")
        .accessibilityHint(config.isEnabled ? String(localized: "widget.config.disable") : String(localized: "widget.config.enable"))
    }
}

// MARK: - Live Activity Card

public struct LiveActivityCard: View {
    let activity: LiveActivity
    let onEnd: (() -> Void)?

    public init(activity: LiveActivity, onEnd: (() -> Void)? = nil) {
        self.activity = activity
        self.onEnd = onEnd
    }

    public var body: some View {
        HStack {
            Image(systemName: activity.type.icon)
                .font(.title2)
                .foregroundStyle(activity.isActive ? .blue : .secondary)

            VStack(alignment: .leading) {
                Text(activity.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Text(activity.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(activity.startDate.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            if activity.isActive, let onEnd {
                Button(String(localized: "widget.liveactivity.end")) {
                    onEnd()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}
