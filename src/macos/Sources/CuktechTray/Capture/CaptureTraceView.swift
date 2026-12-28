import AppKit
import SwiftUI
import Charts
import Combine
import UniformTypeIdentifiers
import CuktechCore

extension CaptureSample {
    var statusText: String {
        power < 0 ? "缺测" : isSharedChannel ? "C3+A 共用计量" : live ? "输出" : "空载"
    }

    func reading(_ value: Double) -> String {
        power < 0 || value < 0 ? "—" : String(format: "%.1f", value)
    }
}

private extension CaptureReportMetric {
    func value(_ sample: CaptureSample) -> Double {
        switch self {
        case .power: sample.power; case .voltage: sample.voltage; case .current: sample.current
        case .energy, .charge: -1
        }
    }
    var digits: Int { self == .energy ? 2 : 1 }
    var isCumulative: Bool { self == .energy || self == .charge }

    func label(_ value: Double) -> String {
        value < 0 ? "—" : String(format: "%.*f %@", digits, value, unit)
    }

    func axis(maximum: Double) -> PowerAxis {
        PowerAxis(maximum: maximum, resolution: self == .energy ? 0.01 : 0.1)
    }
}

private struct CaptureChartAxes<X: Plottable>: ViewModifier {
    let metric: CaptureReportMetric
    let axis: PowerAxis
    let duration: Double
    let time: (Double) -> X
    @ViewState private var intervals = 1

    func body(content: Content) -> some View {
        let end = Int(duration)
        let count = min(intervals, end)
        let seconds = (0...count).map { end * $0 / max(1, count) }
        content
            .chartXAxis {
                AxisMarks(values: seconds.map { time(Double($0)) }) { value in
                    let anchor: UnitPoint = value.index == 0 ? .topLeading : value.index == value.count - 1 ? .topTrailing : .top
                    AxisValueLabel(anchor: anchor, collisionResolution: .greedy(minimumSpacing: 8), orientation: .horizontal) {
                        let tick = seconds[value.index]
                        Text(end < 60 ? "\(tick)s" : String(format: "%d:%02d", tick / 60, tick % 60))
                            .font(Theme.small.monospacedDigit())
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: axis.ticks) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                        .foregroundStyle(.primary.opacity(0.09))
                    AxisValueLabel {
                        if let number = value.as(Double.self) {
                            Text(metric.label(number)).font(Theme.small.monospacedDigit())
                        }
                    }
                }
            }
            .chartYScale(domain: 0...axis.upper, range: .plotDimension(startPadding: 4, endPadding: 8))
            .chartLegend(.hidden)
            .chartPlotStyle { $0.clipped() }
            .chartGesture { proxy in
                DragGesture().onChanged { value in
                    proxy.selectXRange(from: value.startLocation.x, to: value.location.x)
                }
            }
            .onGeometryChange(for: Int.self) { geometry in
                max(1, min(5, Int(geometry.size.width / 120)))
            } action: { intervals = $0 }
    }
}

@MainActor
@ChartContentBuilder
private func captureReading<X: Plottable, S: Plottable>(time: X, value: Double, metric: CaptureReportMetric,
                                                       series: S, color: Color, isolated: Bool, muted: Bool = false,
                                                       showArea: Bool = false, dash: [CGFloat] = []) -> some ChartContent {
    if isolated {
        PointMark(x: .value("时间", time), y: .value(metric.rawValue, value))
            .foregroundStyle(color).symbolSize(muted ? 8 : 16).zIndex(muted ? 0 : 1)
    } else {
        if showArea && !metric.isCumulative && !muted {
            AreaMark(x: .value("时间", time), yStart: .value("下界", 0), yEnd: .value(metric.rawValue, value),
                     series: .value("连续采样", series))
                .foregroundStyle(LinearGradient(colors: [color.opacity(0.15), color.opacity(0.012)],
                                                startPoint: .top, endPoint: .bottom))
                .interpolationMethod(.monotone)
                .zIndex(0)
        }
        LineMark(x: .value("时间", time), y: .value(metric.rawValue, value), series: .value("连续采样", series))
            .foregroundStyle(color)
            .lineStyle(StrokeStyle(lineWidth: muted ? 1.1 : 2.1, lineCap: .round, lineJoin: .round, dash: dash))
            .interpolationMethod(metric.isCumulative ? .linear : .monotone)
            .zIndex(muted ? 0 : 1)
    }
}

private struct CaptureMetricPicker: View {
    let metrics: [CaptureReportMetric]
    @Binding var selection: CaptureReportMetric
    @Namespace private var metricNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(selection: Binding<CaptureReportMetric>, metrics: [CaptureReportMetric] = CaptureReportMetric.allCases) {
        _selection = selection
        self.metrics = metrics
    }

    var body: some View {
        HStack(spacing: 2) {
            ForEach(metrics, id: \.self) { item in
                let selected = selection == item
                Button {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.82)) {
                        selection = item
                    }
                } label: {
                    Text(item.rawValue)
                        .padding(.horizontal, 10)
                        .frame(height: 23)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .background {
                    if selected {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(.background)
                            .shadow(color: .black.opacity(0.14), radius: 1, y: 0.5)
                            .matchedGeometryEffect(id: "metricPill", in: metricNamespace)
                    }
                }
                .foregroundStyle(selected ? .primary : .secondary)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .font(.system(size: 12, weight: .medium))
        .padding(2)
        .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
        .fixedSize()
    }
}

private struct CaptureLiveDot: View {
    let color: Color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var pulsing = false

    var body: some View {
        ZStack {
            if !reduceMotion && NSApp.isActive {
                Circle()
                    .stroke(color.opacity(pulsing ? 0 : 0.45), lineWidth: 1.5)
                    .frame(width: 7, height: 7)
                    .scaleEffect(pulsing ? 2.2 : 1.0)
            }
            Circle()
                .fill(color)
                .frame(width: 6, height: 6)
        }
        .frame(width: 16, height: 16)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 1.35).repeatForever(autoreverses: false)) {
                pulsing = true
            }
        }
    }
}

private struct TraceGap: Identifiable {
    let start: Double
    let end: Double
    var id: Double { start }
}

struct CaptureTraceView: View {
    let accumulator: CaptureAccumulator
    let samples: [CaptureSample]
    let port: Int
    let portName: String
    let isLive: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var metric = CaptureReportMetric.power
    @ViewState private var selectedTime: Double?
    @ViewState private var selectedRange: ClosedRange<Double>?
    @ViewState private var rangeStatistics: CaptureStatistics?
    private let fullStatistics: CaptureStatistics
    private let cumulative: [CaptureOutputPoint]
    private let segments: [Int]
    private let gaps: [TraceGap]
    private let axes: [PowerAxis]
    private let samplesAreOrdered: Bool
    private let maximumSampleTime: Double

    init(accumulator: CaptureAccumulator, port: Int, portName: String? = nil, isLive: Bool = false) {
        self.accumulator = accumulator
        let samples = accumulator.samples
        self.samples = samples
        self.port = port
        self.portName = portName ?? PortData.portName(port + 1)
        self.isLive = isLive
        var segments: [Int] = [], missing: [TraceGap] = []
        segments.reserveCapacity(samples.count)
        var maxima = [0.0, 0.0, 0.0, 0.0, 0.0], segment = 0, maximumSampleTime = 0.0
        let cumulative = accumulator.cumulativeOutput()
        self.cumulative = cumulative
        var samplesAreOrdered = true
        for (index, sample) in samples.enumerated() {
            maximumSampleTime = max(maximumSampleTime, sample.t)
            if index > 0 {
                let previousTime = samples[index - 1].t
                if sample.t < previousTime { samplesAreOrdered = false }
                if sample.t - previousTime > (sample.maximumInterval ?? CaptureAccumulator.maximumSampleGap) {
                    missing.append(TraceGap(start: previousTime, end: sample.t))
                }
            }
            if !cumulative[index].hasMeasuredInterval { segment += 1 }
            segments.append(segment)
            if sample.sharedPassenger != true && sample.power >= 0 {
                maxima[0] = max(maxima[0], sample.power)
                maxima[1] = max(maxima[1], sample.voltage)
                maxima[2] = max(maxima[2], sample.current)
                maxima[3] = max(maxima[3], cumulative[index].outputEnergyWh)
                maxima[4] = max(maxima[4], cumulative[index].outputChargeMAh)
            }
        }
        self.segments = segments
        gaps = missing
        axes = CaptureReportMetric.allCases.map { $0.axis(maximum: maxima[$0.index]) }
        self.samplesAreOrdered = samplesAreOrdered
        self.maximumSampleTime = maximumSampleTime
        fullStatistics = accumulator.statistics()
    }

    private var color: Color { Theme.portColors[port] }
    private var upperBound: Double { axes[metric.index].upper }
    private var selectedIndex: Int? {
        selectedTime.flatMap { time in nearestSampleIndex(samples, to: time, at: { $0.t }, isOrdered: samplesAreOrdered) }
    }
    private var selectedStatistics: CaptureStatistics {
        rangeStatistics ?? fullStatistics
    }
    private func value(at index: Int) -> Double {
        if samples[index].sharedPassenger == true || samples[index].power < 0 { return -1 }
        return metric == .energy ? cumulative[index].outputEnergyWh : metric == .charge ? cumulative[index].outputChargeMAh : metric.value(samples[index])
    }

    var body: some View {
        let duration = max(1, maximumSampleTime)
        let latestValidIndex = isLive && selectedTime == nil ? samples.indices.last(where: { value(at: $0) >= 0 }) : nil
        VStack(alignment: .leading, spacing: 12) {
            let coverage = accumulator.hasCompleteSamples ? "\(samples.count) 个采样"
                : "保留前 \(samples.count)/\(accumulator.sampleCount) 个采样"
            let titleBlock = VStack(alignment: .leading, spacing: 3) {
                if !isLive {
                    HStack(spacing: 7) {
                        RealisticPortSocket(portIndex: port + 1, active: !samples.isEmpty, color: color, scale: 0.72)
                        Text(portName + " · 采集曲线").font(Theme.medium.weight(.semibold))
                    }
                }
                Text(coverage + (gaps.isEmpty ? "" : " · 灰带为缺测"))
                    .font(Theme.small).foregroundStyle(.secondary)
            }
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .center, spacing: 12) {
                    titleBlock
                    Spacer(minLength: 8)
                    CaptureMetricPicker(selection: $metric)
                }
                VStack(alignment: .leading, spacing: 8) {
                    titleBlock
                    CaptureMetricPicker(selection: $metric)
                }
            }
            Chart {
                if let selectedRange {
                    RectangleMark(xStart: .value("选区开始", selectedRange.lowerBound),
                                  xEnd: .value("选区结束", selectedRange.upperBound),
                                  yStart: .value("下界", 0), yEnd: .value("上界", upperBound))
                        .foregroundStyle(color.opacity(0.07))
                }
                ForEach(gaps) { gap in
                    RectangleMark(xStart: .value("缺测开始", gap.start), xEnd: .value("缺测结束", gap.end),
                                  yStart: .value("下界", 0), yEnd: .value("上界", upperBound))
                        .foregroundStyle(.secondary.opacity(0.07))
                }
                ForEach(samples.indices, id: \.self) { index in
                    let sample = samples[index]
                    let value = value(at: index)
                    if value >= 0 {
                        let segment = segments[index]
                        let isolated = (index == 0 || segments[index - 1] != segment || self.value(at: index - 1) < 0)
                            && (index == samples.count - 1 || segments[index + 1] != segment || self.value(at: index + 1) < 0)
                        captureReading(time: sample.t, value: value, metric: metric, series: segment,
                                       color: color, isolated: isolated, showArea: true)
                    }
                }
                if let latestValidIndex {
                    let latestSample = samples[latestValidIndex]
                    let latestValue = value(at: latestValidIndex)
                    PointMark(x: .value("时间", latestSample.t), y: .value(metric.rawValue, latestValue))
                        .foregroundStyle(color)
                        .symbol { CaptureLiveDot(color: color).id(latestSample.t) }
                        .zIndex(2)
                }
                if let index = selectedIndex {
                    let sample = samples[index]
                    let value = value(at: index)
                    RuleMark(x: .value("时间", sample.t))
                        .foregroundStyle(.secondary.opacity(0.35))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        .zIndex(2)
                        .annotation(position: .top, spacing: 8, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(String(format: "%.1f s", sample.t))
                                    Spacer(minLength: 12)
                                    Text(sample.statusText)
                                        .foregroundStyle(.secondary)
                                }
                                Text(sample.power < 0 ? "—" : String(format: "%.1f V  ·  %.1f A", sample.voltage, sample.current))
                                if value >= 0 {
                                    Text(metric == .energy ? captureEnergyText(value) : metric.label(value))
                                        .foregroundStyle(color).fontWeight(.semibold)
                                }
                            }
                            .font(Theme.small.monospacedDigit()).padding(10)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
                        }
                    if value >= 0 {
                        PointMark(x: .value("时间", sample.t), y: .value(metric.rawValue, value))
                            .foregroundStyle(color).symbolSize(38).zIndex(2)
                    }
                }
            }
            .chartXScale(domain: 0...duration, range: .plotDimension(startPadding: 6, endPadding: 6))
            .modifier(CaptureChartAxes(metric: metric, axis: axes[metric.index], duration: duration, time: { $0 }))
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.24), value: axes[metric.index])
            .chartXSelection(range: $selectedRange)
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    Color.clear.contentShape(Rectangle())
                        .onContinuousHover { phase in
                            switch phase {
                            case .active(let location):
                                if let frame = proxy.plotFrame, geometry[frame].contains(location),
                                   let time: Double = proxy.value(atX: location.x - geometry[frame].minX),
                                   let index = nearestSampleIndex(samples, to: time, at: { $0.t },
                                                                  isOrdered: samplesAreOrdered) {
                                    let sampleTime = samples[index].t
                                    if selectedTime != sampleTime { selectedTime = sampleTime }
                                } else { selectedTime = nil }
                            case .ended: selectedTime = nil
                            }
                        }
                        .gesture(
                            DragGesture(minimumDistance: 4).onChanged { value in
                                guard let frame = proxy.plotFrame else { return }
                                let plot = geometry[frame]
                                let startX = min(max(value.startLocation.x - plot.minX, 0), plot.width)
                                let endX = min(max(value.location.x - plot.minX, 0), plot.width)
                                if let a: Double = proxy.value(atX: startX), let b: Double = proxy.value(atX: endX) {
                                    selectedTime = nil
                                    let lower = max(0, min(a, b))
                                    let upper = min(duration, max(a, b))
                                    if upper > lower { selectedRange = lower...upper }
                                }
                            }
                        )
                }
            }
            .frame(height: 238)
            .overlay {
                if samples.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "waveform.path").font(Theme.large)
                        Text("等待采样数据").font(Theme.small)
                    }.foregroundStyle(.secondary)
                }
            }
            if selectedRange != nil || selectedStatistics.missingSeconds > 0 || selectedStatistics.containsSharedChannel || metric.isCumulative || !isLive {
                HStack(spacing: 12) {
                    if let selectedRange {
                        Label(String(format: "选区 %.1f–%.1f s", selectedRange.lowerBound, selectedRange.upperBound),
                              systemImage: "selection.pin.in.out")
                    } else if !isLive {
                        Label("保留采样区间", systemImage: "clock.badge.checkmark")
                    }
                    if selectedStatistics.missingSeconds > 0 || !isLive {
                        Label(String(format: "缺测 %.1f s", selectedStatistics.missingSeconds)
                              + (selectedStatistics.containsSharedChannel ? " · 含 C3+A 共用通道" : "")
                              + (metric.isCumulative ? " · 从采样起点累计" : ""),
                              systemImage: selectedStatistics.missingSeconds > 0 ? "exclamationmark.triangle" : "checkmark.circle")
                    } else if selectedStatistics.containsSharedChannel || metric.isCumulative {
                        Text((selectedStatistics.containsSharedChannel ? "含 C3+A 共用通道" : "")
                             + (selectedStatistics.containsSharedChannel && metric.isCumulative ? " · " : "")
                             + (metric.isCumulative ? "从采样起点累计" : ""))
                    }
                    Spacer(minLength: 4)
                    if selectedRange != nil {
                        Button {
                            selectedRange = nil
                        } label: {
                            Label("清除选区", systemImage: "xmark.circle.fill")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
                .font(Theme.small.monospacedDigit()).foregroundStyle(.secondary)
            }
        }
        .accessibilityLabel("\(portName) \(metric.rawValue)采集曲线，\(samples.count) 个采样")
        .font(Theme.small)
        .onChange(of: selectedRange) { _, range in
            rangeStatistics = range.map { accumulator.statistics(in: $0) }
        }
    }
}

private struct ChargingTrace: Identifiable {
    let id: String
    let color: Color
    let points: [CaptureReportPoint]
    let origin: Double
    let duration: Double
    let shared: Bool

    init(_ record: CaptureResult, title: String, color: Color) {
        id = title
        self.color = color
        let report = CaptureReportPort.build(port: record.portIndex, selectedRecord: record, records: [record],
                                             window: record.startedAt...record.endedAt)
        shared = report.points.contains { $0.sample.isSharedChannel }
        let valid = report.points.filter { !$0.isBoundary && $0.sample.power >= 0 && $0.sample.sharedPassenger != true }
        points = Array(valid.drop { !$0.sample.live || $0.sample.power <= 0 })
        origin = points.first?.sample.t ?? 0
        duration = (points.last?.sample.t ?? 0) - origin
    }
}

private struct ChargingTotals {
    var energy = 0.0
    var active = 0.0
    var peak: Double?

    mutating func add(_ trace: ChargingTrace, index: Int, range: ClosedRange<Double>) {
        let start = trace.points[index - 1].sample, end = trace.points[index].sample
        let interval = (trace.origin + range.lowerBound)...(trace.origin + range.upperBound)
        guard let part = start.integral(to: end, in: interval, maximumGap: CaptureAccumulator.maximumSampleGap) else { return }
        energy += part.wh
        if end.live { active += part.seconds }
        if range.contains(start.t - trace.origin) { peak = max(peak ?? 0, start.power) }
        if range.contains(end.t - trace.origin) { peak = max(peak ?? 0, end.power) }
    }
}

struct CaptureComparisonChart: View {
    private let traces: [ChargingTrace]
    private let duration: Double
    private let axes: [PowerAxis]
    private let fullTotals: (seconds: Double, values: [ChargingTotals])
    @ViewState private var metric = CaptureReportMetric.power
    @ViewState private var selection: ClosedRange<Double>?

    init(_ first: CaptureResult, _ second: CaptureResult) {
        let a = ChargingTrace(first, title: "本次", color: .blue)
        let b = ChargingTrace(second, title: "对比", color: .orange)
        let traces = [a, b]
        let duration = min(a.duration, b.duration)
        self.traces = traces
        self.duration = duration
        axes = CaptureReportMetric.allCases.map { metric in
            let maximum = traces.reduce(0.0) { result, trace in
                trace.points.reduce(result) { value, point in
                    point.sample.t - trace.origin <= duration ? max(value, metric.value(point)) : value
                }
            }
            return metric.axis(maximum: maximum)
        }
        fullTotals = Self.totals(in: 0...duration, traces: traces)
    }

    // 按相对时间同时推进两组采样，只累计两侧均有连续读数的交集。
    private static func totals(in range: ClosedRange<Double>, traces: [ChargingTrace]) -> (seconds: Double, values: [ChargingTotals]) {
        let a = traces[0], b = traces[1]
        var i = 1, j = 1, seconds = 0.0
        var values = [ChargingTotals(), ChargingTotals()]
        while i < a.points.count && j < b.points.count {
            let x = a.points[i], y = b.points[j]
            let endA = x.sample.t - a.origin, endB = y.sample.t - b.origin
            let lower = max(range.lowerBound, a.points[i - 1].sample.t - a.origin, b.points[j - 1].sample.t - b.origin)
            let upper = min(range.upperBound, endA, endB)
            if lower < upper, a.points[i - 1].segment == x.segment, b.points[j - 1].segment == y.segment {
                seconds += upper - lower
                values[0].add(a, index: i, range: lower...upper)
                values[1].add(b, index: j, range: lower...upper)
            }
            if endA <= endB { i += 1 }
            if endB <= endA { j += 1 }
        }
        return (seconds, values)
    }

    var body: some View {
        let range = selection?.clamped(to: 0...duration) ?? 0...duration
        let result = selection == nil ? fullTotals : Self.totals(in: range, traces: traces)
        if duration > 0 {
            HStack {
                Text("首次带载为 0 秒 · 统计共同实测区间").foregroundStyle(.secondary)
                Spacer()
                CaptureMetricPicker(selection: $metric, metrics: [.power, .voltage, .current])
            }
            chart
            HStack {
                Text(String(format: "%.1f–%.1f s · 共同实测 %.1f s · 缺测 %.1f s", range.lowerBound, range.upperBound,
                            result.seconds, max(0, range.upperBound - range.lowerBound - result.seconds)))
                Spacer()
                if selection != nil { Button("清除选区") { selection = nil } }
            }.monospacedDigit()
            if result.seconds > 0 {
                ForEach(traces.indices, id: \.self) { index in
                    let item = result.values[index]
                    let average = item.active > 0 ? CaptureReportMetric.power.label(item.energy * 3600 / item.active) : "—"
                    HStack {
                        Text(traces[index].id).foregroundStyle(traces[index].color).fontWeight(.medium)
                        Spacer()
                        Text(captureEnergyText(item.energy) + String(format: " · 带载 %.1f s", item.active))
                        Text("· 带载平均 \(average) · 峰值 \(item.peak.map(CaptureReportMetric.power.label) ?? "—")")
                    }.monospacedDigit()
                }
            } else {
                Text("该时段没有共同实测区间").foregroundStyle(.secondary)
            }
        } else {
            let names = traces.filter { $0.duration <= 0 }.map(\.id).joined(separator: "、")
            Text("\(names)端口的带载起点或后续采样缺失，请选择其他端口或记录。")
        }
        let shared = traces.filter(\.shared).map(\.id).joined(separator: "、")
        if !shared.isEmpty {
            Text("\(shared)记录含 C3+A 共用计量，共用读数仅在代表端口统计。")
                .foregroundStyle(.secondary)
        }
    }

    private var chart: some View {
        let axis = axes[metric.index]
        return Chart {
            if let selection {
                RectangleMark(xStart: .value("选区开始", selection.lowerBound), xEnd: .value("选区结束", selection.upperBound),
                              yStart: .value("下界", 0), yEnd: .value("上界", axis.upper))
                    .foregroundStyle(Color.accentColor.opacity(0.08))
            }
            ForEach(traces) { trace in
                ForEach(trace.points.indices, id: \.self) { index in
                    let point = trace.points[index]
                    let seconds = point.sample.t - trace.origin
                    let value = metric.value(point)
                    if seconds <= duration && value >= 0 {
                        let isolated = (index == 0 || trace.points[index - 1].segment != point.segment)
                            && (index == trace.points.count - 1 || trace.points[index + 1].segment != point.segment
                                || trace.points[index + 1].sample.t - trace.origin > duration)
                        captureReading(time: seconds, value: value, metric: metric, series: trace.id + point.segment,
                                       color: trace.color, isolated: isolated, dash: trace.id == "本次" ? [] : [5, 3])
                    }
                }
            }
        }
        .chartXScale(domain: 0...duration, range: .plotDimension(startPadding: 6, endPadding: 6))
        .modifier(CaptureChartAxes(metric: metric, axis: axis, duration: duration, time: { $0 }))
        .chartXSelection(range: $selection)
        .frame(height: 210)
    }
}

struct CapturePortReportView: View {
    private let model: PanelModel
    let selectedRecord: CaptureResult
    private let retainedWindow: ClosedRange<Date>
    private let records: [CaptureResult]
    private let ports: [CaptureReportPort]
    private let plotIndices: [[[Int]]]
    private let zeroPortsByMetric: [Set<Int>]
    private let hasTruncatedSamples: Bool
    private let exportDirectory: URL?
    private let onPortNameChange: ((String) -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var labels: ArchivePortLabels
    @ViewState private var metric = CaptureReportMetric.power
    @ViewState private var visiblePorts: Set<Int>?
    @ViewState private var hoveredTime: Date?
    @ViewState private var selectedRange: ClosedRange<Date>?
    @ViewState private var sampleRecord: CaptureResult?
    @ViewState private var comparing = false
    @ViewState private var exportedPath: String?
    @ViewState private var exportError: String?

    init(selectedRecord: CaptureResult, records: [CaptureResult], model: PanelModel, exportDirectory: URL? = nil,
         onPortNameChange: ((String) -> Void)? = nil) {
        self.model = model
        self.selectedRecord = selectedRecord
        self.records = records
        self.exportDirectory = exportDirectory
        self.onPortNameChange = onPortNameChange
        _labels = ViewState(initialValue: Self.portLabels(model.devices, selectedRecord))
        let window = selectedRecord.startedAt...selectedRecord.endedAt
        var first = window.upperBound, last = window.lowerBound
        for record in records {
            for sample in record.stats.samples {
                let time = record.startedAt.addingTimeInterval(sample.t)
                first = min(first, time)
                last = max(last, time)
            }
        }
        first = max(window.lowerBound, first)
        last = min(window.upperBound, last)
        retainedWindow = first < last ? first...last : window
        let ports = (1...4).map { CaptureReportPort.build(port: $0, selectedRecord: selectedRecord, records: records, window: window) }
        self.ports = ports
        let plotIndices = CaptureReportMetric.allCases.map { metric in
            ports.map { port in
                port.points.indices.filter { index in
                    let point = port.points[index]
                    return point.sample.power >= 0 && metric.value(point) >= 0 && (!point.isBoundary || metric.isCumulative)
                }
            }
        }
        self.plotIndices = plotIndices
        zeroPortsByMetric = CaptureReportMetric.allCases.map { metric in
            Set(ports.compactMap { port in
                let indices = plotIndices[metric.index][port.port - 1]
                return !indices.isEmpty && indices.allSatisfy { metric.value(port.points[$0]) == 0 } ? port.port : nil
            })
        }
        hasTruncatedSamples = records.contains { !$0.stats.hasCompleteSamples }
    }

    private var availablePorts: [CaptureReportPort] {
        let filtered = ports.filter { record(for: $0.port) != nil || !plotIndices[metric.index][$0.port - 1].isEmpty }
        return filtered.isEmpty ? ports : filtered
    }

    private var shownPorts: [CaptureReportPort] {
        let available = availablePorts
        guard let visiblePorts else { return available }
        return available.filter { visiblePorts.contains($0.port) }
    }

    private func togglePort(_ port: Int?) {
        let all = Set(availablePorts.map(\.port))
        guard let port else {
            visiblePorts = nil
            return
        }
        var current = visiblePorts ?? all
        if !current.insert(port).inserted { current.remove(port) }
        visiblePorts = current == all ? nil : current
    }

    private func axis(for shown: [CaptureReportPort]) -> PowerAxis {
        let targets = shown.isEmpty ? availablePorts : shown
        return metric.axis(maximum: targets.reduce(0) { max($0, $1.maxima[metric.index]) })
    }

    private func record(for port: Int) -> CaptureResult? {
        records.first { $0.portIndex == port }
    }

    private static func portLabels(_ devices: [DeviceChoice], _ record: CaptureResult) -> ArchivePortLabels {
        ArchivePortLabels(PanelModel.archiveProfile(in: devices, address: record.deviceAddress))
    }

    private func portName(_ port: Int) -> String {
        record(for: port).map(labels.name) ?? PortData.portName(port)
    }

    private var reportActions: some View {
        HStack(spacing: 8) {
            Menu {
                ForEach(records.sorted { $0.portIndex < $1.portIndex }) { record in
                    Button(labels.name(record)) { sampleRecord = record }
                }
            } label: {
                Label("明细", systemImage: "tablecells")
            }
            .controlSize(.small)
            Button("导出", systemImage: "square.and.arrow.up", action: exportCSV)
                .buttonStyle(.bordered)
                .controlSize(.small)
                .help(records.count == 4 ? "导出四口 CSV" : "导出 CSV")
        }
        .fixedSize()
    }

    private func portControls(available: [CaptureReportPort], shown: [CaptureReportPort], zeroPorts: Set<Int>) -> some View {
        let shownIDs = Set(shown.map(\.port))
        let allVisible = shown.count == available.count
        let restore = Button {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) { togglePort(nil) }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.counterclockwise")
                Text("全部")
            }
            .padding(.horizontal, 8)
            .frame(height: 27)
            .foregroundStyle(Color.accentColor)
            .contentShape(Rectangle())
        }
        .help("显示全部端口曲线")
        .accessibilityLabel("显示全部端口曲线")

        return HStack(spacing: 4) {
            if !allVisible { restore }
            ForEach(available) { port in
                let enabled = shownIDs.contains(port.port)
                let color = Theme.portColors[port.port - 1]
                let name = portName(port.port)
                let isZero = zeroPorts.contains(port.port)
                Button {
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) { togglePort(port.port) }
                } label: {
                    HStack(spacing: 5) {
                        RealisticPortSocket(
                            portIndex: port.port,
                            active: enabled && !isZero,
                            color: color,
                            scale: 0.62
                        )
                        Text(name)
                            .foregroundStyle(enabled ? .primary : .secondary)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 8)
                    .frame(height: 27)
                    .background(enabled ? color.opacity(0.10) : Theme.card, in: RoundedRectangle(cornerRadius: 7))
                    .overlay(RoundedRectangle(cornerRadius: 7).strokeBorder(enabled ? color.opacity(0.30) : Theme.border))
                    .contentShape(Rectangle())
                }
                .help((enabled ? "隐藏 " : "显示 ") + name + " 曲线" + (isZero ? "（实测值均为 0）" : ""))
                .accessibilityLabel((enabled ? "隐藏 " : "显示 ") + name + " 曲线")
                .accessibilityAddTraits(enabled ? .isSelected : [])
            }
        }
        .font(.system(size: 12, weight: .medium))
        .buttonStyle(.plain)
        .fixedSize()
    }

    private func hoveredPoint(for port: CaptureReportPort, at time: Date, indices: [Int], tolerance: Double) -> CaptureReportPoint? {
        guard !indices.isEmpty,
              let idxPos = nearestSampleIndex(indices, to: time.timeIntervalSince1970,
                                              at: { port.points[$0].time.timeIntervalSince1970 },
                                              isOrdered: true) else { return nil }
        let point = port.points[indices[idxPos]]
        guard abs(point.time.timeIntervalSince(time)) <= tolerance else { return nil }
        return point
    }

    private func chart(shown: [CaptureReportPort], axis: PowerAxis, zeroPorts: Set<Int>) -> some View {
        let start = retainedWindow.lowerBound
        let duration = max(1, retainedWindow.upperBound.timeIntervalSince(start))
        let indices = plotIndices[metric.index]
        let tolerance = max(3.0, duration * 0.05)
        let hoveredPoints: [Int: CaptureReportPoint] = hoveredTime.map { target in
            Dictionary(uniqueKeysWithValues: shown.compactMap { port in
                hoveredPoint(for: port, at: target, indices: indices[port.port - 1], tolerance: tolerance).map { (port.port, $0) }
            })
        } ?? [:]
        let singleArea = shown.count == 1
        let hasAnyVisibleReading = shown.contains { !indices[$0.port - 1].isEmpty }

        return Chart {
            if let selectedRange {
                RectangleMark(xStart: .value("选区开始", selectedRange.lowerBound),
                              xEnd: .value("选区结束", selectedRange.upperBound),
                              yStart: .value("下界", 0), yEnd: .value("上界", axis.upper))
                    .foregroundStyle(Color.accentColor.opacity(0.07))
            }
            ForEach(shown) { port in
                let readings = indices[port.port - 1]
                let muted = zeroPorts.contains(port.port)
                let color = muted ? Color.secondary.opacity(0.45) : Theme.portColors[port.port - 1]
                ForEach(readings.indices, id: \.self) { index in
                    let point = port.points[readings[index]]
                    let isolated = (index == 0 || port.points[readings[index - 1]].segment != point.segment)
                        && (index == readings.count - 1 || port.points[readings[index + 1]].segment != point.segment)
                    captureReading(time: point.time, value: metric.value(point), metric: metric, series: point.segment,
                                   color: color, isolated: isolated, muted: muted, showArea: singleArea)
                }
            }
            if let hoveredTime, !shown.isEmpty, hasAnyVisibleReading {
                RuleMark(x: .value("时间", hoveredTime))
                    .foregroundStyle(.secondary.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
                    .zIndex(2)
                    .annotation(position: .top, spacing: 8, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(hoveredTime, format: .dateTime.hour().minute().second())
                                .foregroundStyle(.secondary)
                            ForEach(shown) { port in
                                let point = hoveredPoints[port.port]
                                let valueText = point.map {
                                    let val = metric.value($0)
                                    return val >= 0 ? (metric == .energy ? captureEnergyText(val) : metric.label(val)) : "缺测"
                                } ?? "—"
                                HStack(spacing: 6) {
                                    Circle().fill(Theme.portColors[port.port - 1]).frame(width: 6, height: 6)
                                    Text(portName(port.port))
                                    Spacer(minLength: 10)
                                    Text(valueText).fontWeight(.semibold)
                                }
                                .foregroundStyle(Theme.portColors[port.port - 1])
                            }
                        }
                        .font(Theme.small.monospacedDigit())
                        .padding(10)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
                    }
                ForEach(shown) { port in
                    if let point = hoveredPoints[port.port] {
                        let val = metric.value(point)
                        if val >= 0 {
                            PointMark(x: .value("时间", point.time), y: .value(metric.rawValue, val))
                                .foregroundStyle(Theme.portColors[port.port - 1])
                                .symbolSize(34)
                                .zIndex(2)
                        }
                    }
                }
            }
        }
        .chartXScale(domain: retainedWindow, range: .plotDimension(startPadding: 6, endPadding: 6))
        .modifier(CaptureChartAxes(metric: metric, axis: axis, duration: duration,
                                   time: { start.addingTimeInterval($0) }))
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.24), value: axis)
        .chartXSelection(range: $selectedRange)
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Color.clear.contentShape(Rectangle())
                    .onContinuousHover { phase in
                        switch phase {
                        case .active(let location):
                            if let frame = proxy.plotFrame, geometry[frame].contains(location),
                               let date: Date = proxy.value(atX: location.x - geometry[frame].minX) {
                                if hoveredTime != date { hoveredTime = date }
                            } else {
                                hoveredTime = nil
                            }
                        case .ended:
                            hoveredTime = nil
                        }
                    }
                    .gesture(
                        DragGesture(minimumDistance: 4).onChanged { value in
                            guard let frame = proxy.plotFrame else { return }
                            let plot = geometry[frame]
                            let startX = min(max(value.startLocation.x - plot.minX, 0), plot.width)
                            let endX = min(max(value.location.x - plot.minX, 0), plot.width)
                            if let a: Date = proxy.value(atX: startX), let b: Date = proxy.value(atX: endX) {
                                hoveredTime = nil
                                let lower = max(retainedWindow.lowerBound, min(a, b))
                                let upper = min(retainedWindow.upperBound, max(a, b))
                                if upper > lower { selectedRange = lower...upper }
                            }
                        }
                    )
            }
        }
        .frame(height: 300)
        .overlay {
            if shown.isEmpty {
                Label("曲线已隐藏，点按「全部」恢复", systemImage: "eye.slash")
                    .font(Theme.small).foregroundStyle(.secondary)
            } else if !hasAnyVisibleReading {
                VStack(spacing: 8) {
                    Image(systemName: "waveform.path").font(Theme.large)
                    Text("此时段没有可绘制样本").font(Theme.small)
                }.foregroundStyle(.secondary)
            }
        }
    }

    var body: some View {
        let zeroPorts = zeroPortsByMetric[metric.index]
        let available = availablePorts
        let shown = shownPorts
        let activeAxis = axis(for: shown)
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CaptureReportHeader(selectedRecord: selectedRecord, records: records, labels: labels) { comparing = true }
                VStack(alignment: .leading, spacing: 12) {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 10) {
                            CaptureMetricPicker(selection: $metric)
                            Spacer(minLength: 4)
                            portControls(available: available, shown: shown, zeroPorts: zeroPorts)
                            reportActions
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                CaptureMetricPicker(selection: $metric)
                                Spacer(minLength: 8)
                                reportActions
                            }
                            portControls(available: available, shown: shown, zeroPorts: zeroPorts)
                        }
                    }
                    if hasTruncatedSamples {
                        Label("曲线与选区统计仅使用已保留样本", systemImage: "info.circle")
                            .font(.system(size: 11)).foregroundStyle(.secondary)
                            .help("累计能量、电量、带载时长及峰值覆盖全程；图表与选区统计仅使用已保留样本")
                    }
                    if let exportedPath {
                        Label("已导出：\(URL(fileURLWithPath: exportedPath).lastPathComponent)", systemImage: "checkmark.circle.fill")
                            .font(Theme.small).foregroundStyle(Theme.ok).help(exportedPath)
                    }
                    if let exportError {
                        Label("导出失败：\(exportError)", systemImage: "exclamationmark.triangle.fill")
                            .font(Theme.small).foregroundStyle(Theme.bad)
                    }
                    chart(shown: shown, axis: activeAxis, zeroPorts: zeroPorts)
                }
                .padding(16)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))

                CaptureReportStatistics(selectedRecord: selectedRecord, records: records, ports: ports,
                                        labels: labels, selectedRange: $selectedRange)
            }
            .padding(24)
        }
        .onReceive(model.$devices.map { Self.portLabels($0, selectedRecord) }.removeDuplicates()) { updated in
            labels = updated
            onPortNameChange?(updated.name(selectedRecord))
        }
        .onChange(of: metric) { _, _ in
            selectedRange = nil
            hoveredTime = nil
        }
        .sheet(item: $sampleRecord) { record in
            CaptureResultView(result: record, portName: labels.name(record))
                .frame(minWidth: 620, minHeight: 540)
        }
        .sheet(isPresented: $comparing) {
            CaptureComparisonSheet(model: model, records: records, selected: selectedRecord)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .font(Theme.small)
    }

    private func exportCSV() {
        do {
            var lines = ["端口,时间(s),电压(V),电流(A),功率(W),带载"]
            for record in records.sorted(by: { $0.portIndex < $1.portIndex }) {
                let port = record.portName
                lines += record.csvText().components(separatedBy: "\r\n").dropFirst()
                    .filter { !$0.isEmpty }.map { "\(port),\($0)" }
            }
            var data = Data([0xEF, 0xBB, 0xBF])
            data.append(Data((lines.joined(separator: "\r\n") + "\r\n").utf8))
            let name = selectedRecord.defaultFileName.replacingOccurrences(of: ".csv", with: "-four-port.csv")
            let url: URL
            if let exportDirectory {
                try FileManager.default.createDirectory(at: exportDirectory, withIntermediateDirectories: true)
                url = exportDirectory.appendingPathComponent(name)
            } else {
                let panel = NSSavePanel()
                panel.title = "导出四口采样读数"
                panel.message = "导出本次报告中四口当前保留的采样"
                panel.nameFieldStringValue = name
                panel.allowedContentTypes = [.commaSeparatedText]
                panel.canCreateDirectories = true
                guard panel.runModal() == .OK, let selectedURL = panel.url else { return }
                url = selectedURL
            }
            try data.write(to: url, options: .atomic)
            exportedPath = url.path
            exportError = nil
        } catch {
            exportedPath = nil
            exportError = error.localizedDescription
        }
    }
}
