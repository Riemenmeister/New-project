import SwiftUI
import Charts

// MARK: - ChartView (Reusable)

public struct AegisChartView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let data: [ChartDataPoint]
    let chartType: ChartType
    let title: String
    let subtitle: String?
    let colors: [Color]
    let showGridLines: Bool
    let showDataLabels: Bool
    let animationEnabled: Bool
    let maxHeight: CGFloat

    public init(
        data: [ChartDataPoint],
        chartType: ChartType = .bar,
        title: String = "",
        subtitle: String? = nil,
        colors: [Color] = ChartColorPalette.primary,
        showGridLines: Bool = true,
        showDataLabels: Bool = false,
        animationEnabled: Bool = true,
        maxHeight: CGFloat = 200
    ) {
        self.data = data
        self.chartType = chartType
        self.title = title
        self.subtitle = subtitle
        self.colors = colors
        self.showGridLines = showGridLines
        self.showDataLabels = showDataLabels
        self.animationEnabled = animationEnabled
        self.maxHeight = maxHeight
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !title.isEmpty {
                Text(title)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
            }
            if let subtitle, !subtitle.isEmpty {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if plottableData.isEmpty {
                emptyView
            } else {
                chartContent
            }
        }
        .accessibilityLabel(accessibilityTitle)
        .accessibilityValue(datasetSummary.accessibilityValue)
    }

    // MARK: - Empty View

    private var emptyView: some View {
        VStack(spacing: 8) {
            Image(systemName: "chart.bar.drought")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text(aegisLocalized("chart.noData"))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: maxHeight)
        .accessibilityLabel(aegisLocalized("chart.noData"))
    }

    // MARK: - Chart Content

    @ViewBuilder
    private var chartContent: some View {
        switch chartType {
        case .bar:
            barChart
        case .line:
            lineChart
        case .pie:
            pieChart
        case .area:
            areaChart
        case .scatter:
            scatterChart
        }
    }

    // MARK: - Bar Chart

    private var barChart: some View {
        Chart(plottableData) { point in
            let index = plottableData.firstIndex(where: { $0.id == point.id }) ?? 0
            BarMark(
                x: .value(aegisLocalized("chart.axis.label"), point.label),
                y: .value(aegisLocalized("chart.axis.value"), point.value)
            )
            .foregroundStyle(color(for: point))
            .annotation(position: .top, alignment: .center) {
                if shouldShowDataLabel(at: index, totalCount: plottableData.count) {
                    Text(point.formattedValue)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .chartXAxis {
            chartXAxis
        }
        .chartYAxis {
            chartYAxis
        }
        .chartLegend(position: .bottom, spacing: 8) {
            if Set(plottableData.map(\.category)).count > 1 {
                legendContent
            }
        }
        .frame(height: maxHeight)
        .animation(animationEnabled ? .easeInOut(duration: 0.5) : nil, value: plottableData.map(\.value))
    }

    // MARK: - Line Chart

    @ViewBuilder
    private var lineChart: some View {
        if indexedDateData.count == plottableData.count {
            Chart(indexedDateData) { item in
                LineMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.date),
                    y: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(color(for: item.point))
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.date),
                    y: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(color(for: item.point))
                .symbolSize(6)
                .annotation(position: .top, alignment: .center) {
                    valueLabel(for: item.point, index: item.index, totalCount: indexedDateData.count)
                }
            }
            .chartXAxis {
                chartXAxis
            }
            .chartYAxis {
                chartYAxis
            }
            .chartLegend(position: .bottom, spacing: 8) {
                if Set(plottableData.map(\.category)).count > 1 {
                    legendContent
                }
            }
            .frame(height: maxHeight)
            .animation(animationEnabled ? .easeInOut(duration: 0.5) : nil, value: plottableData.map(\.value))
        } else if indexedNumericData.count == plottableData.count {
            Chart(indexedNumericData) { item in
                LineMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.xValue),
                    y: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(color(for: item.point))
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.xValue),
                    y: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(color(for: item.point))
                .symbolSize(6)
                .annotation(position: .top, alignment: .center) {
                    valueLabel(for: item.point, index: item.index, totalCount: indexedNumericData.count)
                }
            }
            .chartXAxis {
                chartXAxis
            }
            .chartYAxis {
                chartYAxis
            }
            .chartLegend(position: .bottom, spacing: 8) {
                if Set(plottableData.map(\.category)).count > 1 {
                    legendContent
                }
            }
            .frame(height: maxHeight)
            .animation(animationEnabled ? .easeInOut(duration: 0.5) : nil, value: plottableData.map(\.value))
        } else {
            Chart(indexedData) { item in
                LineMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.point.label),
                    y: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(color(for: item.point))
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.point.label),
                    y: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(color(for: item.point))
                .symbolSize(6)
                .annotation(position: .top, alignment: .center) {
                    valueLabel(for: item.point, index: item.index, totalCount: indexedData.count)
                }
            }
            .chartXAxis {
                chartXAxis
            }
            .chartYAxis {
                chartYAxis
            }
            .chartLegend(position: .bottom, spacing: 8) {
                if Set(plottableData.map(\.category)).count > 1 {
                    legendContent
                }
            }
            .frame(height: maxHeight)
            .animation(animationEnabled ? .easeInOut(duration: 0.5) : nil, value: plottableData.map(\.value))
        }
    }

    // MARK: - Pie Chart

    @ViewBuilder
    private var pieChart: some View {
        if indexedPieData.isEmpty {
            emptyView
        } else {
            Chart(indexedPieData) { item in
                SectorMark(
                    angle: .value(aegisLocalized("chart.axis.value"), item.point.value),
                    innerRadius: .ratio(0.6),
                    angularInset: 1.5
                )
                .foregroundStyle(paletteColor(at: item.index))
                .cornerRadius(4)
                .annotation(position: .overlay) {
                    if shouldShowDataLabel(at: item.index, totalCount: indexedPieData.count) {
                        VStack(spacing: 2) {
                            Text(item.point.formattedValue)
                                .font(.caption2)
                                .fontWeight(.bold)
                            Text(item.point.label)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .chartLegend(position: .bottom, spacing: 8) {
                pieLegendContent
            }
            .frame(height: maxHeight)
            .animation(animationEnabled ? .easeInOut(duration: 0.5) : nil, value: indexedPieData.map(\.point.value))
        }
    }

    // MARK: - Area Chart

    @ViewBuilder
    private var areaChart: some View {
        if indexedDateData.count == plottableData.count {
            Chart(indexedDateData) { item in
                AreaMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.date),
                    yStart: .value(aegisLocalized("chart.axis.value"), 0),
                    yEnd: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(areaGradient(for: item.point))
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.date),
                    y: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(color(for: item.point))
                .interpolationMethod(.catmullRom)
            }
            .chartXAxis {
                chartXAxis
            }
            .chartYAxis {
                chartYAxis
            }
            .chartLegend(position: .bottom, spacing: 8) {
                if Set(plottableData.map(\.category)).count > 1 {
                    legendContent
                }
            }
            .frame(height: maxHeight)
            .animation(animationEnabled ? .easeInOut(duration: 0.5) : nil, value: plottableData.map(\.value))
        } else if indexedNumericData.count == plottableData.count {
            Chart(indexedNumericData) { item in
                AreaMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.xValue),
                    yStart: .value(aegisLocalized("chart.axis.value"), 0),
                    yEnd: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(areaGradient(for: item.point))
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.xValue),
                    y: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(color(for: item.point))
                .interpolationMethod(.catmullRom)
            }
            .chartXAxis {
                chartXAxis
            }
            .chartYAxis {
                chartYAxis
            }
            .chartLegend(position: .bottom, spacing: 8) {
                if Set(plottableData.map(\.category)).count > 1 {
                    legendContent
                }
            }
            .frame(height: maxHeight)
            .animation(animationEnabled ? .easeInOut(duration: 0.5) : nil, value: plottableData.map(\.value))
        } else {
            Chart(indexedData) { item in
                AreaMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.point.label),
                    yStart: .value(aegisLocalized("chart.axis.value"), 0),
                    yEnd: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(areaGradient(for: item.point))
                .interpolationMethod(.catmullRom)

                LineMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.point.label),
                    y: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(color(for: item.point))
                .interpolationMethod(.catmullRom)
            }
            .chartXAxis {
                chartXAxis
            }
            .chartYAxis {
                chartYAxis
            }
            .chartLegend(position: .bottom, spacing: 8) {
                if Set(plottableData.map(\.category)).count > 1 {
                    legendContent
                }
            }
            .frame(height: maxHeight)
            .animation(animationEnabled ? .easeInOut(duration: 0.5) : nil, value: plottableData.map(\.value))
        }
    }

    // MARK: - Scatter Chart

    @ViewBuilder
    private var scatterChart: some View {
        if indexedScatterData.isEmpty {
            emptyView
        } else {
            Chart(indexedScatterData) { item in
                PointMark(
                    x: .value(aegisLocalized("chart.axis.label"), item.plottedXValue),
                    y: .value(aegisLocalized("chart.axis.value"), item.point.value)
                )
                .foregroundStyle(color(for: item.point, in: scatterPoints))
                .symbolSize(8)
                .annotation(position: .top, alignment: .center) {
                    if shouldShowDataLabel(at: item.index, totalCount: indexedScatterData.count) {
                        Text(item.point.label)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .chartXAxis {
                chartXAxis
            }
            .chartYAxis {
                chartYAxis
            }
            .chartLegend(position: .bottom, spacing: 8) {
                if Set(scatterPoints.map(\.category)).count > 1 {
                    scatterLegendContent
                }
            }
            .frame(height: maxHeight)
            .animation(animationEnabled ? .easeInOut(duration: 0.5) : nil, value: indexedScatterData.map(\.point.value))
        }
    }

    // MARK: - Legend

    @ViewBuilder
    private var legendContent: some View {
        let categories = Array(Set(plottableData.map(\.category))).sorted()
        let visibleCategories = Array(categories.prefix(legendVisibleCount(for: categories.count)))

        ForEach(Array(visibleCategories.enumerated()), id: \.offset) { index, category in
            HStack(spacing: 4) {
                Circle()
                    .fill(paletteColor(at: index))
                    .frame(width: 8, height: 8)
                Text(category)
                    .font(.caption2)
            }
        }
        if categories.count > visibleCategories.count {
            legendOverflowLabel(totalCount: categories.count, visibleCount: visibleCategories.count)
        }
    }

    @ViewBuilder
    private var pieLegendContent: some View {
        let visibleItems = Array(indexedPieData.prefix(legendVisibleCount(for: indexedPieData.count)))

        ForEach(visibleItems) { item in
            HStack(spacing: 4) {
                Circle()
                    .fill(paletteColor(at: item.index))
                    .frame(width: 8, height: 8)
                Text(item.point.label)
                    .font(.caption2)
            }
        }
        if indexedPieData.count > visibleItems.count {
            legendOverflowLabel(totalCount: indexedPieData.count, visibleCount: visibleItems.count)
        }
    }

    @ViewBuilder
    private var scatterLegendContent: some View {
        let categories = Array(Set(scatterPoints.map(\.category))).sorted()
        let visibleCategories = Array(categories.prefix(legendVisibleCount(for: categories.count)))

        ForEach(Array(visibleCategories.enumerated()), id: \.offset) { index, category in
            HStack(spacing: 4) {
                Circle()
                    .fill(paletteColor(at: index))
                    .frame(width: 8, height: 8)
                Text(category)
                    .font(.caption2)
            }
        }
        if categories.count > visibleCategories.count {
            legendOverflowLabel(totalCount: categories.count, visibleCount: visibleCategories.count)
        }
    }

    private func legendVisibleCount(for totalCount: Int) -> Int {
        if horizontalSizeClass == .compact {
            return min(4, totalCount)
        }
        return min(8, totalCount)
    }

    private func legendOverflowLabel(totalCount: Int, visibleCount: Int) -> some View {
        let hiddenCount = max(0, totalCount - visibleCount)
        return Text(aegisLocalizedFormat("chart.legend.more", "\(hiddenCount)"))
            .font(.caption2)
            .foregroundStyle(.secondary)
    }

    // MARK: - Axes

    @AxisContentBuilder
    private var chartXAxis: some AxisContent {
        AxisMarks(position: .bottom, values: .automatic(desiredCount: xAxisDesiredLabelCount)) { _ in
            AxisGridLine(stroke: gridStroke)
            AxisValueLabel()
        }
    }

    @AxisContentBuilder
    private var chartYAxis: some AxisContent {
        AxisMarks(position: .leading) { _ in
            AxisGridLine(stroke: gridStroke)
            AxisValueLabel()
        }
    }

    private var gridStroke: StrokeStyle {
        showGridLines ? StrokeStyle(lineWidth: 0.5) : StrokeStyle(lineWidth: 0)
    }

    private var xAxisDesiredLabelCount: Int {
        let count = plottableData.count
        if horizontalSizeClass == .compact {
            return min(4, max(2, count))
        }
        return min(8, max(2, count))
    }

    // MARK: - Color

    private func color(for point: ChartDataPoint) -> Color {
        color(for: point, in: plottableData)
    }

    private func color(for point: ChartDataPoint, in points: [ChartDataPoint]) -> Color {
        if Set(points.map(\.category)).count <= 1 {
            return paletteColor(at: 0)
        }
        let categories = Array(Set(points.map(\.category))).sorted()
        guard let index = categories.firstIndex(of: point.category) else { return paletteColor(at: 0) }
        return paletteColor(at: index)
    }

    private func paletteColor(at index: Int) -> Color {
        let palette = colors.isEmpty ? ChartColorPalette.primary : colors
        return ChartColorPalette.color(for: index, in: palette)
    }

    private func areaGradient(for point: ChartDataPoint) -> LinearGradient {
        LinearGradient(
            colors: [color(for: point).opacity(0.6), color(for: point).opacity(0.1)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func shouldShowDataLabel(at index: Int, totalCount: Int) -> Bool {
        showDataLabels && index < dataLabelVisibleCount(for: totalCount)
    }

    private func dataLabelVisibleCount(for totalCount: Int) -> Int {
        if horizontalSizeClass == .compact {
            return min(4, totalCount)
        }
        return min(8, totalCount)
    }

    @ViewBuilder
    private func valueLabel(for point: ChartDataPoint, index: Int, totalCount: Int) -> some View {
        if shouldShowDataLabel(at: index, totalCount: totalCount) {
            Text(point.formattedValue)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
    }

    private var indexedData: [IndexedChartDataPoint] {
        plottableData.enumerated().map { index, point in
            IndexedChartDataPoint(index: index, point: point)
        }
    }

    private var indexedDateData: [IndexedDateChartDataPoint] {
        plottableData.enumerated().compactMap { index, point in
            guard let date = point.date else { return nil }
            return IndexedDateChartDataPoint(index: index, point: point, date: date)
        }
    }

    private var indexedNumericData: [IndexedNumericChartDataPoint] {
        plottableData.enumerated().compactMap { index, point in
            guard let xValue = point.xValue, xValue.isFinite else { return nil }
            return IndexedNumericChartDataPoint(index: index, point: point, xValue: xValue)
        }
    }

    private var indexedPieData: [IndexedChartDataPoint] {
        plottableData.filter(\.isPositivePlottable).enumerated().map { index, point in
            IndexedChartDataPoint(index: index, point: point)
        }
    }

    private var indexedScatterData: [IndexedScatterDataPoint] {
        plottableData.enumerated().compactMap { index, point in
            guard let plottedXValue = point.plottedXValue else { return nil }
            return IndexedScatterDataPoint(index: index, point: point, plottedXValue: plottedXValue)
        }
    }

    private var scatterPoints: [ChartDataPoint] {
        indexedScatterData.map(\.point)
    }

    private var plottableData: [ChartDataPoint] {
        data.filter(\.isPlottable)
    }

    private var datasetSummary: ChartDatasetSummary {
        ChartDatasetSummary(data: data)
    }

    private var accessibilityTitle: String {
        let baseTitle = title.isEmpty ? chartType.label : title
        guard let subtitle, !subtitle.isEmpty else { return baseTitle }
        return "\(baseTitle). \(subtitle)"
    }
}

private struct IndexedChartDataPoint: Identifiable {
    let index: Int
    let point: ChartDataPoint

    var id: UUID { point.id }
}

private struct IndexedDateChartDataPoint: Identifiable {
    let index: Int
    let point: ChartDataPoint
    let date: Date

    var id: UUID { point.id }
}

private struct IndexedNumericChartDataPoint: Identifiable {
    let index: Int
    let point: ChartDataPoint
    let xValue: Double

    var id: UUID { point.id }
}

private struct IndexedScatterDataPoint: Identifiable {
    let index: Int
    let point: ChartDataPoint
    let plottedXValue: Double

    var id: UUID { point.id }
}

// MARK: - Mini Chart

public struct MiniChartView: View {
    let data: [ChartDataPoint]
    let color: Color
    let height: CGFloat

    public init(data: [ChartDataPoint], color: Color = ChartColorPalette.blue, height: CGFloat = 40) {
        self.data = data
        self.color = color
        self.height = height
    }

    public var body: some View {
        if plottableData.isEmpty {
            Rectangle()
                .fill(.quaternary)
                .frame(height: height)
                .clipShape(RoundedRectangle(cornerRadius: 8))
        } else if indexedDateData.count == plottableData.count {
            Chart(indexedDateData) { item in
                AreaMark(
                    x: .value("x", item.date),
                    yStart: .value("y", 0),
                    yEnd: .value("y", item.point.value)
                )
                .foregroundStyle(miniChartGradient)
                .interpolationMethod(.catmullRom)
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .accessibilityHidden(true)
        } else if indexedNumericData.count == plottableData.count {
            Chart(indexedNumericData) { item in
                AreaMark(
                    x: .value("x", item.xValue),
                    yStart: .value("y", 0),
                    yEnd: .value("y", item.point.value)
                )
                .foregroundStyle(miniChartGradient)
                .interpolationMethod(.catmullRom)
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .accessibilityHidden(true)
        } else {
            Chart(indexedData) { item in
                AreaMark(
                    x: .value("x", item.point.label),
                    yStart: .value("y", 0),
                    yEnd: .value("y", item.point.value)
                )
                .foregroundStyle(miniChartGradient)
                .interpolationMethod(.catmullRom)
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .frame(height: height)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .accessibilityHidden(true)
        }
    }

    private var indexedData: [IndexedChartDataPoint] {
        plottableData.enumerated().map { index, point in
            IndexedChartDataPoint(index: index, point: point)
        }
    }

    private var indexedDateData: [IndexedDateChartDataPoint] {
        plottableData.enumerated().compactMap { index, point in
            guard let date = point.date else { return nil }
            return IndexedDateChartDataPoint(index: index, point: point, date: date)
        }
    }

    private var indexedNumericData: [IndexedNumericChartDataPoint] {
        plottableData.enumerated().compactMap { index, point in
            guard let xValue = point.xValue, xValue.isFinite else { return nil }
            return IndexedNumericChartDataPoint(index: index, point: point, xValue: xValue)
        }
    }

    private var plottableData: [ChartDataPoint] {
        data.filter(\.isPlottable)
    }

    private var miniChartGradient: LinearGradient {
        LinearGradient(
            colors: [color.opacity(0.4), color.opacity(0.1)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

// MARK: - Stat Card with Chart

public struct StatCardWithChart: View {
    let title: String
    let value: String
    let subtitle: String?
    let data: [ChartDataPoint]
    let color: Color

    public init(title: String, value: String, subtitle: String? = nil, data: [ChartDataPoint], color: Color = ChartColorPalette.blue) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.data = data
        self.color = color
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            MiniChartView(data: data, color: color)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
    }

    private var accessibilitySummary: String {
        if let subtitle {
            return "\(title), \(value), \(subtitle)"
        }
        return "\(title), \(value)"
    }
}
