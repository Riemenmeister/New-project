import SwiftUI

public struct MergeView: View {
    @Environment(AegisImportStore.self) private var store
    @State private var mergeManager = ImportMergeManager()
    @State private var selectedBundleIDs: Set<UUID> = []
    @State private var selectedStrategy: MergeStrategy = .keepAll
    @State private var showMergeConfirmation = false
    @State private var showSuccessAlert = false
    @State private var analysis: MergeAnalysis?

    public init() {}

    private var selectedBundles: [AegisImportBundle] {
        store.bundles.filter { selectedBundleIDs.contains($0.id) }
    }

    public var body: some View {
        List {
            // MARK: - Selection
            Section(String(localized: "merge.section.select")) {
                if store.bundles.isEmpty {
                    ContentUnavailableView(
                        String(localized: "merge.empty"),
                        systemImage: "tray",
                        description: Text(String(localized: "merge.empty.description"))
                    )
                } else {
                    ForEach(store.bundles) { bundle in
                        Button {
                            toggleBundle(bundle.id)
                        } label: {
                            HStack {
                                Image(systemName: selectedBundleIDs.contains(bundle.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(selectedBundleIDs.contains(bundle.id) ? .blue : .secondary)
                                VStack(alignment: .leading) {
                                    Text(bundle.sourceName)
                                        .font(.headline)
                                    Text("\(bundle.hosts.count) Hosts, \(bundle.predictiveAlerts.count) \(String(localized: "import.hints"))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(bundle.sourceName), \(selectedBundleIDs.contains(bundle.id) ? String(localized: "merge.selected") : String(localized: "merge.unselected"))")
                    }
                }

                if store.bundles.count >= 2 {
                    HStack {
                        Button(String(localized: "merge.selectall")) {
                            selectedBundleIDs = Set(store.bundles.map(\.id))
                        }
                        Button(String(localized: "merge.deselectall")) {
                            selectedBundleIDs.removeAll()
                        }
                    }
                }
            }

            // MARK: - Analysis
            if let analysis {
                Section(String(localized: "merge.section.analysis")) {
                    LabeledContent(String(localized: "merge.totalbundles"), value: "\(analysis.totalBundles)")
                    LabeledContent(String(localized: "merge.totalhosts"), value: "\(analysis.totalHosts)")
                    LabeledContent(String(localized: "merge.totalalerts"), value: "\(analysis.totalAlerts)")
                    LabeledContent(String(localized: "merge.totalbaselines"), value: "\(analysis.totalBaselines)")

                    if analysis.hasDuplicates {
                        Divider()
                        Label(String(localized: "merge.duplicatesfound"), systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.orange)
                        LabeledContent(String(localized: "merge.hostduplicates"), value: "\(analysis.hostDuplicates)")
                        LabeledContent(String(localized: "merge.alertduplicates"), value: "\(analysis.alertDuplicates)")
                        LabeledContent(String(localized: "merge.baselineduplicates"), value: "\(analysis.baselineDuplicates)")
                    }
                }
            }

            // MARK: - Strategy
            Section(String(localized: "merge.section.strategy")) {
                Picker(String(localized: "merge.strategy"), selection: $selectedStrategy) {
                    ForEach(MergeStrategy.allCases) { strategy in
                        VStack(alignment: .leading) {
                            Text(strategy.label)
                            Text(strategy.description)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .tag(strategy)
                    }
                }
                .pickerStyle(.inline)
                .accessibilityLabel(String(localized: "merge.strategy"))
            }

            // MARK: - Preview
            if selectedBundleIDs.count >= 2 {
                Section(String(localized: "merge.section.preview")) {
                    let result = mergeManager.mergeBundles(selectedBundles, strategy: selectedStrategy)
                    Text(result.summary)
                        .font(.headline)
                    if result.totalRemoved > 0 {
                        LabeledContent(String(localized: "merge.hostsremoved"), value: "\(result.hostsRemoved)")
                        LabeledContent(String(localized: "merge.alertsremoved"), value: "\(result.alertsRemoved)")
                        LabeledContent(String(localized: "merge.baselinesremoved"), value: "\(result.baselinesRemoved)")
                    }
                }
            }

            // MARK: - Merge Button
            Section {
                Button {
                    showMergeConfirmation = true
                } label: {
                    Label(String(localized: "merge.execute"), systemImage: "arrow.triangle.merge")
                }
                .disabled(selectedBundleIDs.count < 2)
                .accessibilityHint(String(localized: "merge.execute.hint"))
            }
        }
        .navigationTitle(String(localized: "merge.title"))
        .onAppear { updateAnalysis() }
        .onChange(of: selectedBundleIDs) { _, _ in updateAnalysis() }
        .alert(String(localized: "merge.confirm.title"), isPresented: $showMergeConfirmation) {
            Button(String(localized: "common.cancel"), role: .cancel) {}
            Button(String(localized: "merge.confirm.yes"), role: .destructive) {
                performMerge()
            }
        } message: {
            Text(String(localized: "merge.confirm.message"))
        }
        .alert(String(localized: "merge.success"), isPresented: $showSuccessAlert) {
            Button(String(localized: "common.ok"), role: .cancel) {}
        }
        .accessibilityElement(children: .contain)
    }

    private func toggleBundle(_ id: UUID) {
        if selectedBundleIDs.contains(id) {
            selectedBundleIDs.remove(id)
        } else {
            selectedBundleIDs.insert(id)
        }
    }

    private func updateAnalysis() {
        guard selectedBundleIDs.count >= 2 else {
            analysis = nil
            return
        }
        analysis = mergeManager.analyzeDuplicates(bundles: selectedBundles)
    }

    private func performMerge() {
        let result = mergeManager.mergeBundles(selectedBundles, strategy: selectedStrategy)
        store.restoreBundles(store.bundles.filter { !selectedBundleIDs.contains($0.id) } + [result.mergedBundle])
        selectedBundleIDs.removeAll()
        analysis = nil
        showSuccessAlert = true
    }
}
