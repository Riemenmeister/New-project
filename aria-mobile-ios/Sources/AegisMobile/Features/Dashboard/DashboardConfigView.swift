import SwiftUI

public struct DashboardConfigView: View {
    @Environment(DashboardConfig.self) private var config
    @State private var editMode = EditMode.inactive

    public init() {}

    public var body: some View {
        List {
            // MARK: - Quick Actions
            Section(String(localized: "dashboardconfig.section.actions")) {
                HStack {
                    Button(String(localized: "dashboardconfig.showall")) {
                        config.showAll()
                    }
                    Spacer()
                    Button(String(localized: "dashboardconfig.hideall")) {
                        config.hideAll()
                    }
                }
                .buttonStyle(.bordered)
            }

            // MARK: - Widgets
            Section(String(localized: "dashboardconfig.section.widgets")) {
                ForEach($config.widgets) { $widget in
                    HStack {
                        Image(systemName: widget.id.systemImage)
                            .foregroundStyle(widget.isVisible ? .blue : .secondary)
                            .frame(width: 24)
                        VStack(alignment: .leading) {
                            Text(widget.id.label)
                                .font(.headline)
                            Text(widget.id.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Toggle("", isOn: $widget.isVisible)
                            .labelsHidden()
                            .tint(.blue)
                    }
                    .opacity(widget.isVisible ? 1.0 : 0.5)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(widget.id.label), \(widget.isVisible ? String(localized: "dashboardconfig.visible") : String(localized: "dashboardconfig.hidden"))")
                }
                .onMove { from, to in
                    config.moveWidget(from: from, to: to)
                }
            }

            // MARK: - Info
            Section(String(localized: "dashboardconfig.section.info")) {
                LabeledContent(String(localized: "dashboardconfig.visiblewidgets"), value: "\(config.visibleCount)/\(config.totalCount)")
                Text(String(localized: "dashboardconfig.info"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            // MARK: - Reset
            Section {
                Button(String(localized: "dashboardconfig.reset"), role: .destructive) {
                    config.resetToDefault()
                }
            }
        }
        .navigationTitle(String(localized: "dashboardconfig.title"))
        .environment(\.editMode, $editMode)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(editMode == .active ? String(localized: "dashboardconfig.done") : String(localized: "dashboardconfig.edit")) {
                    withAnimation {
                        editMode = editMode == .active ? .inactive : .active
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }
}
