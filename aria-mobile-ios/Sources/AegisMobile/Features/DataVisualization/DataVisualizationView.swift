import SwiftUI

public struct DataVisualizationView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(ChartManager.self) private var chartManager
    @Environment(AnalyticsManager.self) private var analytics
    @Environment(StorageAnalyzer.self) private var storage
    @State private var selectedSource: ChartDataSource = .dailyActivity
    @State private var showSettings = false

    public init() {}

    public var body: some View {
        List {
            // MARK: - Source Picker
            Section(aegisLocalized("visualization.section.source")) {
                sourcePicker
            }

            // MARK: - Chart
            Section(aegisLocalized("visualization.section.chart")) {
                let data = chartManager.prepareData(for: selectedSource, analytics: analytics, storage: storage)
                let aggregated = chartManager.aggregate(data, using: chartManager.selectedAggregation)
                let plan = chartManager.displayPlan(for: chartManager.selectedChartType, data: aggregated)
                let presented = chartManager.presentationData(for: plan.displayedChartType, data: aggregated)
                let summary = ChartDatasetSummary(data: aggregated)
                let presentationNotice = chartManager.presentationNotice(
                    for: plan.displayedChartType,
                    originalData: aggregated,
                    presentedData: presented
                )
                let evidenceCaption = chartManager.evidenceCaption(
                    for: selectedSource,
                    data: aggregated,
                    aggregation: chartManager.selectedAggregation
                )

                AegisChartView(
                    data: presented,
                    chartType: plan.displayedChartType,
                    title: selectedSource.label,
                    subtitle: evidenceCaption,
                    colors: chartManager.colorScheme.colors,
                    showGridLines: chartManager.showGridLines,
                    showDataLabels: chartManager.showDataLabels,
                    animationEnabled: chartManager.animationEnabled,
                    maxHeight: primaryChartHeight
                )
                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))

                ChartReadinessNotice(
                    plan: plan
                )
                ChartPresentationNotice(
                    message: presentationNotice
                )
                ChartValueSummary(summary: summary)

                chartTypeControl

                // Aggregation Picker
                Picker(aegisLocalized("visualization.aggregation"), selection: $chartManager.selectedAggregation) {
                    ForEach(ChartAggregation.allCases) { agg in
                        Text(agg.label).tag(agg)
                    }
                }
                .accessibilityLabel(aegisLocalized("accessibility.visualization.aggregation"))
            }

            // MARK: - Quick Stats
            Section(aegisLocalized("visualization.section.stats")) {
                StatCardWithChart(
                    title: aegisLocalized("visualization.stat.launches"),
                    value: "\(analytics.appLaunchCount)",
                    data: chartManager.prepareData(for: .dailyActivity, analytics: analytics, storage: storage),
                    color: ChartColorPalette.blue
                )

                StatCardWithChart(
                    title: aegisLocalized("visualization.stat.features"),
                    value: "\(analytics.totalFeatureUses)",
                    subtitle: analytics.mostUsedFeature?.label,
                    data: chartManager.prepareData(for: .featureUsage, analytics: analytics, storage: storage),
                    color: ChartColorPalette.olive
                )

                StatCardWithChart(
                    title: aegisLocalized("visualization.stat.storage"),
                    value: storage.formattedSize(storage.totalStorageBytes),
                    data: chartManager.prepareData(for: .storageDistribution, analytics: analytics, storage: storage),
                    color: ChartColorPalette.orange
                )
            }

            // MARK: - All Charts Overview
            Section(aegisLocalized("visualization.section.overview")) {
                ForEach(chartManager.configs.filter(\.isVisible)) { config in
                    let data = chartManager.prepareData(for: config.dataSource, analytics: analytics, storage: storage)
                    let aggregated = chartManager.aggregate(data, using: config.aggregation)
                    let plan = chartManager.displayPlan(for: config.chartType, data: aggregated)
                    let presented = chartManager.presentationData(for: plan.displayedChartType, data: aggregated)
                    let presentationNotice = chartManager.presentationNotice(
                        for: plan.displayedChartType,
                        originalData: aggregated,
                        presentedData: presented
                    )
                    let summary = ChartDatasetSummary(data: aggregated)
                    let evidenceCaption = chartManager.evidenceCaption(
                        for: config.dataSource,
                        data: aggregated,
                        aggregation: config.aggregation
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        AegisChartView(
                            data: presented,
                            chartType: plan.displayedChartType,
                            title: config.title,
                            subtitle: evidenceCaption,
                            colors: chartManager.colorScheme.colors,
                            showGridLines: chartManager.showGridLines,
                            showDataLabels: chartManager.showDataLabels,
                            maxHeight: overviewChartHeight(for: config)
                        )
                        ChartReadinessNotice(
                            plan: plan
                        )
                        ChartPresentationNotice(
                            message: presentationNotice
                        )
                        ChartValueSummary(summary: summary)
                    }
                    .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(summary.accessibilitySummary(
                        title: config.title,
                        evidenceCaption: evidenceCaption,
                        displayPlan: plan,
                        presentationNotice: presentationNotice
                    ))
                }
            }

            // MARK: - Settings
            Section(aegisLocalized("visualization.section.settings")) {
                Toggle(aegisLocalized("visualization.showGridLines"), isOn: $chartManager.showGridLines)
                    .accessibilityHint(aegisLocalized("accessibility.visualization.gridlines.hint"))

                Toggle(aegisLocalized("visualization.showDataLabels"), isOn: $chartManager.showDataLabels)
                    .accessibilityHint(aegisLocalized("accessibility.visualization.labels.hint"))

                Toggle(aegisLocalized("visualization.animation"), isOn: $chartManager.animationEnabled)
                    .accessibilityHint(aegisLocalized("accessibility.visualization.animation.hint"))

                Picker(aegisLocalized("visualization.colorScheme"), selection: $chartManager.colorScheme) {
                    ForEach(ChartColorScheme.allCases) { scheme in
                        Text(scheme.label).tag(scheme)
                    }
                }
                .accessibilityLabel(aegisLocalized("accessibility.visualization.colorScheme"))

                Button(aegisLocalized("visualization.resetDefaults"), role: .destructive) {
                    chartManager.resetToDefaults()
                }
                .accessibilityHint(aegisLocalized("accessibility.visualization.reset.hint"))
            }
        }
        .navigationTitle(aegisLocalized("visualization.title"))
    }

    @ViewBuilder
    private var sourcePicker: some View {
        if horizontalSizeClass == .compact {
            Picker(aegisLocalized("visualization.source"), selection: $selectedSource) {
                ForEach(ChartDataSource.allCases) { source in
                    Label(source.label, systemImage: source.icon).tag(source)
                }
            }
            .pickerStyle(.menu)
            .accessibilityLabel(aegisLocalized("accessibility.visualization.source"))
        } else {
            Picker(aegisLocalized("visualization.source"), selection: $selectedSource) {
                ForEach(ChartDataSource.allCases) { source in
                    Label(source.label, systemImage: source.icon).tag(source)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityLabel(aegisLocalized("accessibility.visualization.source"))
        }
    }

    @ViewBuilder
    private var chartTypeControl: some View {
        if horizontalSizeClass == .compact {
            VStack(alignment: .leading, spacing: 8) {
                Text(aegisLocalized("visualization.chartType"))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                LazyVGrid(columns: compactChartTypeColumns, alignment: .leading, spacing: 8) {
                    ForEach(ChartType.allCases) { type in
                        chartTypeButton(for: type)
                    }
                }
            }
        } else {
            HStack {
                Text(aegisLocalized("visualization.chartType"))
                    .font(.caption)
                Spacer()
                ForEach(ChartType.allCases) { type in
                    chartTypeButton(for: type)
                }
            }
        }
    }

    private var compactChartTypeColumns: [GridItem] {
        [GridItem(.adaptive(minimum: 44), spacing: 8)]
    }

    private var primaryChartHeight: CGFloat {
        horizontalSizeClass == .compact ? 220 : 250
    }

    private func overviewChartHeight(for config: ChartConfig) -> CGFloat {
        if horizontalSizeClass == .compact {
            return min(config.maxHeight, 220)
        }
        return config.maxHeight
    }

    private func chartTypeButton(for type: ChartType) -> some View {
        Button {
            chartManager.selectedChartType = type
        } label: {
            Image(systemName: type.icon)
                .foregroundStyle(chartManager.selectedChartType == type ? ChartColorPalette.blue : .secondary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.bordered)
        .accessibilityLabel(type.label)
        .accessibilityAddTraits(chartManager.selectedChartType == type ? .isSelected : [])
    }
}

// MARK: - Chart Readiness Notice

private struct ChartReadinessNotice: View {
    let plan: ChartDisplayPlan

    var body: some View {
        if let message = plan.noticeMessage {
            VStack(alignment: .leading, spacing: 4) {
                Label(message, systemImage: "exclamationmark.triangle")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if let fallbackMessage = plan.fallbackMessage {
                    Text(fallbackMessage)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 4)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(plan.accessibilityNoticeMessage)
        }
    }
}

// MARK: - Chart Value Summary

private struct ChartValueSummary: View {
    let summary: ChartDatasetSummary

    var body: some View {
        Label(summary.visibleSummary, systemImage: "number")
            .font(.caption2)
            .foregroundStyle(.secondary)
            .padding(.vertical, 2)
            .accessibilityLabel(summary.visibleSummary)
    }
}

// MARK: - Chart Presentation Notice

private struct ChartPresentationNotice: View {
    let message: String?

    var body: some View {
        if let message {
            Label(message, systemImage: "info.circle")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.vertical, 4)
                .accessibilityLabel(message)
        }
    }
}

// MARK: - Chart Config Editor

public struct ChartConfigEditorView: View {
    @Environment(ChartManager.self) private var chartManager
    let config: ChartConfig
    @Environment(\.dismiss) private var dismiss

    public init(config: ChartConfig) {
        self.config = config
    }

    private var maxHeightLabel: String {
        "\(aegisLocalized("chartConfig.maxHeight")): \(Int(config.maxHeight))"
    }

    public var body: some View {
        List {
            Section(aegisLocalized("chartConfig.section.general")) {
                LabeledContent(aegisLocalized("chartConfig.title"), value: config.title)
                LabeledContent(aegisLocalized("chartConfig.source"), value: config.dataSource.label)
            }

            Section(aegisLocalized("chartConfig.section.style")) {
                Picker(aegisLocalized("chartConfig.chartType"), selection: Binding(
                    get: { config.chartType },
                    set: { newValue in
                        chartManager.updateConfig(ChartConfig(
                            id: config.id,
                            title: config.title,
                            dataSource: config.dataSource,
                            chartType: newValue,
                            aggregation: config.aggregation,
                            isVisible: config.isVisible,
                            maxHeight: config.maxHeight
                        ))
                    }
                )) {
                    ForEach(ChartType.allCases) { type in
                        Label(type.label, systemImage: type.icon).tag(type)
                    }
                }

                Picker(aegisLocalized("chartConfig.aggregation"), selection: Binding(
                    get: { config.aggregation },
                    set: { newValue in
                        chartManager.updateConfig(ChartConfig(
                            id: config.id,
                            title: config.title,
                            dataSource: config.dataSource,
                            chartType: config.chartType,
                            aggregation: newValue,
                            isVisible: config.isVisible,
                            maxHeight: config.maxHeight
                        ))
                    }
                )) {
                    ForEach(ChartAggregation.allCases) { agg in
                        Text(agg.label).tag(agg)
                    }
                }
            }

            Section(aegisLocalized("chartConfig.section.display")) {
                Toggle(aegisLocalized("chartConfig.visible"), isOn: Binding(
                    get: { config.isVisible },
                    set: { newValue in
                        chartManager.updateConfig(ChartConfig(
                            id: config.id,
                            title: config.title,
                            dataSource: config.dataSource,
                            chartType: config.chartType,
                            aggregation: config.aggregation,
                            isVisible: newValue,
                            maxHeight: config.maxHeight
                        ))
                    }
                ))

                VStack(alignment: .leading) {
                    Text(maxHeightLabel)
                    Slider(value: Binding(
                        get: { config.maxHeight },
                        set: { newValue in
                            chartManager.updateConfig(ChartConfig(
                                id: config.id,
                                title: config.title,
                                dataSource: config.dataSource,
                                chartType: config.chartType,
                                aggregation: config.aggregation,
                                isVisible: config.isVisible,
                                maxHeight: newValue
                            ))
                        }
                    ), in: 80...400, step: 20)
                }
            }
        }
        .navigationTitle(config.title)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(aegisLocalized("common.done")) {
                    dismiss()
                }
            }
        }
    }
}
