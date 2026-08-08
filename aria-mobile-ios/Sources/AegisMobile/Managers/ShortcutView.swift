import SwiftUI

public struct ShortcutView: View {
    @Environment(ShortcutManager.self) private var shortcutManager
    @State private var showExecutionResult = false
    @State private var executionResult: ShortcutResult?
    @State private var selectedParameters: [String: String] = [:]
    @State private var parameterShortcut: AppShortcut?

    public init() {}

    public var body: some View {
        List {
            Section(String(localized: "shortcut.section.enabled")) {
                Text(String(localized: "shortcut.section.enabled.count: \(shortcutManager.enabledCount)"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            ForEach(ShortcutCategory.allCases) { category in
                Section {
                    ForEach(shortcutManager.shortcuts(for: category)) { shortcut in
                        ShortcutRow(shortcut: shortcut) {
                            if shortcut.parameters.isEmpty {
                                let result = shortcutManager.executeShortcut(shortcut)
                                handleResult(result)
                            } else {
                                parameterShortcut = shortcut
                                selectedParameters = [:]
                                for param in shortcut.parameters {
                                    selectedParameters[param.name] = param.options.first ?? ""
                                }
                            }
                        }
                    }
                } header: {
                    Label(category.label, systemImage: category.icon)
                }
            }

            if !shortcutManager.shortcutHistory.isEmpty {
                Section(String(localized: "shortcut.section.history")) {
                    ForEach(shortcutManager.shortcutHistory.prefix(10)) { entry in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.shortcutName)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            if !entry.parameters.isEmpty {
                                Text(entry.parameters.map { "\($0.key): \($0.value)" }.joined(separator: ", "))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Text(entry.executedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                    }

                    Button(String(localized: "shortcut.history.clear")) {
                        shortcutManager.clearHistory()
                    }
                    .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle(String(localized: "shortcut.title"))
        .sheet(item: $parameterShortcut) { shortcut in
            ParameterSheet(shortcut: shortcut, parameters: selectedParameters) { params in
                let result = shortcutManager.executeShortcut(shortcut, parameters: params)
                handleResult(result)
            }
        }
        .alert(String(localized: "shortcut.result.title"), isPresented: $showExecutionResult) {
            Button(String(localized: "common.ok")) {}
        } message: {
            switch executionResult {
            case .navigateTo(let dest):
                Text(String(localized: "shortcut.result.navigate: \(dest.rawValue)"))
            case .performAction(let action):
                switch action {
                case .export(let format):
                    Text(String(localized: "shortcut.result.export: \(format)"))
                case .search(let query):
                    Text(String(localized: "shortcut.result.search: \(query)"))
                }
            case .failure(let msg):
                Text(msg)
            case .none:
                EmptyView()
            }
        }
    }

    private func handleResult(_ result: ShortcutResult) {
        executionResult = result
        showExecutionResult = true
    }
}

// MARK: - Shortcut Row

private struct ShortcutRow: View {
    let shortcut: AppShortcut
    let onExecute: () -> Void

    var body: some View {
        Button(action: onExecute) {
            HStack {
                Image(systemName: shortcut.icon)
                    .frame(width: 24)
                    .foregroundStyle(shortcut.isEnabled ? .blue : .secondary)
                VStack(alignment: .leading) {
                    Text(shortcut.name)
                        .foregroundStyle(shortcut.isEnabled ? .primary : .secondary)
                    Text(shortcut.description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if !shortcut.parameters.isEmpty {
                    Image(systemName: "command")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if shortcut.isEnabled {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(shortcut.name)
        .accessibilityHint(shortcut.description)
    }
}

// MARK: - Parameter Sheet

private struct ParameterSheet: View {
    let shortcut: AppShortcut
    let parameters: [String: String]
    let onExecute: ([String: String]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var currentParams: [String: String] = [:]

    var body: some View {
        NavigationStack {
            Form {
                ForEach(shortcut.parameters) { param in
                    Section(param.name) {
                        if param.options.isEmpty {
                            TextField(param.name, text: Binding(
                                get: { currentParams[param.name] ?? "" },
                                set: { currentParams[param.name] = $0 }
                            ))
                        } else {
                            Picker(param.name, selection: Binding(
                                get: { currentParams[param.name] ?? param.options.first ?? "" },
                                set: { currentParams[param.name] = $0 }
                            )) {
                                ForEach(param.options, id: \.self) { option in
                                    Text(option).tag(option)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(shortcut.name)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "common.cancel")) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "shortcut.execute")) {
                        onExecute(currentParams)
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            currentParams = parameters
        }
    }
}

// MARK: - Quick Action Row

public struct QuickActionRow: View {
    let action: QuickAction
    let onExecute: () -> Void

    public init(action: QuickAction, onExecute: @escaping () -> Void) {
        self.action = action
        self.onExecute = onExecute
    }

    public var body: some View {
        Button(action: onExecute) {
            VStack(spacing: 4) {
                Image(systemName: action.icon)
                    .font(.title2)
                    .foregroundStyle(.blue)
                Text(action.name)
                    .font(.caption)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(.blue.opacity(0.05), in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(action.name)
    }
}

// MARK: - Shortcut Stats

public struct ShortcutStatsView: View {
    @Environment(ShortcutManager.self) private var shortcutManager

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(localized: "shortcut.stats.title"))
                .font(.headline)
            HStack {
                StatTile(title: String(localized: "shortcut.stats.total"), value: "\(shortcutManager.shortcuts.count)", icon: "bolt.fill")
                StatTile(title: String(localized: "shortcut.stats.enabled"), value: "\(shortcutManager.enabledCount)", icon: "checkmark.circle.fill")
                StatTile(title: String(localized: "shortcut.stats.executions"), value: "\(shortcutManager.shortcutHistory.count)", icon: "clock.fill")
            }
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}
