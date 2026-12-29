import AppKit
import QuartzCore
import SwiftUI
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
    var lastHistoryRevision: UUID?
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
        let currentHistoryRevision = model.device?.history.contentRevision
        let nowDate = Date()

        let controlChanged = controlKey != gate.lastControlKey
        let historyChanged = currentHistoryRevision != gate.lastHistoryRevision
        let fallbackInterval = max(1.5, model.pollInterval)
        let shouldRefreshData = !gate.isHovering && nowDate >= gate.freezeUntil
            && (historyChanged || nowDate.timeIntervalSince(gate.lastRenderDate) >= fallbackInterval)

        if controlChanged || gate.cachedProjection == nil || shouldRefreshData {
            let metrics: Set<Int> = metric.isCombined ? [0, 1, 2] : [metric.index]
            let projection = model.chartProjection(metrics: metrics, ports: Set(shownPorts))
            let primaryAxis = model.chartAxis(for: projection, metric: metric.isCombined ? .power : metric, ports: shownPorts)
            let vAxis = metric.isCombined ? model.chartAxis(for: projection, metric: .voltage, ports: shownPorts) : nil
            let cAxis = metric.isCombined ? model.chartAxis(for: projection, metric: .current, ports: shownPorts) : nil

            gate.lastControlKey = controlKey
            gate.lastHistoryRevision = currentHistoryRevision
            gate.lastRenderDate = nowDate
            if controlChanged {
                gate.freezeUntil = nowDate.addingTimeInterval(0.05)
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
                    active: active && visibleInScroll,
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
    @ObservedObject private var model: PanelModel
    let compact: Bool
    private let active: Bool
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
    private let pollInterval: Double
    private let connected: Bool
    private let now: Double
    private let wallClockOffset: Double
    private var tracks: [[PowerChartReading]] { projection.readings[metric.index] }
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
        active: Bool,
        projection: PowerChartProjection,
        axis: PowerAxis,
        voltageAxis: PowerAxis?,
        currentAxis: PowerAxis?,
        onHoverChanged: @escaping (Bool) -> Void
    ) {
        _model = ObservedObject(wrappedValue: model)
        self.compact = compact
        self.active = active
        self.projection = projection
        self.axis = axis
        self.voltageAxis = voltageAxis
        self.currentAxis = currentAxis
        self.onHoverChanged = onHoverChanged
        seconds = model.chartSeconds
        pollInterval = model.pollInterval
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

    var body: some View {
        let minimum: CGFloat = metric.isCombined ? (compact ? 260 : 356) : (compact ? 150 : 190)
        let displayPortNames = (1...4).map { model.displayPortName($0) }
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
                    combinedPlot(height: area.size.height, displayPortNames: displayPortNames)
                } else {
                    plot(displayPortNames: displayPortNames).frame(height: area.size.height)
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
        .frame(maxWidth: .infinity, alignment: .leading)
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

        return Group {
            if compact {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 4) {
                        rangePicker
                        Spacer(minLength: 4)
                        portControls
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            rangePicker
                            Spacer(minLength: 0)
                        }
                        HStack {
                            Spacer(minLength: 0)
                            portControls
                        }
                    }
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) {
                        metricControls.fixedSize()
                        rangePicker
                        Spacer(minLength: 8)
                        portControls
                    }
                    HStack(spacing: 8) {
                        compactMetricPicker
                        rangePicker
                        Spacer(minLength: 8)
                        portControls
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            compactMetricPicker
                            rangePicker
                            Spacer(minLength: 0)
                        }
                        HStack {
                            Spacer(minLength: 0)
                            portControls
                        }
                    }
                }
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
            .padding(.horizontal, compact ? 4 : 6)
            .frame(height: height)
            .foregroundStyle(Color.accentColor)
            .contentShape(Rectangle())
        }
        .buttonStyle(TactilePressButtonStyle(scale: 0.92))
        .fixedSize()
        .help("显示全部端口曲线")
        .accessibilityLabel("显示全部端口曲线")

        return HStack(spacing: compact ? 3 : 4) {
            if !allShown {
                restore
                    .transition(.opacity.combined(with: .scale(scale: 0.88)))
            }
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

    private func combinedPlot(height: CGFloat, displayPortNames: [String]) -> some View {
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
                    showXAxis: item == .current,
                    displayPortNames: displayPortNames
                )
                .frame(height: cardHeight)
            }
        }
        .accessibilityLabel("功率、电压、电流综合曲线，最近 \(seconds / 60) 分钟")
    }

    private func combinedMetricCard(_ item: LiveMetric, axis: PowerAxis, showXAxis: Bool, displayPortNames: [String]) -> some View {
        let metricTracks = projection.readings[item.index]
        let hasReadings = shownPorts.contains { !metricTracks[$0].isEmpty }
        let summary = laneSummaryText(for: item, tracks: metricTracks)
        let accent = laneAccent(item)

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
            }

            LiveStreamingPlotView(
                projection: projection,
                metric: item,
                shownPorts: shownPorts,
                portDisplayNames: displayPortNames,
                seconds: seconds,
                pollInterval: pollInterval,
                connected: connected,
                compact: compact,
                active: active,
                axis: axis,
                isCombinedLane: true,
                showXAxis: showXAxis,
                wallClockOffset: wallClockOffset,
                revealDelay: Double(item.index) * 0.05,
                sharedHoverTime: $selectedTime,
                selectedRange: nil,
                onHoverChanged: { _ in }
            )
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

    private func plot(displayPortNames: [String]) -> some View {
        let hasReadings = shownPorts.contains { !tracks[$0].isEmpty }
        let selectionBinding = Binding<ClosedRange<Double>?>(
            get: { model.chartSelectedRange },
            set: { model.chartSelectedRange = $0 }
        )

        return LiveStreamingPlotView(
            projection: projection,
            metric: metric,
            shownPorts: shownPorts,
            portDisplayNames: displayPortNames,
            seconds: seconds,
            pollInterval: pollInterval,
            connected: connected,
            compact: compact,
            active: active,
            axis: axis,
            isCombinedLane: false,
            showXAxis: true,
            wallClockOffset: wallClockOffset,
            revealDelay: 0,
            sharedHoverTime: nil,
            selectedRange: compact ? nil : selectionBinding,
            onHoverChanged: onHoverChanged
        )
        .overlay {
            if !hasReadings {
                VStack(spacing: 8) {
                    Image(systemName: "waveform.path").font(Theme.large)
                    Text(connected ? "等待\(metric.rawValue)采样" : "连接后显示曲线").font(Theme.small)
                }.foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .accessibilityLabel("端口\(metric.rawValue)曲线，最近 \(seconds / 60) 分钟")
    }
}

private struct StreamBaseCacheKey: Equatable {
    let revision: UUID
    let projectionTime: Double
    let metricIndex: Int
    let seconds: Int
    let ports: [Int]
    let plotWidth: Int
}

private struct StreamRenderNode {
    let time: Double
    let value: Double
    let segment: Int
}

private struct StreamPortLookahead {
    let p1: StreamRenderNode
    let p2: StreamRenderNode?
    let fraction: Double
}

private struct StreamPortSeries {
    let nodes: [StreamRenderNode]
    let lookahead: StreamPortLookahead?
    let hasLiveTip: Bool
}

private final class LiveStreamState {
    var playhead: Double = 0
    var lastFrameTime: Double = 0
    var initialized = false
    var smoothedDelay: Double = 0
    var measuredCadence: Double = 0

    var animatedLower: Double = 0
    var animatedUpper: Double = 10
    var lastUnitKey = ""

    var revealTrigger = ""
    var revealStart: Double = 0
    var revealProgress: Double = 1
    var revealSettled = true

    var hoverFade: Double = 0
    var plotRect: CGRect = .zero

    var cacheKey: StreamBaseCacheKey?
    var cachedBodies: [[PowerChartReading]] = Array(repeating: [], count: 4)
    var cachedSplitIndices: [Int] = Array(repeating: 0, count: 4)

    func ensureBodies(
        projection: PowerChartProjection,
        metricIndex: Int,
        shownPorts: [Int],
        seconds: Int,
        plotWidth: CGFloat,
        tailWindow: Double
    ) {
        let quantizedWidth = max(120, Int(floor(plotWidth / 8) * 8))
        let key = StreamBaseCacheKey(
            revision: projection.contentRevision,
            projectionTime: projection.now,
            metricIndex: metricIndex,
            seconds: seconds,
            ports: shownPorts,
            plotWidth: quantizedWidth
        )
        guard cacheKey != key else { return }

        var bodies = Array(repeating: [PowerChartReading](), count: 4)
        var splits = Array(repeating: 0, count: 4)
        let tailCutoff = projection.now - tailWindow
        let downsampleWindow = (projection.now - Double(seconds) - 12)...(projection.now + 2)

        for port in shownPorts {
            let full = projection.readings[metricIndex][port]
            var low = 0, high = full.count
            while low < high {
                let mid = (low + high) / 2
                if full[mid].time < tailCutoff { low = mid + 1 } else { high = mid }
            }
            splits[port] = low
            if low > 0 {
                bodies[port] = ChartDownsampler.downsample(
                    Array(full[..<low]),
                    plotWidth: Double(quantizedWidth),
                    window: downsampleWindow,
                    alreadyOrdered: true
                )
            }
        }

        cachedBodies = bodies
        cachedSplitIndices = splits
        cacheKey = key
    }
}

/// 高帧率连续流式曲线画布：按真实轮询间隔动态缓冲并在两端连续插值，完全基于 `TimelineView` + `Canvas` 帧计算，不受系统减少动态效果影响。
private struct LiveStreamingPlotView: View {
    let projection: PowerChartProjection
    let metric: LiveMetric
    let shownPorts: [Int]
    let portDisplayNames: [String]
    let seconds: Int
    let pollInterval: Double
    let connected: Bool
    let compact: Bool
    let active: Bool
    let axis: PowerAxis
    let isCombinedLane: Bool
    let showXAxis: Bool
    let wallClockOffset: Double
    let revealDelay: Double
    let sharedHoverTime: Binding<Double?>?
    let selectedRange: Binding<ClosedRange<Double>?>?
    let onHoverChanged: (Bool) -> Void

    @ViewState private var state = LiveStreamState()
    @ViewState private var localHoverTime: Double?
    @ViewState private var lastHoverCursorX: CGFloat = 0
    @ViewState private var lastHoverState: PowerChartHoverState?
    @ViewState private var appActive = NSApp.isActive
    @ViewState private var settlePulse = 0

    private var activeHoverTime: Double? {
        sharedHoverTime?.wrappedValue ?? localHoverTime
    }

    private func setHoverTime(_ value: Double?) {
        if let sharedHoverTime {
            if sharedHoverTime.wrappedValue != value {
                sharedHoverTime.wrappedValue = value
            }
        } else {
            if localHoverTime != value {
                localHoverTime = value
            }
        }
    }

    private func hasBoundary(in boundaries: [Double], between start: Double, and end: Double) -> Bool {
        guard !boundaries.isEmpty, end > start else { return false }
        var low = 0, high = boundaries.count
        while low < high {
            let mid = (low + high) / 2
            if boundaries[mid] <= start { low = mid + 1 } else { high = mid }
        }
        return low < boundaries.count && boundaries[low] <= end
    }

    private func stepAnimation(at frameNow: Double) {
        let dt = state.lastFrameTime > 0 ? min(0.05, max(0.001, frameNow - state.lastFrameTime)) : (1.0 / 60.0)
        state.lastFrameTime = frameNow

        let trigger = "\(metric.rawValue)-\(seconds)-\(shownPorts)"
        if state.revealTrigger != trigger {
            state.revealTrigger = trigger
            state.revealStart = frameNow
            state.revealProgress = 0.001
            state.revealSettled = false
        }

        if !state.revealSettled {
            let elapsed = frameNow - (state.revealStart + revealDelay)
            if elapsed <= 0 {
                state.revealProgress = 0.001
            } else {
                let t = min(1.0, elapsed / AppleMotion.chartCurveDuration)
                state.revealProgress = 1.0 - pow(1.0 - t, 3.0)
                if t >= 1.0 {
                    state.revealProgress = 1.0
                    state.revealSettled = true
                }
            }
        }

        if state.lastUnitKey != metric.unit || !state.initialized {
            state.animatedLower = axis.lower
            state.animatedUpper = axis.upper
            state.lastUnitKey = metric.unit
        } else {
            let alphaAxis = 1.0 - exp(-dt / 0.18)
            state.animatedLower += (axis.lower - state.animatedLower) * alphaAxis
            state.animatedUpper += (axis.upper - state.animatedUpper) * alphaAxis
            if abs(axis.lower - state.animatedLower) < 0.001 { state.animatedLower = axis.lower }
            if abs(axis.upper - state.animatedUpper) < 0.001 { state.animatedUpper = axis.upper }
        }

        let isHovering = !compact && activeHoverTime != nil
        let targetFade = isHovering ? 1.0 : 0.0
        let alphaFade = 1.0 - exp(-dt / 0.08)
        state.hoverFade += (targetFade - state.hoverFade) * alphaFade
        if abs(targetFade - state.hoverFade) < 0.004 { state.hoverFade = targetFade }

        var latestDataTime: Double?
        var earliestDataTime: Double?
        let rawTracks = projection.readings[metric.index]
        for port in shownPorts {
            if let lastT = rawTracks[port].last?.time {
                latestDataTime = latestDataTime.map { max($0, lastT) } ?? lastT
            }
            if let firstT = rawTracks[port].first?.time {
                earliestDataTime = earliestDataTime.map { min($0, firstT) } ?? firstT
            }
        }

        guard let latestT = latestDataTime else {
            state.playhead = projection.now
            state.initialized = true
            return
        }

        let breakGap = max(pollInterval * 4.0 + 6.0, 20.0)
        let freshCutoff = max(pollInterval * 3.5 + 5.0, 15.0)
        var measuredMax: Double?

        for port in shownPorts {
            let track = rawTracks[port]
            guard let portLastT = track.last?.time, latestT - portLastT <= freshCutoff else { continue }
            guard track.count >= 2 else { continue }

            var anchor = track[track.count - 1]
            var idx = track.count - 2
            var steps = 0
            var distinctCount = 0
            while idx >= 0 && steps < 24 && distinctCount < 16 {
                let prev = track[idx]
                steps += 1
                idx -= 1
                guard prev.segment == anchor.segment else {
                    anchor = prev
                    continue
                }
                let dtSample = anchor.time - prev.time
                guard dtSample > 0 else { continue }
                if dtSample > breakGap {
                    anchor = prev
                    continue
                }
                // 跳过同次推送与轮询回波（< 0.35s 且功率几乎不变），沿真实前序采样累计真实记录周期。
                if dtSample < 0.35 && abs(anchor.value - prev.value) <= 0.05 {
                    continue
                }
                let clampedDt = min(max(dtSample, 0.5), max(pollInterval * 3.0, 15.0))
                measuredMax = measuredMax.map { max($0, clampedDt) } ?? clampedDt
                distinctCount += 1
                anchor = prev
            }
        }

        let observedCadence = max(measuredMax ?? pollInterval, pollInterval)
        state.measuredCadence = observedCadence

        let targetDelay = observedCadence * 1.2 + 0.45
        if !state.initialized || state.smoothedDelay <= 0 {
            state.smoothedDelay = targetDelay
        } else {
            let tau = targetDelay > state.smoothedDelay ? 1.6 : 6.0
            let alphaDelay = 1.0 - exp(-dt / tau)
            state.smoothedDelay += (targetDelay - state.smoothedDelay) * alphaDelay
        }

        let earliestT = earliestDataTime ?? latestT
        let historySpan = max(0, latestT - earliestT)
        let effectiveDelay = historySpan < state.smoothedDelay
            ? min(state.smoothedDelay, max(0.35, historySpan * 0.65))
            : state.smoothedDelay

        let nowMono = PowerHistory.now
        let frontierStaleLimit = max(observedCadence * 2.5 + 3.5, 10.0)
        var minFreshLastT: Double?
        for port in shownPorts {
            guard let lastT = rawTracks[port].last?.time else { continue }
            guard nowMono - lastT <= frontierStaleLimit else { continue }
            guard !hasBoundary(in: projection.boundaries[port], between: lastT, and: latestT) else { continue }
            minFreshLastT = minFreshLastT.map { min($0, lastT) } ?? lastT
        }
        let dataFrontier = minFreshLastT ?? latestT
        let silenceCutoff = max(observedCadence * 2.5 + 4.5, 12.0)
        let ceiling = (nowMono - dataFrontier > silenceCutoff)
            ? dataFrontier + max(pollInterval * 2.5, 5.0)
            : dataFrontier
        let desiredPlayhead = connected ? min(ceiling, nowMono - effectiveDelay) : latestT

        if !state.initialized || abs(desiredPlayhead - state.playhead) > max(10.0, Double(seconds) * 0.25) {
            state.playhead = desiredPlayhead
            state.initialized = true
        } else if !isHovering && connected {
            let lag = desiredPlayhead - state.playhead
            var rate = min(1.05, max(0.95, 1.0 + lag * 0.06))
            let headroom = ceiling - state.playhead
            if headroom < 0.40 {
                rate *= min(1.0, max(0.0, headroom / 0.40))
            }
            state.playhead = min(ceiling, state.playhead + dt * rate)
        } else if !isHovering && !connected {
            if abs(latestT - state.playhead) > 0.001 {
                let alphaSettle = 1.0 - exp(-dt / 0.22)
                state.playhead += (latestT - state.playhead) * alphaSettle
                if abs(latestT - state.playhead) < 0.01 { state.playhead = latestT }
            }
        }
    }

    private func computePlotRect(in size: CGSize) -> CGRect {
        let leftInset: CGFloat = isCombinedLane ? 42 : 48
        let rightInset: CGFloat = isCombinedLane ? 8 : 10
        let topInset: CGFloat = isCombinedLane ? 6 : 20
        let bottomInset: CGFloat = isCombinedLane ? (showXAxis ? 20 : 6) : 22
        let width = max(1, size.width - leftInset - rightInset)
        let height = max(1, size.height - topInset - bottomInset)
        return CGRect(x: leftInset, y: topInset, width: width, height: height)
    }

    private func portNodes(
        for port: Int,
        windowStart: Double,
        windowEnd: Double,
        plotWidth: CGFloat
    ) -> StreamPortSeries {
        let full = projection.readings[metric.index][port]
        guard !full.isEmpty else { return StreamPortSeries(nodes: [], lookahead: nil, hasLiveTip: false) }

        let boundaries = projection.boundaries[port]
        let tailWindow = max(
            state.smoothedDelay * 2.5 + 4.0,
            state.measuredCadence * 3.5 + 4.0,
            pollInterval * 3.0 + 4.0,
            Double(seconds) * 0.015
        )
        state.ensureBodies(
            projection: projection,
            metricIndex: metric.index,
            shownPorts: shownPorts,
            seconds: seconds,
            plotWidth: plotWidth,
            tailWindow: tailWindow
        )

        var nodes: [StreamRenderNode] = []

        func appendNode(_ time: Double, _ value: Double, _ segment: Int) {
            if let last = nodes.last, last.segment == segment {
                if abs(last.time - time) < 0.0005 {
                    nodes[nodes.count - 1] = StreamRenderNode(time: time, value: value, segment: segment)
                    return
                }
                if time - last.time < 0.35 && abs(value - last.value) <= 0.05 {
                    return
                }
            }
            if nodes.last == nil || time >= nodes.last!.time {
                nodes.append(StreamRenderNode(time: time, value: value, segment: segment))
            }
        }

        // 左边界连续插值锚点：避免平直段降采样折叠后左侧被错误截断。
        var firstLow = 0, firstHigh = full.count
        while firstLow < firstHigh {
            let mid = (firstLow + firstHigh) / 2
            if full[mid].time < windowStart { firstLow = mid + 1 } else { firstHigh = mid }
        }
        if firstLow > 0 && firstLow < full.count {
            let pLeft = full[firstLow - 1]
            let pRight = full[firstLow]
            if pLeft.segment == pRight.segment,
               pRight.time > windowStart,
               !hasBoundary(in: boundaries, between: pLeft.time, and: pRight.time) {
                let frac = (windowStart - pLeft.time) / max(0.0001, pRight.time - pLeft.time)
                let entryVal = pLeft.value + (pRight.value - pLeft.value) * max(0, min(1, frac))
                appendNode(windowStart, entryVal, pLeft.segment)
            }
        }

        let body = state.cachedBodies[port]
        if !body.isEmpty {
            var low = 0, high = body.count
            while low < high {
                let mid = (low + high) / 2
                if body[mid].time < windowStart { low = mid + 1 } else { high = mid }
            }
            nodes.reserveCapacity(max(16, body.count - low + 32))
            for idx in low..<body.count {
                let item = body[idx]
                if item.time > windowEnd { break }
                appendNode(item.time, item.value, item.segment)
            }
        }

        let splitIdx = min(full.count, state.cachedSplitIndices[port])
        for idx in splitIdx..<full.count {
            let item = full[idx]
            if item.time > windowEnd { break }
            if item.time >= windowStart {
                appendNode(item.time, item.value, item.segment)
            }
        }

        // 查找 <= windowEnd 的最后真实样本 p0 与 > windowEnd 的后续样本 p1/p2，在右端用真正样条前瞻细分代替线性拟合。
        var low = 0, high = full.count
        while low < high {
            let mid = (low + high) / 2
            if full[mid].time <= windowEnd { low = mid + 1 } else { high = mid }
        }
        let p0 = low > 0 ? full[low - 1] : nil
        var lookahead: StreamPortLookahead?
        var hasLiveTip = false

        if let p0 {
            let rightEdgeAllowance = connected
                ? max(p0.maximumInterval, state.measuredCadence * 3.0 + 5.0, pollInterval * 3.5 + 5.0)
                : p0.maximumInterval
            if windowEnd - p0.time <= rightEdgeAllowance,
               !hasBoundary(in: boundaries, between: p0.time, and: windowEnd) {
                if p0.time < windowStart {
                    appendNode(windowStart, p0.value, p0.segment)
                }

                let anchorTime = (nodes.last?.segment == p0.segment) ? nodes.last!.time : p0.time
                let anchorValue = (nodes.last?.segment == p0.segment) ? nodes.last!.value : p0.value

                func nextRenderable(from startIdx: Int, prevTime: Double, prevValue: Double) -> (sample: PowerChartReading, nextIdx: Int)? {
                    var idx = startIdx
                    while idx < full.count {
                        let cand = full[idx]
                        if cand.segment != p0.segment ||
                           cand.time - prevTime > rightEdgeAllowance ||
                           hasBoundary(in: boundaries, between: prevTime, and: cand.time) {
                            return nil
                        }
                        if cand.time - prevTime < 0.35 && abs(cand.value - prevValue) <= 0.05 && idx + 1 < full.count {
                            let peek = full[idx + 1]
                            if peek.segment == p0.segment &&
                               peek.time - prevTime <= rightEdgeAllowance &&
                               !hasBoundary(in: boundaries, between: prevTime, and: peek.time) {
                                idx += 1
                                continue
                            }
                        }
                        return (cand, idx + 1)
                    }
                    return nil
                }

                if let p1Match = nextRenderable(from: low, prevTime: anchorTime, prevValue: anchorValue) {
                    let p1 = p1Match.sample
                    let p1Node = StreamRenderNode(time: p1.time, value: p1.value, segment: p1.segment)
                    let p2Node = nextRenderable(from: p1Match.nextIdx, prevTime: p1.time, prevValue: p1.value).map {
                        StreamRenderNode(time: $0.sample.time, value: $0.sample.value, segment: $0.sample.segment)
                    }
                    let frac = max(0, min(1, (windowEnd - anchorTime) / max(0.0001, p1.time - anchorTime)))
                    lookahead = StreamPortLookahead(p1: p1Node, p2: p2Node, fraction: frac)
                    hasLiveTip = projection.latest[port] != nil
                } else {
                    appendNode(windowEnd, p0.value, p0.segment)
                    hasLiveTip = projection.latest[port] != nil
                }
            }
        }

        return StreamPortSeries(nodes: nodes, lookahead: lookahead, hasLiveTip: hasLiveTip)
    }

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
        let allowance = connected ? max(hit.maximumInterval, pollInterval * 3.5 + 5.0) : hit.maximumInterval
        return targetTime - hit.time <= allowance ? hit : nil
    }

    var body: some View {
        let _ = settlePulse
        let hasReadings = shownPorts.contains { !projection.readings[metric.index][$0].isEmpty }
        let shouldTick = active && appActive && (
            !state.initialized
            || connected
            || !state.revealSettled
            || abs(state.hoverFade - ((!compact && activeHoverTime != nil) ? 1.0 : 0.0)) > 0.004
            || abs(state.animatedLower - axis.lower) > 0.001
            || abs(state.animatedUpper - axis.upper) > 0.001
        )

        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !shouldTick)) { _ in
            let frameNow = CACurrentMediaTime()
            let _ = stepAnimation(at: frameNow)
            let windowEnd = state.playhead
            let windowStart = windowEnd - Double(seconds)
            let yLower = state.animatedLower
            let yUpper = max(yLower + 0.001, state.animatedUpper)
            let reveal = state.revealProgress
            let tipOpacity = max(0, 1.0 - state.hoverFade)
            let pulsePhase = 0.5 + 0.5 * sin(frameNow * 2.8)

            ZStack {
                Canvas(opaque: false, rendersAsynchronously: false) { context, size in
                    let plotRect = computePlotRect(in: size)
                    state.plotRect = plotRect
                    guard plotRect.width > 4, plotRect.height > 4 else { return }

                    func xForTime(_ t: Double) -> CGFloat {
                        let frac = (t - windowStart) / max(1, Double(seconds))
                        return plotRect.minX + CGFloat(frac) * plotRect.width
                    }

                    func yForValue(_ value: Double) -> CGFloat {
                        let frac = (value - yLower) / max(0.0001, yUpper - yLower)
                        let clamped = min(max(frac, 0), 1)
                        return plotRect.maxY - CGFloat(clamped) * plotRect.height
                    }

                    if !isCombinedLane {
                        let unitText = context.resolve(
                            Text(metric.unit)
                                .font(.system(size: 11).monospacedDigit())
                                .foregroundStyle(.secondary)
                        )
                        context.draw(unitText, at: CGPoint(x: plotRect.minX, y: 3), anchor: .topLeading)
                    }

                    if hasReadings {
                        let yTicks: [Double] = {
                            if !isCombinedLane { return axis.ticks }
                            if axis.ticks.count <= 3 { return axis.ticks }
                            return [axis.ticks.first ?? axis.lower, (axis.lower + axis.upper) * 0.5, axis.ticks.last ?? axis.upper]
                        }()

                        for tick in yTicks {
                            let y = yForValue(tick)
                            guard y >= plotRect.minY - 2 && y <= plotRect.maxY + 2 else { continue }
                            var grid = Path()
                            grid.move(to: CGPoint(x: plotRect.minX, y: y))
                            grid.addLine(to: CGPoint(x: plotRect.maxX, y: y))
                            context.stroke(
                                grid,
                                with: .color(.primary.opacity(isCombinedLane ? 0.08 : 0.09)),
                                style: StrokeStyle(lineWidth: 0.5, dash: [3, 4])
                            )
                            let label = context.resolve(
                                Text(metric.format(tick))
                                    .font(.system(size: isCombinedLane ? 10.5 : 11).monospacedDigit())
                                    .foregroundStyle(.secondary)
                            )
                            context.draw(label, at: CGPoint(x: plotRect.minX - 6, y: y), anchor: .trailing)
                        }

                        if showXAxis {
                            let intervals = max(1, min(9, Int(plotRect.width / 115) - 1))
                            for step in 0...intervals {
                                let frac = Double(step) / Double(intervals)
                                let tickTime = windowStart + Double(seconds) * frac
                                let x = plotRect.minX + CGFloat(frac) * plotRect.width
                                let anchor: UnitPoint = step == 0 ? .topLeading : (step == intervals ? .topTrailing : .top)
                                let timeText = Date(timeIntervalSince1970: wallClockOffset + tickTime)
                                    .formatted(.dateTime.hour().minute().second())
                                let label = context.resolve(
                                    Text(timeText)
                                        .font(.system(size: 11).monospacedDigit())
                                        .foregroundStyle(.secondary)
                                )
                                context.draw(label, at: CGPoint(x: x, y: plotRect.maxY + 5), anchor: anchor)
                            }
                        }
                    }

                    if !compact, !isCombinedLane, let range = selectedRange?.wrappedValue {
                        let startX = max(plotRect.minX, xForTime(range.lowerBound))
                        let endX = min(plotRect.maxX, xForTime(range.upperBound))
                        if endX > startX {
                            let rect = CGRect(x: startX, y: plotRect.minY, width: endX - startX, height: plotRect.height)
                            context.fill(Path(rect), with: .color(.secondary.opacity(0.08)))
                        }
                    }

                    guard hasReadings else { return }

                    let tracks = projection.readings[metric.index]
                    let activeAreaCount = isCombinedLane
                        ? shownPorts.filter { !tracks[$0].isEmpty && (tracks[$0].last?.value ?? 0) > 0.01 }.count
                        : shownPorts.count
                    let shouldFillArea = !metric.isCumulative && (isCombinedLane ? activeAreaCount <= 1 : shownPorts.count == 1)
                    let lineWidth: CGFloat = isCombinedLane ? (compact ? 1.5 : 1.9) : (compact ? 1.8 : 2.3)

                    var freshTips: [(color: Color, x: CGFloat, y: CGFloat)] = []

                    context.drawLayer { layer in
                        layer.clip(to: Path(plotRect.insetBy(dx: 0, dy: -4)))

                        for port in shownPorts {
                            let color = Theme.portColors[port]
                            let series = portNodes(for: port, windowStart: windowStart, windowEnd: windowEnd, plotWidth: plotRect.width)
                            let nodes = series.nodes
                            guard !nodes.isEmpty else { continue }

                            var segStart = 0
                            while segStart < nodes.count {
                                let segmentID = nodes[segStart].segment
                                var segEnd = segStart + 1
                                while segEnd < nodes.count && nodes[segEnd].segment == segmentID {
                                    segEnd += 1
                                }

                                let isLastSegment = segEnd == nodes.count
                                var pts = (segStart..<segEnd).map { idx in
                                    CGPoint(x: xForTime(nodes[idx].time), y: yForValue(nodes[idx].value))
                                }

                                var activeFraction: Double?
                                var hasExtraTangent = false
                                if isLastSegment, let lookahead = series.lookahead,
                                   lookahead.p1.segment == segmentID {
                                    pts.append(CGPoint(x: xForTime(lookahead.p1.time), y: yForValue(lookahead.p1.value)))
                                    if let p2 = lookahead.p2, p2.segment == segmentID {
                                        pts.append(CGPoint(x: xForTime(p2.time), y: yForValue(p2.value)))
                                        hasExtraTangent = true
                                    }
                                    activeFraction = lookahead.fraction
                                }

                                var renderedEndPoint: CGPoint?
                                if pts.count == 1 {
                                    let r: CGFloat = compact ? 1.8 : 2.3
                                    let dotRect = CGRect(x: pts[0].x - r, y: pts[0].y - r, width: r * 2, height: r * 2)
                                    layer.fill(Path(ellipseIn: dotRect), with: .color(color))
                                    renderedEndPoint = pts[0]
                                } else {
                                    let curve = monotoneCurvePath(
                                        points: pts,
                                        activeEndFraction: activeFraction,
                                        hasExtraTangentPoint: hasExtraTangent
                                    )
                                    if shouldFillArea && (!isCombinedLane || (tracks[port].last?.value ?? 0) > 0.01) {
                                        var areaPath = Path()
                                        areaPath.addPath(curve.path)
                                        areaPath.addLine(to: CGPoint(x: curve.endPoint.x, y: plotRect.maxY))
                                        areaPath.addLine(to: CGPoint(x: pts.first!.x, y: plotRect.maxY))
                                        areaPath.closeSubpath()
                                        layer.fill(
                                            areaPath,
                                            with: .linearGradient(
                                                Gradient(colors: [color.opacity(0.16), color.opacity(0.012)]),
                                                startPoint: CGPoint(x: 0, y: plotRect.minY),
                                                endPoint: CGPoint(x: 0, y: plotRect.maxY)
                                            )
                                        )
                                    }
                                    layer.stroke(
                                        curve.path,
                                        with: .color(color),
                                        style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
                                    )
                                    renderedEndPoint = curve.endPoint
                                }

                                if isLastSegment, series.hasLiveTip, !isCombinedLane, !compact, let endPt = renderedEndPoint {
                                    freshTips.append((color, endPt.x, endPt.y))
                                }

                                segStart = segEnd
                            }
                        }

                        if reveal < 0.999 {
                            let feather: CGFloat = 32
                            let head = (plotRect.width + feather) * CGFloat(reveal)
                            let solidStop = Double(max(0, min(1, (head - feather) / max(1, plotRect.width))))
                            let clearStop = Double(max(solidStop, min(1, head / max(1, plotRect.width))))
                            layer.blendMode = .destinationIn
                            layer.fill(
                                Path(plotRect.insetBy(dx: 0, dy: -6)),
                                with: .linearGradient(
                                    Gradient(stops: [
                                        .init(color: .black, location: 0),
                                        .init(color: .black, location: solidStop),
                                        .init(color: .clear, location: clearStop),
                                        .init(color: .clear, location: 1)
                                    ]),
                                    startPoint: CGPoint(x: plotRect.minX, y: 0),
                                    endPoint: CGPoint(x: plotRect.maxX, y: 0)
                                )
                            )
                        }
                    }

                    if tipOpacity > 0.02 && reveal >= 0.96 {
                        for tip in freshTips {
                            let haloR: CGFloat = 3.5 + CGFloat(pulsePhase) * 3.0
                            let haloRect = CGRect(x: tip.x - haloR, y: tip.y - haloR, width: haloR * 2, height: haloR * 2)
                            context.fill(
                                Path(ellipseIn: haloRect),
                                with: .color(tip.color.opacity((0.28 - 0.18 * pulsePhase) * tipOpacity))
                            )
                            let coreR: CGFloat = 2.6
                            let coreRect = CGRect(x: tip.x - coreR, y: tip.y - coreR, width: coreR * 2, height: coreR * 2)
                            context.fill(
                                Path(ellipseIn: coreRect),
                                with: .color(tip.color.opacity(tipOpacity))
                            )
                        }
                    }
                }

                LiveChartHoverOverlay(
                    metric: metric,
                    shownPorts: shownPorts,
                    portDisplayNames: portDisplayNames,
                    shownRangeStart: windowStart,
                    seconds: seconds,
                    yLower: yLower,
                    yUpper: yUpper,
                    wallClockOffset: wallClockOffset,
                    plotRect: state.plotRect,
                    compact: compact,
                    hasReadings: hasReadings,
                    showTooltip: !isCombinedLane && !compact,
                    hoverTime: activeHoverTime,
                    lastHoverCursorX: $lastHoverCursorX,
                    lastHoverState: $lastHoverState,
                    readingProvider: { port, targetTime in reading(port: port, at: targetTime) },
                    onHoverTimeChange: { next in setHoverTime(next) },
                    onDragSelect: selectedRange.map { binding in
                        { startX, endX in
                            guard state.plotRect.width > 1 else { return }
                            let minX = state.plotRect.minX, maxX = state.plotRect.maxX
                            let clampedA = min(max(startX, minX), maxX)
                            let clampedB = min(max(endX, minX), maxX)
                            let tA = windowStart + Double((clampedA - minX) / state.plotRect.width) * Double(seconds)
                            let tB = windowStart + Double((clampedB - minX) / state.plotRect.width) * Double(seconds)
                            let lo = min(tA, tB), hi = max(tA, tB)
                            if hi - lo >= 0.5 {
                                setHoverTime(nil)
                                binding.wrappedValue = lo...hi
                            }
                        }
                    }
                )
            }
        }
        .onChange(of: activeHoverTime != nil) { _, hovering in
            state.lastFrameTime = CACurrentMediaTime()
            onHoverChanged(hovering)
        }
        .onChange(of: connected) { _, next in
            if !next {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    settlePulse &+= 1
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            state.lastFrameTime = CACurrentMediaTime()
            appActive = true
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in
            appActive = false
        }
        .onDisappear {
            onHoverChanged(false)
        }
    }
}

/// Fritsch-Carlson 单调三次样条路径：保单调无过冲（空载贴 0W 切换时绝不会下凹出负值），支持右端 de Casteljau 部分细分。
private func monotoneCurvePath(
    points: [CGPoint],
    activeEndFraction: Double? = nil,
    hasExtraTangentPoint: Bool = false
) -> (path: Path, endPoint: CGPoint) {
    var path = Path()
    guard !points.isEmpty else { return (path, .zero) }
    if points.count == 1 {
        return (path, points[0])
    }
    if points.count == 2 {
        path.move(to: points[0])
        if let uRaw = activeEndFraction, !hasExtraTangentPoint {
            let u = CGFloat(max(0, min(1, uRaw)))
            let tip = CGPoint(
                x: points[0].x + (points[1].x - points[0].x) * u,
                y: points[0].y + (points[1].y - points[0].y) * u
            )
            path.addLine(to: tip)
            return (path, tip)
        }
        path.addLine(to: points[1])
        return (path, points[1])
    }

    let n = points.count
    var dx = [Double](repeating: 0, count: n - 1)
    var m = [Double](repeating: 0, count: n - 1)
    for k in 0..<(n - 1) {
        let d = Double(points[k + 1].x - points[k].x)
        dx[k] = d
        m[k] = d > 0.0001 ? Double(points[k + 1].y - points[k].y) / d : 0
    }

    var tangents = [Double](repeating: 0, count: n)
    tangents[0] = m[0]
    tangents[n - 1] = m[n - 2]
    for i in 1..<(n - 1) {
        if dx[i - 1] <= 0.0001 || dx[i] <= 0.0001 || m[i - 1] * m[i] <= 0 {
            tangents[i] = 0
        } else {
            let w1 = 2.0 * dx[i] + dx[i - 1]
            let w2 = dx[i] + 2.0 * dx[i - 1]
            tangents[i] = (w1 + w2) / (w1 / m[i - 1] + w2 / m[i])
        }
    }

    for k in 0..<(n - 1) {
        if abs(m[k]) < 1e-9 {
            tangents[k] = 0
            tangents[k + 1] = 0
        } else {
            let a = tangents[k] / m[k]
            let b = tangents[k + 1] / m[k]
            let s = a * a + b * b
            if s > 9.0 {
                let tau = 3.0 / sqrt(s)
                tangents[k] = tau * a * m[k]
                tangents[k + 1] = tau * b * m[k]
            }
        }
    }

    func lerp(_ a: CGPoint, _ b: CGPoint, _ t: CGFloat) -> CGPoint {
        CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
    }

    let activeIndex: Int? = activeEndFraction.map { _ in max(0, n - (hasExtraTangentPoint ? 3 : 2)) }
    let segmentLimit = activeIndex.map { $0 + 1 } ?? (n - 1)

    path.move(to: points[0])
    var finalPoint = points[0]
    for k in 0..<segmentLimit {
        let stepX = dx[k] / 3.0
        let p0 = points[k]
        let p3 = points[k + 1]
        let c1 = CGPoint(x: p0.x + CGFloat(stepX), y: p0.y + CGFloat(tangents[k] * stepX))
        let c2 = CGPoint(x: p3.x - CGFloat(stepX), y: p3.y - CGFloat(tangents[k + 1] * stepX))

        if let activeIndex, k == activeIndex, let uRaw = activeEndFraction {
            let u = CGFloat(max(0, min(1, uRaw)))
            let q0 = lerp(p0, c1, u)
            let q1 = lerp(c1, c2, u)
            let q2 = lerp(c2, p3, u)
            let r0 = lerp(q0, q1, u)
            let r1 = lerp(q1, q2, u)
            let tip = lerp(r0, r1, u)
            path.addCurve(to: tip, control1: q0, control2: r0)
            finalPoint = tip
        } else {
            path.addCurve(to: p3, control1: c1, control2: c2)
            finalPoint = p3
        }
    }
    return (path, finalPoint)
}

/// 隔离交互悬停与选区手势，移动指针或显示浮窗时不会引起外层画布或父视图重排。
private struct LiveChartHoverOverlay: View {
    let metric: LiveMetric
    let shownPorts: [Int]
    let portDisplayNames: [String]
    let shownRangeStart: Double
    let seconds: Int
    let yLower: Double
    let yUpper: Double
    let wallClockOffset: Double
    let plotRect: CGRect
    let compact: Bool
    let hasReadings: Bool
    let showTooltip: Bool
    let hoverTime: Double?
    @Binding var lastHoverCursorX: CGFloat
    @Binding var lastHoverState: PowerChartHoverState?
    let readingProvider: (Int, Double) -> PowerChartReading?
    let onHoverTimeChange: (Double?) -> Void
    let onDragSelect: ((CGFloat, CGFloat) -> Void)?

    var body: some View {
        let hoverActive = !compact && hoverTime != nil && hasReadings && plotRect.width > 1
        let hoveredReadings: [PowerChartReading?] = hoverActive
            ? (0..<4).map { port in shownPorts.contains(port) ? hoverTime.flatMap { readingProvider(port, $0) } : nil }
            : Array(repeating: nil, count: 4)
        let hoverState: PowerChartHoverState? = (hoverActive && showTooltip) ? hoverTime.map { t in
            var additiveTotal = 0.0
            var hasAnyReading = false
            let isAdditiveMetric = metric == .power || metric == .energy || metric == .charge
            let rows = shownPorts.map { port in
                let item = hoveredReadings[port]
                let title = portDisplayNames[port]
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

        let liveCursorX: CGFloat? = hoverTime.flatMap { t in
            guard plotRect.width > 1 else { return nil }
            let frac = (t - shownRangeStart) / max(1, Double(seconds))
            return plotRect.minX + CGFloat(frac) * plotRect.width
        }
        let resolvedX = liveCursorX ?? (lastHoverCursorX > 0 ? lastHoverCursorX : plotRect.minX)
        let ySpan = max(0.0001, yUpper - yLower)
        let dots: [ChartHoverDot] = hoverActive ? shownPorts.compactMap { port in
            guard let hit = hoveredReadings[port] else { return nil }
            let frac = min(max((hit.value - yLower) / ySpan, 0), 1)
            let py = plotRect.maxY - CGFloat(frac) * plotRect.height
            return ChartHoverDot(id: port, y: py, color: Theme.portColors[port])
        } : []
        let shownTooltipState = hoverState ?? lastHoverState

        let base = Color.clear
            .contentShape(Rectangle())
            .onContinuousHover { phase in
                switch phase {
                case .active(let location):
                    if plotRect.width > 1, plotRect.contains(location) {
                        let frac = Double((location.x - plotRect.minX) / plotRect.width)
                        let time = shownRangeStart + Double(seconds) * frac
                        onHoverTimeChange(time)
                    } else {
                        onHoverTimeChange(nil)
                    }
                case .ended:
                    onHoverTimeChange(nil)
                }
            }

        ZStack {
            if let onDragSelect {
                base.gesture(
                    DragGesture(minimumDistance: 4).onChanged { value in
                        onDragSelect(value.startLocation.x, value.location.x)
                    }
                )
            } else {
                base
            }

            ChartHoverLineView(
                isActive: hoverActive,
                cursorX: resolvedX,
                plotRect: plotRect,
                dots: dots
            )

            if showTooltip, let shownTooltipState {
                ChartFloatingTooltipContainer(
                    isActive: hoverActive,
                    cursorX: resolvedX,
                    plotRect: plotRect
                ) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 10) {
                            Text(Date(timeIntervalSince1970: wallClockOffset + shownTooltipState.time), format: .dateTime.hour().minute().second())
                                .foregroundStyle(.secondary)
                            if let summary = shownTooltipState.summaryText {
                                Spacer(minLength: 4)
                                Text(summary)
                                    .foregroundStyle(.primary)
                                    .fontWeight(.semibold)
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
                                    Spacer(minLength: 10)
                                    Text(row.valueText)
                                        .fontWeight(row.isActive ? .semibold : .regular)
                                        .foregroundStyle(row.isActive ? row.color : .secondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    .frame(width: 174, alignment: .leading)
                    .font(Theme.small.monospacedDigit())
                }
            }
        }
        .onChange(of: liveCursorX) { _, nextX in
            if let nextX { lastHoverCursorX = nextX }
        }
        .onChange(of: hoverTime) { _, _ in
            if let hoverState { lastHoverState = hoverState }
        }
    }
}

