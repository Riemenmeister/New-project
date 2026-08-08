import SwiftUI

public struct NodeRPGView: View {
    @Environment(AegisImportStore.self) private var store
    @Environment(NotificationManager.self) private var notificationManager
    @State private var rpgStore = NodeRPGStore()
    @State private var selectedNodeID: Int?
    @State private var showStats = false
    @State private var showResetConfirm = false

    private var selectedNode: NodeRPGNode? {
        guard let selectedNodeID else { return nil }
        return rpgStore.nodes.first { $0.id == selectedNodeID }
    }

    private var importedHostBonus: Int {
        min(store.latestHosts.count, 6)
    }

    public init() {}

    public var body: some View {
        List {
            TrainingHeaderSection(
                energy: rpgStore.energy,
                insight: rpgStore.insight,
                fortifiedCount: rpgStore.fortifiedCount,
                importedHostBonus: importedHostBonus,
                showStats: $showStats
            )

            if showStats {
                StatsSection(store: rpgStore)
            }

            Section(String(localized: "rpg.section.grid")) {
                NodeGridSection(
                    nodes: rpgStore.nodes,
                    selectedNodeID: selectedNodeID,
                    select: selectNode
                )
                .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
            }

            Section(String(localized: "rpg.section.action")) {
                if let selectedNode {
                    SelectedNodeSection(
                        node: selectedNode,
                        canTrain: rpgStore.energy > 0,
                        train: trainSelectedNode,
                        stabilize: stabilizeSelectedNode,
                        rest: { rpgStore.rest() }
                    )
                } else {
                    ContentUnavailableView(
                        String(localized: "rpg.noneselected"),
                        systemImage: "circle.grid.3x3",
                        description: Text(String(localized: "rpg.noneselected.description"))
                    )
                }
            }

            Section(String(localized: "rpg.section.questlog")) {
                ForEach(rpgStore.log.suffix(5).reversed(), id: \.self) { entry in
                    Text(entry)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }

            Section {
                Button(role: .destructive) {
                    showResetConfirm = true
                } label: {
                    Label(String(localized: "rpg.reset"), systemImage: "arrow.counterclockwise")
                }
            }
        }
        .navigationTitle(String(localized: "tab.training"))
        .alert(String(localized: "rpg.reset.confirm"), isPresented: $showResetConfirm) {
            Button(String(localized: "common.cancel"), role: .cancel) {}
            Button(String(localized: "common.reset"), role: .destructive) {
                rpgStore.resetGame()
                selectedNodeID = nil
            }
        } message: {
            Text(String(localized: "rpg.reset.message"))
        }
    }

    private func selectNode(_ node: NodeRPGNode) {
        selectedNodeID = node.id
        rpgStore.appendLog(String(localized: "rpg.node.focused \(node.coordinate)"))
    }

    private func trainSelectedNode() {
        guard let selectedNodeID else { return }
        let previousActions = rpgStore.totalTrainingActions
        rpgStore.trainNode(id: selectedNodeID, hostBonus: importedHostBonus)
        let newActions = rpgStore.totalTrainingActions
        if newActions > 0 && newActions % 10 == 0 && newActions != previousActions {
            notificationManager.sendTrainingMilestone(count: newActions)
        }
    }

    private func stabilizeSelectedNode() {
        guard let selectedNodeID else { return }
        rpgStore.stabilizeNode(id: selectedNodeID)
    }
}

private struct TrainingHeaderSection: View {
    let energy: Int
    let insight: Int
    let fortifiedCount: Int
    let importedHostBonus: Int
    @Binding var showStats: Bool

    var body: some View {
        Section(String(localized: "rpg.section.status")) {
            HStack {
                StatTile(label: String(localized: "rpg.energy"), value: "\(energy)")
                StatTile(label: String(localized: "rpg.insight"), value: "\(insight)")
                StatTile(label: String(localized: "rpg.fortified"), value: "\(fortifiedCount)/64")
            }

            HStack {
                Text("\(String(localized: "rpg.hostbonus"))+\(importedHostBonus)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    showStats.toggle()
                } label: {
                    Label(showStats: showStats ? String(localized: "rpg.less") : String(localized: "rpg.section.stats"), systemImage: showStats ? "chevron.up" : "chevron.down")
                        .font(.caption)
                }
                .accessibilityLabel(showStats ? String(localized: "accessibility.rpg.stats.hide") : String(localized: "accessibility.rpg.stats.show"))
            }
        }
    }
}

private struct StatsSection: View {
    let store: NodeRPGStore

    var body: some View {
        Section(String(localized: "rpg.section.stats")) {
            LabeledContent(String(localized: "rpg.progress"), value: String(format: "%.0f%%", store.progressPercent))
            LabeledContent(String(localized: "rpg.avgstrength"), value: String(format: "%.1f", store.averageStrength))
            LabeledContent(String(localized: "rpg.avgresonance"), value: String(format: "%.1f", store.averageResonance))
            LabeledContent(String(localized: "rpg.avgdrift"), value: String(format: "%.1f", store.averageDrift))
            LabeledContent(String(localized: "rpg.highdrift"), value: "\(store.highDriftCount) \(String(localized: "rpg.nodes"))")
            LabeledContent(String(localized: "rpg.actions"), value: "\(store.totalTrainingActions)")
            LabeledContent(String(localized: "rpg.restcycles"), value: "\(store.totalRestCycles)")
        }
    }
}

private struct NodeGridSection: View {
    let nodes: [NodeRPGNode]
    let selectedNodeID: Int?
    let select: (NodeRPGNode) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 6), count: 8)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 6) {
            ForEach(nodes) { node in
                Button {
                    select(node)
                } label: {
                    Text(node.glyph)
                        .font(.system(.caption, design: .monospaced).weight(.bold))
                        .frame(maxWidth: .infinity)
                        .frame(height: 28)
                        .background(nodeColor(node), in: RoundedRectangle(cornerRadius: 6))
                        .overlay {
                            RoundedRectangle(cornerRadius: 6)
                                .stroke(selectedNodeID == node.id ? Color.primary : Color.clear, lineWidth: 2)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(String(localized: "rpg.node")) \(node.coordinate), \(String(localized: "rpg.strength")) \(node.strength)")
            }
        }
    }

    private func nodeColor(_ node: NodeRPGNode) -> Color {
        if node.strength >= 8 { return .green.opacity(0.28) }
        if node.drift >= 5 { return .orange.opacity(0.28) }
        return .blue.opacity(0.16)
    }
}

private struct SelectedNodeSection: View {
    let node: NodeRPGNode
    let canTrain: Bool
    let train: () -> Void
    let stabilize: () -> Void
    let rest: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("\(String(localized: "rpg.node")) \(node.coordinate)")
                    .font(.headline)
                Spacer()
                Text(node.role)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }

            HStack {
                StatTile(label: String(localized: "rpg.strength"), value: "\(node.strength)")
                StatTile(label: String(localized: "rpg.resonance"), value: "\(node.resonance)")
                StatTile(label: String(localized: "rpg.drift"), value: "\(node.drift)")
            }

            HStack {
                Button(String(localized: "rpg.train"), action: train)
                    .disabled(!canTrain)
                    .accessibilityHint(String(localized: "accessibility.rpg.train.hint"))
                Button(String(localized: "rpg.stabilize"), action: stabilize)
                    .disabled(!canTrain)
                    .accessibilityHint(String(localized: "accessibility.rpg.stabilize.hint"))
                Button(String(localized: "rpg.rest"), action: rest)
                    .accessibilityHint(String(localized: "accessibility.rpg.rest.hint"))
            }
            .buttonStyle(.bordered)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        NodeRPGView()
            .environment(AegisImportStore())
    }
}
