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

private final class ChartRenderGate {
    var lastControlKey = ""
    var lastRenderDate = Date.distantPast
    var freezeUntil = Date.distantPast
    var isHovering = false
    var cachedProjection: PowerChartProjection?
    var cachedAxis: PowerAxis?
    var cachedVoltageAxis: PowerAxis?
    var cachedCurrentAxis: PowerAxis?
}

struct PowerChartView: View {
    @ObservedObject var model: PanelModel
    var compact = false
    var active = true
    @ViewState private var visibleInScroll = true
    @ViewState private var contentHeight: CGFloat?
    @ViewState private var gate = ChartRenderGate()

    init(model: PanelModel, compact: Bool = false, active: Bool = true) {
        _model = ObservedObject(wrappedValue: model)
        self.compact = compact
        self.active = active
    }

    private func resolveSnapshot() -> (projection: PowerChartProjection, axis: PowerAxis, voltageAxis: PowerAxis?, currentAxis: PowerAxis?) {
        let availablePorts = Array(0..<4)
        let visible = model.chartVisiblePorts ?? Set(availablePorts)
        let shownPorts = availablePorts.filter { visible.contains($0) }
        let metric = model.chartMetric
        let controlKey = "\(model.deviceAddress)|\(metric.rawValue)|\(model.chartSeconds)|\(shownPorts)|\(model.snapshot.connected)"
        let nowDate = Date()

        let controlChanged = controlKey != gate.lastControlKey
        let intervalElapsed = !gate.isHovering && nowDate >= gate.freezeUntil && nowDate.timeIntervalSince(gate.lastRenderDate) >= 2.0

        if controlChanged || gate.cachedProjection == nil || intervalElapsed {
            let metrics: Set<Int> = metric.isCombined ? [0, 1, 2] : [metric.index]
            let projection = model.chartProjection(metrics: metrics, ports: Set(shownPorts))
            let primaryAxis = model.chartAxis(for: projection, metric: metric.isCombined ? .power : metric, ports: shownPorts)
            let vAxis = metric.isCombined ? model.chartAxis(for: projection, metric: .voltage, ports: shownPorts) : nil
            let cAxis = metric.isCombined ? model.chartAxis(for: projection, metric: .current, ports: shownPorts) : nil

            gate.lastControlKey = controlKey
            gate.lastRenderDate = nowDate
            if controlChanged {
                gate.freezeUntil = nowDate.addingTimeInterval(0.72)
            }
            gate.cachedProjection = projection
            gate.cachedAxis = primaryAxis
            gate.cachedVoltageAxis = vAxis
            gate.cachedCurrentAxis = cAxis
            return (projection, primaryAxis, vAxis, cAxis)
        }

        return (
            gate.cachedProjection!,
            gate.cachedAxis!,
            gate.cachedVoltageAxis,
            gate.cachedCurrentAxis
        )
    }

    var body: some View {
        Group {
            if active && (visibleInScroll || contentHeight == nil) {
                let resolved = resolveSnapshot()
                PowerChartContent(
                    model: model,
                    compact: compact,
                    projection: resolved.projection,
                    axis: resolved.axis,
                    voltageAxis: resolved.voltageAxis,
                    currentAxis: resolved.currentAxis,
                    onHoverChanged: { gate.isHovering = $0 }
                )
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
                .transition(.opacity)
            } else {
                Color.clear.frame(height: contentHeight)
            }
        }
        .onScrollVisibilityChange(threshold: 0.01) { visibleInScroll = $0 }
    }
}

private struct PowerChartHoverRow: Identifiable {
    let id: Int
    let name: String
    let valueText: String
    let isActive: Bool
    let isMissing: Bool
    let color: Color
}

private struct PowerChartHoverState {
    var time: Double
    var summaryText: String?
    var rows: [PowerChartHoverRow]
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
    private let projection: PowerChartProjection
    private let availablePorts: [Int]
    private let portNames: [String]
    private let shownPorts: [Int]
    private let metric: LiveMetric
    private let axis: PowerAxis
    private let voltageAxis: PowerAxis?
    private let currentAxis: PowerAxis?
    private let onHoverChanged: (Bool) -> Void
    private let seconds: Int
    private let connected: Bool
    private let now: Double
    private let wallClockOffset: Double
    private var tracks: [[PowerChartReading]] { projection.readings[metric.index] }
    @ViewState private var plotWidth: CGFloat = 600
    @ViewState private var controlsWidth: CGFloat = 720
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

    init(
        model: PanelModel,
        compact: Bool,
        projection: PowerChartProjection,
        axis: PowerAxis,
        voltageAxis: PowerAxis?,
        currentAxis: PowerAxis?,
        onHoverChanged: @escaping (Bool) -> Void
    ) {
        _model = ObservedObject(wrappedValue: model)
        self.compact = compact
        self.projection = projection
        self.axis = axis
        self.voltageAxis = voltageAxis
        self.currentAxis = currentAxis
        self.onHoverChanged = onHoverChanged
        seconds = model.chartSeconds
        let availablePorts = Array(0..<4)
        let visible = model.chartVisiblePorts ?? Set(availablePorts)
        let shownPorts = availablePorts.filter { visible.contains($0) }
        let metric = model.chartMetric
        connected = model.snapshot.connected
        now = projection.now
        wallClockOffset = Date().timeIntervalSince1970 - PowerHistory.now
        self.availablePorts = availablePorts
        portNames = (1...4).map { PortData.portName($0) }
        self.shownPorts = shownPorts
        self.metric = metric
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
        let minimum: CGFloat = metric.isCombined ? (compact ? 260 : 356) : (compact ? 150 : 190)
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
                Button("清除选区") { model.chartSelectedRange = nil }
                    .buttonStyle(TactilePressButtonStyle(scale: 0.94))
            }
        }
        .onChange(of: seconds) { _, _ in selectedTime = nil }
        .onChange(of: selectedTime != nil) { _, hovering in
            onHoverChanged(hovering)
        }
        .onDisappear {
            onHoverChanged(false)
        }
    }

    private var chartControls: some View {
        let rangePicker = OptionPopoverButton(isPresented: $showSpanPopover, popoverWidth: 156) {
            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Text("最近 " + PanelModel.spanLabel(seconds))
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
            }
        } popoverContent: {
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
        }
        .fixedSize()
        .accessibilityLabel("时间范围：最近 \(PanelModel.spanLabel(seconds))")

        let compactMetricPicker = OptionPopoverButton(isPresented: $showMetricPopover, popoverWidth: 168) {
            Text(metric.rawValue)
                .font(.system(size: 12, weight: .medium))
        } popoverContent: {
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
        }
        .fixedSize()
        .accessibilityLabel("曲线指标：\(metric.rawValue)")

        let showInlineSegments = !compact && controlsWidth >= 660
        let stackTwoRows = !compact && controlsWidth < 430

        return Group {
            if stackTwoRows {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        compactMetricPicker
                        rangePicker
                    }
                    HStack {
                        Spacer(minLength: 0)
                        portControls
                    }
                }
            } else {
                HStack(spacing: compact ? 4 : 10) {
                    if showInlineSegments {
                        metricControls
                    } else if !compact {
                        compactMetricPicker
                    }
                    rangePicker
                    Spacer(minLength: 0)
                    portControls
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
            if width > 40, abs(controlsWidth - width) > 4 {
                controlsWidth = width
            }
        }
    }

    private var metricControls: some View {
        UnifiedMetricSegmentedBar(
            regularItems: LiveMetric.allCases.filter { !$0.isCumulative },
            selection: metric,
            isTrailingSelected: metric.isCumulative,
            trailingLabel: metric.isCumulative ? metric.unit : "累计",
            showTrailingPopover: $showCumulativePopover,
            popoverWidth: 176,
            label: \.rawValue,
            onSelect: { model.setChartMetric($0) }
        ) {
            VStack(alignment: .leading, spacing: 4) {
                OptionPopoverRow(title: "输出能量", badge: "Wh", selected: metric == .energy) {
                    model.setChartMetric(.energy)
                    showCumulativePopover = false
                }
                OptionPopoverRow(title: "输出电量", badge: "mAh", selected: metric == .charge) {
                    model.setChartMetric(.charge)
                    showCumulativePopover = false
                }
            }
            .padding(10)
        }
    }

    private var portControls: some View {
        let height: CGFloat = compact ? 24 : 27
        let portAnim = AppleMotion.control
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

    private func laneAccent(_ item: LiveMetric) -> Color {
        switch item {
        case .power: return .blue
        case .voltage: return .teal
        case .current: return .orange
        default: return .accentColor
        }
    }

    private func laneSummaryText(for item: LiveMetric, tracks: [[PowerChartReading]]) -> (primary: String, secondary: String?) {
        let activeReadouts: [(port: Int, value: Double)] = shownPorts.compactMap { port in
            if selectedTime != nil {
                guard let hit = selectedReading(port: port, metric: item), hit.value > 0.01 else { return nil }
                return (port, hit.value)
            } else {
                guard let latest = tracks[port].last, latest.value > 0.01 else { return nil }
                return (port, latest.value)
            }
        }

        let peakValue = shownPorts.compactMap { port in
            tracks[port].map(\.value).max()
        }.max()

        let primaryText: String = {
            if activeReadouts.isEmpty {
                return "0.0 \(item.unit)"
            }
            if activeReadouts.count == 1, let single = activeReadouts.first {
                return "\(portNames[single.port]) \(item.format(single.value)) \(item.unit)"
            }
            return activeReadouts
                .map { "\(portNames[$0.port]) \(item.format($0.value))" }
                .joined(separator: " · ") + " \(item.unit)"
        }()

        let secondaryText: String? = {
            if let t = selectedTime, item == .power {
                return Date(timeIntervalSince1970: wallClockOffset + t)
                    .formatted(.dateTime.hour().minute().second())
            }
            guard selectedTime == nil, let peakValue, peakValue > 0.05 else { return nil }
            return "峰值 \(item.format(peakValue)) \(item.unit)"
        }()

        return (primaryText, secondaryText)
    }

    private func combinedPlot(height: CGFloat) -> some View {
        let metrics: [LiveMetric] = [.power, .voltage, .current]
        let spacing: CGFloat = compact ? 7 : 10
        let cardHeight = max(72, (height - spacing * CGFloat(metrics.count - 1)) / CGFloat(metrics.count))
        return VStack(alignment: .leading, spacing: spacing) {
            ForEach(metrics, id: \.self) { item in
                let laneAxis: PowerAxis = {
                    switch item {
                    case .power: return axis
                    case .voltage: return voltageAxis ?? model.chartAxis(for: projection, metric: .voltage, ports: shownPorts)
                    case .current: return currentAxis ?? model.chartAxis(for: projection, metric: .current, ports: shownPorts)
                    default: return axis
                    }
                }()
                combinedMetricCard(
                    item,
                    axis: laneAxis,
                    showXAxis: item == .current
                )
                .frame(height: cardHeight)
            }
        }
        .accessibilityLabel("功率、电压、电流综合曲线，最近 \(seconds / 60) 分钟")
    }

    private func combinedMetricCard(_ item: LiveMetric, axis: PowerAxis, showXAxis: Bool) -> some View {
        let metricTracks = projection.readings[item.index]
        let displayTracks = displayedReadings()[item.index]
        let hovered = (0..<4).map { port in
            !compact && selectedTime != nil && shownPorts.contains(port)
                ? selectedReading(port: port, metric: item) : nil
        }
        let hasReadings = shownPorts.contains { !metricTracks[$0].isEmpty }
        let summary = laneSummaryText(for: item, tracks: metricTracks)
        let accent = laneAccent(item)
        let activePlotCount = shownPorts.filter { !displayTracks[$0].isEmpty && (metricTracks[$0].last?.value ?? 0) > 0.01 }.count
        let sparseTicks: [Double] = {
            if axis.ticks.count <= 3 { return axis.ticks }
            return [axis.ticks.first ?? axis.lower, (axis.lower + axis.upper) * 0.5, axis.ticks.last ?? axis.upper]
        }()

        return VStack(alignment: .leading, spacing: compact ? 4 : 6) {
            HStack(spacing: 6) {
                Circle()
                    .fill(accent)
                    .frame(width: 6, height: 6)
                Text(item.rawValue)
                    .font(.system(size: compact ? 11 : 12, weight: .semibold))
                Text(item.unit)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 1)
                    .background(Theme.cardOn, in: Capsule())
                Spacer(minLength: 6)
                if let sec = summary.secondary {
                    Text(sec)
                        .font(.system(size: compact ? 10 : 11).monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                Text(summary.primary)
                    .font(.system(size: compact ? 11 : 12, weight: .semibold).monospacedDigit())
                    .foregroundStyle(hasReadings ? .primary : .secondary)
                    .lineLimit(1)
                    .contentTransition(.numericText())
            }

            Chart {
                ForEach(shownPorts, id: \.self) { port in
                    ForEach(displayTracks[port].indices, id: \.self) { index in
                        let point = displayTracks[port][index]
                        if activePlotCount <= 1, (metricTracks[port].last?.value ?? 0) > 0.01 {
                            AreaMark(x: .value("时间", point.time - now),
                                     yStart: .value("下界", axis.lower),
                                     yEnd: .value(item.rawValue, point.value),
                                     series: .value("连续采样", point.series))
                                .foregroundStyle(LinearGradient(
                                    colors: [Theme.portColors[point.port].opacity(0.16), Theme.portColors[point.port].opacity(0.01)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ))
                                .interpolationMethod(.monotone)
                        }
                        LineMark(x: .value("时间", point.time - now), y: .value(item.rawValue, point.value),
                                 series: .value("连续采样", point.series))
                            .foregroundStyle(Theme.portColors[point.port])
                            .lineStyle(StrokeStyle(lineWidth: compact ? 1.5 : 1.9, lineCap: .round, lineJoin: .round))
                            .interpolationMethod(.monotone)
                    }
                }
            }
            .chartXScale(domain: -Double(seconds)...0, range: .plotDimension(startPadding: 4, endPadding: 5))
            .chartYScale(domain: axis.lower...axis.upper, range: .plotDimension(startPadding: 3, endPadding: 5))
            .chartPlotStyle { plotArea in
                plotArea.clipped()
            }
            .chartCurveReveal(
                trigger: "combined-\(seconds)-\(item.rawValue)-\(shownPorts)",
                delay: Double(item.index) * 0.05
            )
            .chartYAxis {
                AxisMarks(position: .leading, values: sparseTicks) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                        .foregroundStyle(.primary.opacity(0.08))
                    AxisValueLabel {
                        if let number = value.as(Double.self) {
                            Text(item.format(number))
                                .font(.system(size: 10.5).monospacedDigit())
                                .foregroundStyle(.secondary)
                                .frame(width: 38, alignment: .trailing)
                        }
                    }
                }
            }
            .chartXAxis { if showXAxis { timeAxis } }
            .chartXAxis(hasReadings && showXAxis ? .visible : .hidden)
            .chartYAxis(hasReadings ? .visible : .hidden)
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    let plotRect = proxy.plotFrame.map { geometry[$0] } ?? .zero
                    let relTime = selectedTime.map { $0 - now }
                    let cursorX = relTime.flatMap { proxy.position(forX: $0) }.map { plotRect.minX + $0 } ?? plotRect.minX
                    let dots: [ChartHoverDot] = selectedTime == nil ? [] : shownPorts.compactMap { port in
                        guard let reading = hovered[port],
                              let py = proxy.position(forY: reading.value) else { return nil }
                        return ChartHoverDot(id: port, y: plotRect.minY + py, color: Theme.portColors[port])
                    }

                    ZStack {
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

                        ChartHoverLineView(
                            isActive: !compact && selectedTime != nil && hasReadings,
                            cursorX: cursorX,
                            plotRect: plotRect,
                            dots: dots
                        )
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
        .padding(.horizontal, compact ? 8 : 11)
        .padding(.vertical, compact ? 6 : 8)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 11))
        .overlay(RoundedRectangle(cornerRadius: 11).strokeBorder(Theme.border, lineWidth: 1))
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
            if !compact {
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
        }
        .chartXScale(domain: -Double(seconds)...0, range: .plotDimension(startPadding: 4, endPadding: 5))
        .chartYScale(domain: axis.lower...axis.upper, range: .plotDimension(startPadding: 4, endPadding: 8))
        .chartPlotStyle { plotArea in
            plotArea.clipped()
        }
        .chartCurveReveal(trigger: "\(metric.rawValue)-\(seconds)-\(shownPorts)")
        .chartYAxis { valueAxis(axis, item: metric) }
        .chartXAxis { timeAxis }
        .chartLegend(.hidden)
        .chartXAxis(hasReadings ? .visible : .hidden)
        .chartYAxis(hasReadings ? .visible : .hidden)
        .chartXSelection(range: relativeSelection)
        .chartOverlay { proxy in
            LiveChartHoverOverlay(
                model: model,
                projection: projection,
                metric: metric,
                shownPorts: shownPorts,
                now: now,
                wallClockOffset: wallClockOffset,
                compact: compact,
                hasReadings: hasReadings,
                proxy: proxy,
                onPlotWidthChanged: { quantized in
                    if abs(plotWidth - quantized) > 0.5 { plotWidth = quantized }
                },
                onHoverChanged: onHoverChanged
            )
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

/// 隔离单指标曲线的悬停读数状态，移动鼠标时不再触发父级 `Chart` 全量重排。
private struct LiveChartHoverOverlay: View {
    let model: PanelModel
    let projection: PowerChartProjection
    let metric: LiveMetric
    let shownPorts: [Int]
    let now: Double
    let wallClockOffset: Double
    let compact: Bool
    let hasReadings: Bool
    let proxy: ChartProxy
    let onPlotWidthChanged: (CGFloat) -> Void
    let onHoverChanged: (Bool) -> Void

    @ViewState private var hoverTime: Double?
    @ViewState private var lastHoverCursorX: CGFloat = 0
    @ViewState private var lastHoverState: PowerChartHoverState?

    private func reading(port: Int, at targetTime: Double) -> PowerChartReading? {
        let readings = projection.readings[metric.index][port]
        var low = 0, high = readings.count
        while low < high {
            let middle = (low + high) / 2
            if readings[middle].time <= targetTime { low = middle + 1 } else { high = middle }
        }
        guard low > 0 else { return nil }
        let hit = readings[low - 1]
        let boundaries = projection.boundaries[port]
        var boundaryLow = 0, boundaryHigh = boundaries.count
        while boundaryLow < boundaryHigh {
            let middle = (boundaryLow + boundaryHigh) / 2
            if boundaries[middle] <= hit.time { boundaryLow = middle + 1 } else { boundaryHigh = middle }
        }
        guard boundaryLow == boundaries.count || boundaries[boundaryLow] > targetTime else { return nil }
        return targetTime - hit.time <= hit.maximumInterval ? hit : nil
    }

    var body: some View {
        GeometryReader { geometry in
            let plotRect = proxy.plotFrame.map { geometry[$0] } ?? .zero
            let hoverActive = !compact && hoverTime != nil && hasReadings
            let hoveredReadings: [PowerChartReading?] = hoverActive
                ? (0..<4).map { port in shownPorts.contains(port) ? hoverTime.flatMap { reading(port: port, at: $0) } : nil }
                : Array(repeating: nil, count: 4)
            let hoverState: PowerChartHoverState? = hoverActive ? hoverTime.map { t in
                var additiveTotal = 0.0
                var hasAnyReading = false
                let isAdditiveMetric = metric == .power || metric == .energy || metric == .charge
                let rows = shownPorts.map { port in
                    let item = hoveredReadings[port]
                    let title = model.displayPortName(port + 1)
                    let name = item?.sharedOwner == port + 1
                        ? DeviceSnapshot.mergedPairName + " · " + title : title
                    if let item {
                        hasAnyReading = true
                        if isAdditiveMetric && (item.sharedOwner == nil || item.sharedOwner == port + 1) {
                            additiveTotal += item.value
                        }
                    }
                    let valueText = item.map {
                        metric.format($0.value) + " " + metric.unit
                    } ?? "缺测"
                    let activeValue = (item?.value ?? 0) > 0.01
                    return PowerChartHoverRow(
                        id: port,
                        name: name,
                        valueText: valueText,
                        isActive: activeValue,
                        isMissing: item == nil,
                        color: Theme.portColors[port]
                    )
                }
                let summaryText: String? = (isAdditiveMetric && shownPorts.count > 1 && hasAnyReading)
                    ? "合计 \(metric.format(additiveTotal)) \(metric.unit)"
                    : nil
                return PowerChartHoverState(time: t, summaryText: summaryText, rows: rows)
            } : nil
            let liveCursorX = hoverTime.flatMap { proxy.position(forX: $0 - now) }.map { plotRect.minX + $0 }
            let resolvedX = liveCursorX ?? (lastHoverCursorX > 0 ? lastHoverCursorX : plotRect.minX)
            let dots: [ChartHoverDot] = hoverActive ? shownPorts.compactMap { port in
                guard let hit = hoveredReadings[port],
                      let py = proxy.position(forY: hit.value) else { return nil }
                return ChartHoverDot(id: port, y: plotRect.minY + py, color: Theme.portColors[port])
            } : []
            let shownTooltipState = hoverState ?? lastHoverState

            ZStack {
                Color.clear.contentShape(Rectangle())
                    .onGeometryChange(for: CGFloat.self) { _ in
                        proxy.plotFrame.map { geometry[$0].width } ?? 0
                    } action: { width in
                        let quantized = floor(width / 8) * 8
                        onPlotWidthChanged(quantized)
                    }
                    .onContinuousHover { phase in
                        switch phase {
                        case .active(let location):
                            if let frame = proxy.plotFrame, geometry[frame].contains(location),
                               let time: Double = proxy.value(atX: location.x - geometry[frame].minX) {
                                if hoverTime != time + now { hoverTime = time + now }
                            } else {
                                hoverTime = nil
                            }
                        case .ended:
                            hoverTime = nil
                        }
                    }

                ChartHoverLineView(
                    isActive: hoverActive,
                    cursorX: resolvedX,
                    plotRect: plotRect,
                    dots: dots
                )

                if let shownTooltipState, !compact {
                    ChartFloatingTooltipContainer(
                        isActive: hoverActive,
                        cursorX: resolvedX,
                        plotRect: plotRect
                    ) {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(spacing: 14) {
                                Text(Date(timeIntervalSince1970: wallClockOffset + shownTooltipState.time), format: .dateTime.hour().minute().second())
                                    .foregroundStyle(.secondary)
                                if let summary = shownTooltipState.summaryText {
                                    Spacer(minLength: 8)
                                    Text(summary)
                                        .foregroundStyle(.primary)
                                        .fontWeight(.semibold)
                                        .contentTransition(.numericText())
                                }
                            }
                            .lineLimit(1)

                            Rectangle()
                                .fill(Color.primary.opacity(0.08))
                                .frame(height: 0.5)

                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(shownTooltipState.rows) { row in
                                    HStack(spacing: 6) {
                                        if row.isActive {
                                            Circle()
                                                .fill(row.color)
                                                .frame(width: 6.5, height: 6.5)
                                        } else {
                                            Circle()
                                                .stroke(row.color.opacity(row.isMissing ? 0.25 : 0.45), lineWidth: 1.2)
                                                .frame(width: 6.5, height: 6.5)
                                        }
                                        Text(row.name)
                                            .foregroundStyle(row.isActive ? .primary : .secondary)
                                            .lineLimit(1)
                                        Spacer(minLength: 16)
                                        Text(row.valueText)
                                            .fontWeight(row.isActive ? .semibold : .regular)
                                            .foregroundStyle(row.isActive ? row.color : .secondary)
                                            .lineLimit(1)
                                            .contentTransition(.numericText())
                                    }
                                }
                            }
                        }
                        .frame(minWidth: 150, alignment: .leading)
                        .font(Theme.small.monospacedDigit())
                    }
                }
            }
            .onChange(of: liveCursorX) { _, nextX in
                if let nextX { lastHoverCursorX = nextX }
            }
            .onChange(of: hoverTime) { _, nextTime in
                if let hoverState { lastHoverState = hoverState }
                onHoverChanged(nextTime != nil)
            }
            .onDisappear {
                onHoverChanged(false)
            }
        }
    }
}

/// 只淡入新采样标记并附上轻柔光晕，历史阶梯、零值与缺测位置保持原样。
private struct FreshSampleDot: View {
    let color: Color
    @ViewState private var appeared = false
    @ViewState private var pulsing = false

    var body: some View {
        ZStack {
            Circle()
                .fill(color.opacity(pulsing ? 0.0 : 0.24))
                .frame(width: 11, height: 11)
                .scaleEffect(pulsing ? 1.55 : 0.8)
            Circle()
                .fill(color)
                .frame(width: 5, height: 5)
        }
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.easeOut(duration: 0.22)) { appeared = true }
            withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) { pulsing = true }
        }
    }
}

