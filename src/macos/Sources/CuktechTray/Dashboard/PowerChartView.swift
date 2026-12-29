import SwiftUI
import Charts
import CuktechCore

enum LiveMetric: String, CaseIterable, Equatable {
    case power = "功率", voltage = "电压", current = "电流", combined = "综合", energy = "Wh", charge = "mAh"
    var unit: String {
        switch self {
        case .combined: "W / V / A"
        case .power: "W"
        case .voltage: "V"
        case .current: "A"
        case .energy: "Wh"
        case .charge: "mAh"
        }
    }
    var index: Int {
        switch self {
        case .combined, .power: 0
        case .voltage: 1
        case .current: 2
        case .energy: 3
        case .charge: 4
        }
    }
    var minimumRange: Double { self == .energy ? 0.1 : 1 }
    var isCumulative: Bool { self == .energy || self == .charge }
    func format(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(self == .energy ? 2 : 1)))
    }
    var isCombined: Bool { self == .combined }
}

/// 悬停只寻找最近的真实采样，不重新扫描全部曲线。
func nearestSampleIndex<T>(_ samples: [T], to time: Double, at: (T) -> Double, isOrdered: Bool = true) -> Int? {
    guard !samples.isEmpty else { return nil }
    if !isOrdered {
        return samples.indices.min { abs(at(samples[$0]) - time) < abs(at(samples[$1]) - time) }
    }
    var low = 0, high = samples.count
    while low < high {
        let middle = (low + high) / 2
        if at(samples[middle]) < time { low = middle + 1 } else { high = middle }
    }
    if low == 0 { return 0 }
    if low == samples.count { return low - 1 }
    return abs(at(samples[low]) - time) < abs(at(samples[low - 1]) - time) ? low : low - 1
}

struct PowerAxis: Equatable {
    let lower: Double
    let upper: Double
    let step: Double
    let ticks: [Double]

    init(maximum: Double, resolution: Double = 0.1) {
        lower = 0
        step = Self.niceStep(max(resolution, maximum * 1.12 / 3), resolution: resolution)
        upper = max(3 * resolution, ceil(maximum * 1.12 / step) * step)
        ticks = stride(from: 0.0, through: upper + step * 0.01, by: step).map { $0 }
    }

    private static func niceStep(_ raw: Double, resolution: Double) -> Double {
        let magnitude = pow(10.0, floor(log10(raw)))
        let steps = magnitude <= resolution ? [1.0, 2, 5, 10] : [1.0, 2, 2.5, 5, 10]
        return steps.first { $0 * magnitude >= raw }! * magnitude
    }

    init(values: [Double], minimumRange: Double) {
        self.init(domain: StableChartDomain(values: values, minimumRange: minimumRange))
    }

    init<T>(tracks: [[T]], ports: [Int], window: ClosedRange<Double>, minimumRange: Double,
            reading: (T) -> (time: Double, value: Double)) {
        self.init(domain: StableChartDomain(tracks: tracks, ports: ports, window: window,
                                            minimumRange: minimumRange, reading: reading))
    }

    private init(domain: StableChartDomain) {
        lower = domain.lower
        upper = domain.upper
        step = domain.step
        ticks = stride(from: lower, through: upper + step * 0.01, by: step).map { $0 }
    }
}

struct PowerChartView: View {
    @ObservedObject var model: PanelModel
    var compact = false
    var active = true
    @ViewState private var visibleInScroll = true
    @ViewState private var contentHeight: CGFloat?

    init(model: PanelModel, compact: Bool = false, active: Bool = true) {
        _model = ObservedObject(wrappedValue: model)
        self.compact = compact
        self.active = active
    }

    var body: some View {
        Group {
            if active && (visibleInScroll || contentHeight == nil) {
                PowerChartContent(model: model, compact: compact)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
                .transition(.opacity)
            } else {
                Color.clear.frame(height: contentHeight)
            }
        }
        .onScrollVisibilityChange(threshold: 0.01) { visibleInScroll = $0 }
    }
}

private struct PowerChartContent: View {
    private struct DisplayTracksKey: Equatable {
        let revision: UUID
        let projectionTime: Double
        let seconds: Int
        let metrics: Set<Int>
        let ports: [Int]
        let plotWidth: Int
    }
    private final class DisplayTracksCache {
        var key: DisplayTracksKey?
        var tracks = Array(repeating: [[PowerChartReading]](), count: 5)
    }
    @ObservedObject private var model: PanelModel
    let compact: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let projection: PowerChartProjection
    private let availablePorts: [Int]
    private let portNames: [String]
    private let shownPorts: [Int]
    private let metric: LiveMetric
    private let axis: PowerAxis
    private let seconds: Int
    private let connected: Bool
    private let now: Double
    private let wallClockOffset: Double
    private var tracks: [[PowerChartReading]] { projection.readings[metric.index] }
    @ViewState private var plotWidth: CGFloat = 0
    @ViewState private var displayTracksCache = DisplayTracksCache()
    @ViewState private var showSpanPopover = false
    @ViewState private var showMetricPopover = false
    @ViewState private var showCumulativePopover = false
    private var noOutput: Bool {
        connected && !shownPorts.isEmpty && shownPorts.allSatisfy { port in
            guard let sample = projection.latest[port] else { return false }
            return now - sample.monotonicTime <= projection.maximumSampleAge[port]
                && sample.data.isIdle && sample.data.power == 0
        }
    }
    private var zeroPortsOutsideAxis: [Int] {
        guard axis.lower > 0 else { return [] }
        return shownPorts.filter { tracks[$0].contains { $0.value == 0 } }
    }
    @ViewState private var selectedTime: Double?

    init(model: PanelModel, compact: Bool) {
        _model = ObservedObject(wrappedValue: model)
        self.compact = compact
        seconds = model.chartSeconds
        let availablePorts = Array(0..<4)
        let visible = model.chartVisiblePorts ?? Set(availablePorts)
        let shownPorts = availablePorts.filter { visible.contains($0) }
        let metric = model.chartMetric
        let projection = model.chartProjection(metrics: metric.isCombined ? [0, 1, 2] : [metric.index],
                                               ports: Set(shownPorts))
        self.projection = projection
        connected = model.snapshot.connected
        now = projection.now
        wallClockOffset = Date().timeIntervalSince1970 - PowerHistory.now
        self.availablePorts = availablePorts
        portNames = (1...4).map { PortData.portName($0) }
        self.shownPorts = shownPorts
        self.metric = metric
        axis = model.chartAxis(for: projection, metric: metric.isCombined ? .power : metric, ports: shownPorts)
    }

    private func selectedReading(port: Int, metric: LiveMetric) -> PowerChartReading? {
        guard let selectedTime else { return nil }
        let readings = projection.readings[metric.index][port]
        var low = 0, high = readings.count
        while low < high {
            let middle = (low + high) / 2
            if readings[middle].time <= selectedTime { low = middle + 1 } else { high = middle }
        }
        guard low > 0 else { return nil }
        let reading = readings[low - 1]
        let boundaries = projection.boundaries[port]
        var boundaryLow = 0, boundaryHigh = boundaries.count
        while boundaryLow < boundaryHigh {
            let middle = (boundaryLow + boundaryHigh) / 2
            if boundaries[middle] <= reading.time { boundaryLow = middle + 1 } else { boundaryHigh = middle }
        }
        guard boundaryLow == boundaries.count || boundaries[boundaryLow] > selectedTime else { return nil }
        return selectedTime - reading.time <= reading.maximumInterval ? reading : nil
    }

    private func displayedReadings() -> [[[PowerChartReading]]] {
        let key = DisplayTracksKey(revision: projection.contentRevision, projectionTime: projection.now,
                                   seconds: seconds, metrics: projection.metrics, ports: shownPorts,
                                   plotWidth: Int(plotWidth))
        if displayTracksCache.key == key { return displayTracksCache.tracks }
        var tracks = Array(repeating: [[PowerChartReading]](), count: 5)
        for index in projection.metrics {
            var display = Array(repeating: [PowerChartReading](), count: availablePorts.count)
            for port in shownPorts {
                display[port] = ChartDownsampler.downsample(
                    projection.readings[index][port], plotWidth: Double(plotWidth),
                    window: (now - Double(seconds))...now, alreadyOrdered: true
                )
            }
            tracks[index] = display
        }
        displayTracksCache.tracks = tracks
        displayTracksCache.key = key
        return displayTracksCache.tracks
    }

    var body: some View {
        let minimum: CGFloat = metric.isCombined ? (compact ? 222 : 294) : (compact ? 150 : 190)
        VStack(alignment: .leading, spacing: 8) {
            chartControls.controlSize(.small)
            let outside = zeroPortsOutsideAxis
            if !outside.isEmpty {
                let names = outside.map { portNames[$0] }.joined(separator: "、")
                Text("\(names) 的零值在纵轴范围外，悬停查看实测值")
                    .font(Theme.small).foregroundStyle(.secondary)
            }
            GeometryReader { area in
                if shownPorts.isEmpty {
                    Label("曲线已隐藏，点按「全部」恢复", systemImage: "eye.slash")
                        .font(Theme.small).foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if metric.isCombined {
                    combinedPlot(height: area.size.height)
                } else {
                    plot.frame(height: area.size.height)
                }
            }
            .frame(minHeight: minimum, idealHeight: minimum, maxHeight: compact ? minimum : .infinity)
            .overlay(alignment: .topTrailing) {
                if noOutput && selectedTime == nil {
                    Text(shownPorts.count == availablePorts.count ? "当前无输出" : "所选端口当前无输出")
                        .font(Theme.small).foregroundStyle(.secondary)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(.ultraThinMaterial, in: Capsule())
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.22), lineWidth: 0.75))
                        .allowsHitTesting(false)
                }
            }
            if !compact, model.chartSelectedRange != nil {
                Button("清除选区") { model.chartSelectedRange = nil }.buttonStyle(.plain)
            }
        }
        .onChange(of: seconds) { _, _ in selectedTime = nil }
    }

    private var chartControls: some View {
        let rangePicker = OptionPopoverTrigger(isPresented: $showSpanPopover) {
            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Text("最近 " + PanelModel.spanLabel(seconds))
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
            }
        }
        .fixedSize()
        .accessibilityLabel("时间范围：最近 \(PanelModel.spanLabel(seconds))")
        .popover(isPresented: $showSpanPopover, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text("观察时段")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.bottom, 2)
                ForEach(PanelModel.spanChoices, id: \.self) { choice in
                    OptionPopoverRow(
                        title: "最近 " + PanelModel.spanLabel(choice),
                        selected: seconds == choice
                    ) {
                        model.setChartSeconds(choice)
                        showSpanPopover = false
                    }
                }
            }
            .padding(10)
            .popoverGlassContainer(width: 156)
        }

        let pickers = HStack(spacing: 8) {
            if !compact {
                OptionPopoverTrigger(isPresented: $showMetricPopover) {
                    Text(metric.rawValue)
                        .font(.system(size: 12, weight: .medium))
                }
                .fixedSize()
                .accessibilityLabel("曲线指标：\(metric.rawValue)")
                .popover(isPresented: $showMetricPopover, arrowEdge: .bottom) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("监测指标")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.bottom, 2)
                        ForEach(LiveMetric.allCases, id: \.self) { item in
                            OptionPopoverRow(
                                title: item.rawValue,
                                badge: item.unit,
                                selected: metric == item
                            ) {
                                model.setChartMetric(item)
                                showMetricPopover = false
                            }
                        }
                    }
                    .padding(10)
                    .popoverGlassContainer(width: 168)
                }
            }
            rangePicker
        }
        return ViewThatFits(in: .horizontal) {
            if !compact {
                HStack(spacing: 12) {
                    metricControls
                    rangePicker
                    Spacer(minLength: 0)
                    portControls
                }
            }
            HStack(spacing: 0) {
                pickers
                Spacer(minLength: compact ? 4 : 12)
                portControls
            }
            VStack(alignment: .trailing, spacing: 6) {
                pickers.frame(maxWidth: .infinity, alignment: .leading)
                portControls
            }
        }
    }

    private var metricControls: some View {
        LiveMetricSegmentedControl(
            selection: metric,
            showCumulativePopover: $showCumulativePopover
        ) { item in
            model.setChartMetric(item)
        }
    }

    private var portControls: some View {
        let height: CGFloat = compact ? 24 : 27
        let portAnim = AppleMotion.control(reduceMotion)
        let allShown = shownPorts.count == availablePorts.count
        let restore = Button {
            withAnimation(portAnim) {
                model.toggleChartPort(nil)
            }
        } label: {
            HStack(spacing: 4) {
                if !compact { Image(systemName: "arrow.counterclockwise") }
                Text("全部")
            }
            .frame(width: compact ? 30 : 52, height: height)
            .foregroundStyle(Color.accentColor)
            .contentShape(Rectangle())
        }
        .buttonStyle(TactilePressButtonStyle(scale: 0.92))
        .help("显示全部端口曲线")
        .accessibilityLabel("显示全部端口曲线")
        .opacity(allShown ? 0 : 1)
        .scaleEffect(allShown ? 0.86 : 1)
        .allowsHitTesting(!allShown)
        .accessibilityHidden(allShown)
        .animation(portAnim, value: allShown)

        return HStack(spacing: compact ? 3 : 4) {
            restore
            ForEach(availablePorts, id: \.self) { port in
                let enabled = shownPorts.contains(port)
                let color = Theme.portColors[port]
                let name = model.displayPortName(port + 1)
                let action = (enabled ? "隐藏 " : "显示 ") + name + " 曲线"
                PortFilterChip(
                    title: portNames[port],
                    color: color,
                    enabled: enabled,
                    compact: compact,
                    height: height,
                    helpText: action,
                    accessibilityText: action
                ) {
                    model.toggleChartPort(port)
                }
            }
        }
        .font(.system(size: compact ? 11 : 12, weight: .medium))
        .fixedSize()
    }

    private var timeAxis: some AxisContent {
        // 固定刻度位置，滚动时只更新时钟文字，避免为每轮时间戳保留新标签。
        let intervals = max(1, min(9, Int(plotWidth / 115) - 1))
        let ticks = (0...intervals).map { Double(seconds) * Double($0 - intervals) / Double(intervals) }
        let endDate = wallClockOffset + now
        return AxisMarks(values: ticks) { value in
            let anchor: UnitPoint = value.index == 0 ? .topLeading : value.index == value.count - 1 ? .topTrailing : .top
            AxisValueLabel(anchor: anchor) {
                if let time = value.as(Double.self) {
                    Text(Date(timeIntervalSince1970: endDate + time), format: .dateTime.hour().minute().second())
                        .font(Theme.small.monospacedDigit()).fixedSize()
                }
            }
        }
    }

    private func valueAxis(_ axis: PowerAxis, item: LiveMetric) -> some AxisContent {
        let combined = metric.isCombined
        return AxisMarks(position: .leading, values: axis.ticks) { value in
            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                .foregroundStyle(.primary.opacity(0.09))
            AxisValueLabel {
                if let number = value.as(Double.self) {
                    Text(item.format(number) + (combined ? " " + item.unit : ""))
                        .font(Theme.small.monospacedDigit())
                        .frame(width: combined ? 58 : nil, alignment: .trailing)
                }
            }
        }
    }

    private func combinedPlot(height: CGFloat) -> some View {
        let metrics: [LiveMetric] = [.power, .voltage, .current]
        let spacing: CGFloat = 4
        let rowHeight = (height - spacing * CGFloat(metrics.count - 1)) / CGFloat(metrics.count)
        return VStack(alignment: .leading, spacing: spacing) {
            ForEach(metrics, id: \.self) { item in
                combinedMetricChart(item, axis: item == .power ? axis : model.chartAxis(for: projection, metric: item, ports: shownPorts),
                                    showXAxis: item == .current)
                    .frame(height: rowHeight)
            }
        }
        .accessibilityLabel("功率、电压、电流综合曲线，最近 \(seconds / 60) 分钟")
    }

    private func combinedMetricChart(_ item: LiveMetric, axis: PowerAxis,
                                     showXAxis: Bool) -> some View {
        let metricTracks = projection.readings[item.index]
        let displayTracks = displayedReadings()[item.index]
        let hovered = (0..<4).map { port in
            !compact && selectedTime != nil && shownPorts.contains(port)
                ? selectedReading(port: port, metric: item) : nil
        }
        let hasReadings = shownPorts.contains { !metricTracks[$0].isEmpty }
        return Chart {
            ForEach(shownPorts, id: \.self) { port in
                ForEach(displayTracks[port].indices, id: \.self) { index in
                    let point = displayTracks[port][index]
                    LineMark(x: .value("时间", point.time - now), y: .value(item.rawValue, point.value),
                             series: .value("连续采样", point.series))
                        .foregroundStyle(Theme.portColors[point.port])
                        .lineStyle(StrokeStyle(lineWidth: compact ? 1.4 : 1.8, lineCap: .round, lineJoin: .round))
                        .interpolationMethod(.monotone)
                }
            }
            if let selectedTime {
                RuleMark(x: .value("时间", selectedTime - now))
                    .foregroundStyle(.secondary.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
                ForEach(shownPorts, id: \.self) { port in
                    if let reading = hovered[port] {
                        PointMark(x: .value("时间", reading.time - now), y: .value(item.rawValue, reading.value))
                            .foregroundStyle(Theme.portColors[port]).symbolSize(20)
                    }
                }
            }
        }
        .chartXScale(domain: -Double(seconds)...0, range: .plotDimension(startPadding: 4, endPadding: 5))
        .chartYScale(domain: axis.lower...axis.upper, range: .plotDimension(startPadding: 2, endPadding: 5))
        .chartPlotStyle { plotArea in
            plotArea
                .clipped()
                .chartCurveReveal(trigger: "combined-\(seconds)-\(item.rawValue)-\(shownPorts)",
                                  delay: Double(item.index) * 0.05)
        }
        .chartYAxis { valueAxis(axis, item: item) }
        .chartXAxis { if showXAxis { timeAxis } }
        .chartXAxis(hasReadings && showXAxis ? .visible : .hidden)
        .chartYAxis(hasReadings ? .visible : .hidden)
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Color.clear.contentShape(Rectangle())
                    .onGeometryChange(for: CGFloat.self) { _ in
                        proxy.plotFrame.map { geometry[$0].width } ?? 0
                    } action: { width in
                        let quantized = floor(width / 8) * 8
                        if abs(plotWidth - quantized) > 0.5 { plotWidth = quantized }
                    }
                    .onContinuousHover { phase in
                        switch phase {
                        case .active(let location):
                            if let frame = proxy.plotFrame, geometry[frame].contains(location),
                               let time: Double = proxy.value(atX: location.x - geometry[frame].minX) {
                                selectedTime = time + now
                            } else { selectedTime = nil }
                        case .ended:
                            selectedTime = nil
                        }
                    }
            }
        }
        .overlay {
            if !hasReadings {
                Text(connected ? "等待\(item.rawValue)采样" : "连接后显示曲线")
                    .font(Theme.small).foregroundStyle(.secondary)
            }
        }
    }

    // 图上以窗口末端为零，选区始终保留用户选中的实际采样时刻。
    private var relativeSelection: Binding<ClosedRange<Double>?> {
        Binding(get: { [model, now] in
            model.chartSelectedRange.map { ($0.lowerBound - now)...($0.upperBound - now) }
        }, set: { [model, now] range in
            model.chartSelectedRange = range.map { ($0.lowerBound + now)...($0.upperBound + now) }
        })
    }

    private var plot: some View {
        let animate = NSApp.isActive
        let shownPorts = shownPorts
        let tracks = tracks
        let displayTracks = displayedReadings()[metric.index]
        let axis = axis
        let hasReadings = shownPorts.contains { !tracks[$0].isEmpty }
        let hovered = (0..<4).map { port in
            !compact && selectedTime != nil && shownPorts.contains(port) ? selectedReading(port: port, metric: metric) : nil
        }
        return Chart {
            if let selectedRange = relativeSelection.wrappedValue {
                RectangleMark(xStart: .value("选区开始", selectedRange.lowerBound),
                              xEnd: .value("选区结束", selectedRange.upperBound),
                              yStart: .value("下界", axis.lower), yEnd: .value("上界", axis.upper))
                    .foregroundStyle(.secondary.opacity(0.07))
            }
            ForEach(shownPorts, id: \.self) { port in
              ForEach(displayTracks[port].indices, id: \.self) { index in
                let point = displayTracks[port][index]
                let time = point.time - now
                if shownPorts.count == 1 && !metric.isCumulative {
                    let value = point.value
                    let series = point.series
                    AreaMark(x: .value("时间", time),
                             yStart: .value("视窗下界", axis.lower),
                             yEnd: .value(metric.rawValue, value),
                             series: .value("连续采样", series))
                        .foregroundStyle(LinearGradient(colors: [Theme.portColors[point.port].opacity(0.15),
                                                                 Theme.portColors[point.port].opacity(0.012)],
                                                        startPoint: .top, endPoint: .bottom))
                        .interpolationMethod(.monotone)
                }
                LineMark(x: .value("时间", time), y: .value(metric.rawValue, point.value),
                         series: .value("连续采样", point.series))
                    .foregroundStyle(Theme.portColors[point.port])
                    .lineStyle(StrokeStyle(lineWidth: compact ? 1.8 : 2.3, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.monotone)
                if (index == 0 || displayTracks[port][index - 1].segment != point.segment) &&
                   (index == displayTracks[port].count - 1 || displayTracks[port][index + 1].segment != point.segment) {
                    PointMark(x: .value("时间", time), y: .value(metric.rawValue, point.value))
                        .foregroundStyle(Theme.portColors[port])
                        .symbolSize(compact ? 9 : 16)
                }
              }
            }
            if !compact, selectedTime == nil {
                ForEach(shownPorts, id: \.self) { port in
                    if let last = tracks[port].last, projection.latest[port] != nil,
                       now - last.time <= last.maximumInterval {
                        let point = PointMark(x: .value("时间", last.time - now), y: .value(metric.rawValue, last.value))
                            .foregroundStyle(Theme.portColors[port])
                        if animate {
                            point.symbol { FreshSampleDot(color: Theme.portColors[port]).id(last.time) }
                        } else {
                            point.symbolSize(20)
                        }
                    }
                }
            }
            if let selectedTime, !compact {
                RuleMark(x: .value("时间", selectedTime - now))
                    .foregroundStyle(.secondary.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
                    .annotation(position: .top, spacing: 6, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Date(timeIntervalSince1970: wallClockOffset + selectedTime), format: .dateTime.hour().minute().second())
                            ForEach(shownPorts, id: \.self) { port in
                                let reading = hovered[port]
                                let title = model.displayPortName(port + 1)
                                let name = reading?.sharedOwner == port + 1
                                    ? DeviceSnapshot.mergedPairName + " · " + title : title
                                Text(name + "  " + (reading.map {
                                    $0.wallTime.formatted(date: .omitted, time: .standard) + " · " +
                                    metric.format($0.value) + " " + metric.unit
                                } ?? "缺测"))
                                .foregroundStyle(Theme.portColors[port]).fontWeight(.semibold)
                            }
                        }.font(Theme.small.monospacedDigit()).padding(9)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 9))
                            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Color.white.opacity(0.24), lineWidth: 0.8))
                    }
                ForEach(shownPorts, id: \.self) { port in
                if let reading = hovered[port] {
                        PointMark(x: .value("时间", reading.time - now), y: .value(metric.rawValue, reading.value))
                            .foregroundStyle(Theme.portColors[port]).symbolSize(32)
                    }
                }
            }
        }
        .chartXScale(domain: -Double(seconds)...0, range: .plotDimension(startPadding: 4, endPadding: 5))
        .chartYScale(domain: axis.lower...axis.upper, range: .plotDimension(startPadding: 4, endPadding: 8))
        .chartPlotStyle { plotArea in
            plotArea
                .clipped()
                .chartCurveReveal(trigger: "\(metric.rawValue)-\(seconds)-\(shownPorts)")
        }
        .chartYAxis { valueAxis(axis, item: metric) }
        .chartXAxis { timeAxis }
        .chartLegend(.hidden)
        .chartXAxis(hasReadings ? .visible : .hidden)
        .chartYAxis(hasReadings ? .visible : .hidden)
        .chartXSelection(range: relativeSelection)
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Color.clear.contentShape(Rectangle())
                    .onGeometryChange(for: CGFloat.self) { _ in
                        proxy.plotFrame.map { geometry[$0].width } ?? 0
                    } action: { width in
                        let quantized = floor(width / 8) * 8
                        if abs(plotWidth - quantized) > 0.5 { plotWidth = quantized }
                    }
                    .onContinuousHover { phase in
                        switch phase {
                        case .active(let location):
                            if let frame = proxy.plotFrame, geometry[frame].contains(location),
                               let time: Double = proxy.value(atX: location.x - geometry[frame].minX) {
                                if selectedTime != time + now { selectedTime = time + now }
                            } else { selectedTime = nil }
                        case .ended: selectedTime = nil
                        }
                    }
            }
        }
        .overlay {
            if !hasReadings {
                VStack(spacing: 8) {
                    Image(systemName: "waveform.path").font(Theme.large)
                    Text(connected ? "等待\(metric.rawValue)采样" : "连接后显示曲线").font(Theme.small)
                }.foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .chartYAxisLabel {
            Text(metric.unit).font(Theme.small)
        }
        .accessibilityLabel("端口\(metric.rawValue)曲线，最近 \(seconds / 60) 分钟")
    }

}

/// 只淡入新采样标记，历史阶梯、零值与缺测位置保持原样。
private struct FreshSampleDot: View {
    let color: Color
    @ViewState private var appeared = false
    var body: some View {
        Circle().fill(color).frame(width: 5, height: 5)
            .opacity(appeared ? 1 : 0)
            .onAppear {
                withAnimation(.easeOut(duration: 0.18)) { appeared = true }
            }
    }
}

private struct PortFilterChip: View {
    let title: String
    let color: Color
    let enabled: Bool
    let compact: Bool
    let height: CGFloat
    let helpText: String
    let accessibilityText: String
    let action: () -> Void

    @ViewState private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let controlAnim = AppleMotion.control(reduceMotion)
        let hoverAnim = AppleMotion.hover(reduceMotion)

        Button {
            withAnimation(controlAnim) {
                action()
            }
        } label: {
            HStack(spacing: compact ? 3 : 5) {
                Image(systemName: enabled ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(enabled ? color : color.opacity(isHovered ? 0.85 : 0.55))
                    .contentTransition(.symbolEffect(.replace))
                    .scaleEffect(enabled ? 1.0 : 0.88)
                Text(title)
                    .foregroundStyle(enabled ? .primary : .secondary)
            }
            .frame(width: compact ? 38 : 48, height: height)
            .background(
                enabled
                    ? color.opacity(isHovered ? 0.17 : 0.11)
                    : (isHovered ? Theme.cardOn : Theme.card),
                in: RoundedRectangle(cornerRadius: 7)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 7)
                    .strokeBorder(
                        enabled
                            ? color.opacity(isHovered ? 0.52 : 0.34)
                            : (isHovered ? color.opacity(0.24) : Theme.border),
                        lineWidth: 1
                    )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(TactilePressButtonStyle(scale: 0.92))
        .animation(controlAnim, value: enabled)
        .onHover { inside in
            withAnimation(hoverAnim) {
                isHovered = inside
            }
        }
        .help(helpText)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(enabled ? .isSelected : [])
    }
}

private struct LiveMetricSegmentedControl: View {
    let selection: LiveMetric
    @Binding var showCumulativePopover: Bool
    let onSelect: (LiveMetric) -> Void

    @ViewState private var visualSelection: LiveMetric
    @ViewState private var hoveredKey: String?
    @ViewState private var itemFrames: [Int: CGRect] = [:]
    @ViewState private var hasMeasuredFrames = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let regularMetrics = LiveMetric.allCases.filter { !$0.isCumulative }

    init(selection: LiveMetric, showCumulativePopover: Binding<Bool>, onSelect: @escaping (LiveMetric) -> Void) {
        self.selection = selection
        _showCumulativePopover = showCumulativePopover
        self.onSelect = onSelect
        _visualSelection = ViewState(initialValue: selection)
    }

    private var activeIndex: Int? {
        if visualSelection.isCumulative {
            return regularMetrics.count
        }
        return regularMetrics.firstIndex(of: visualSelection)
    }

    var body: some View {
        let pillAnim = AppleMotion.control(reduceMotion)
        let hoverAnim = AppleMotion.hover(reduceMotion)

        HStack(spacing: 2) {
            ForEach(Array(regularMetrics.enumerated()), id: \.element) { idx, item in
                let selected = visualSelection == item
                let hovered = hoveredKey == item.rawValue && !selected
                Button {
                    withAnimation(pillAnim) { visualSelection = item }
                    onSelect(item)
                } label: {
                    Text(item.rawValue)
                        .fontWeight(selected ? .semibold : .medium)
                        .foregroundStyle(selected ? .primary : .secondary)
                        .frame(width: 48, height: 23)
                        .background {
                            if hovered {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(Color.primary.opacity(0.055))
                            }
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(TactilePressButtonStyle(scale: 0.94))
                .animation(pillAnim, value: visualSelection)
                .onGeometryChange(for: CGRect.self) { proxy in
                    proxy.frame(in: .named("liveMetricTrack"))
                } action: { rect in
                    if rect.width > 0, itemFrames[idx] != rect {
                        itemFrames[idx] = rect
                        if !hasMeasuredFrames, itemFrames.count == regularMetrics.count + 1 {
                            DispatchQueue.main.async { hasMeasuredFrames = true }
                        }
                    }
                }
                .onHover { inside in
                    withAnimation(hoverAnim) {
                        hoveredKey = inside ? item.rawValue : (hoveredKey == item.rawValue ? nil : hoveredKey)
                    }
                }
                .accessibilityAddTraits(selected ? .isSelected : [])
            }

            let cumulativeIndex = regularMetrics.count
            let cumulativeSelected = visualSelection.isCumulative
            let cumulativeHovered = hoveredKey == "cumulative" && !cumulativeSelected
            Button {
                withAnimation(pillAnim) { showCumulativePopover.toggle() }
            } label: {
                HStack(spacing: 3) {
                    Text(cumulativeSelected ? visualSelection.unit : "累计")
                    Image(systemName: "chevron.down")
                        .font(.system(size: 8.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(showCumulativePopover ? 180 : 0))
                        .animation(pillAnim, value: showCumulativePopover)
                }
                .fontWeight(cumulativeSelected ? .semibold : .medium)
                .foregroundStyle(cumulativeSelected ? .primary : .secondary)
                .frame(width: 62, height: 23)
                .background {
                    if cumulativeHovered {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.primary.opacity(0.055))
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(TactilePressButtonStyle(scale: 0.94))
            .animation(pillAnim, value: visualSelection)
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .named("liveMetricTrack"))
            } action: { rect in
                if rect.width > 0, itemFrames[cumulativeIndex] != rect {
                    itemFrames[cumulativeIndex] = rect
                    if !hasMeasuredFrames, itemFrames.count == regularMetrics.count + 1 {
                        DispatchQueue.main.async { hasMeasuredFrames = true }
                    }
                }
            }
            .onHover { inside in
                withAnimation(hoverAnim) {
                    hoveredKey = inside ? "cumulative" : (hoveredKey == "cumulative" ? nil : hoveredKey)
                }
            }
            .accessibilityLabel("累计指标")
            .help("从所选时段起点累计，按端口显示")
            .popover(isPresented: $showCumulativePopover, arrowEdge: .bottom) {
                VStack(alignment: .leading, spacing: 4) {
                    OptionPopoverRow(title: "输出能量", badge: "Wh", selected: visualSelection == .energy) {
                        withAnimation(pillAnim) { visualSelection = .energy }
                        onSelect(.energy)
                        showCumulativePopover = false
                    }
                    OptionPopoverRow(title: "输出电量", badge: "mAh", selected: visualSelection == .charge) {
                        withAnimation(pillAnim) { visualSelection = .charge }
                        onSelect(.charge)
                        showCumulativePopover = false
                    }
                }
                .padding(10)
                .popoverGlassContainer(width: 176)
            }
        }
        .coordinateSpace(name: "liveMetricTrack")
        .background(alignment: .topLeading) {
            if let activeIndex, let rect = itemFrames[activeIndex] {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(.background)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.32), lineWidth: 0.75)
                    )
                    .shadow(color: .black.opacity(0.14), radius: 2, y: 0.8)
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                    .animation(hasMeasuredFrames ? pillAnim : nil, value: visualSelection)
                    .animation(hasMeasuredFrames ? pillAnim : nil, value: rect)
                    .allowsHitTesting(false)
            }
        }
        .font(.system(size: 12))
        .padding(2)
        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
        .fixedSize()
        .onChange(of: selection) { _, next in
            guard visualSelection != next else { return }
            withAnimation(pillAnim) {
                visualSelection = next
            }
        }
    }
}

