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
                                                       dash: [CGFloat] = []) -> some ChartContent {
    if isolated {
        PointMark(x: .value("时间", time), y: .value(metric.rawValue, value))
            .foregroundStyle(color).symbolSize(muted ? 8 : 14).zIndex(muted ? 0 : 1)
    } else {
        LineMark(x: .value("时间", time), y: .value(metric.rawValue, value), series: .value("连续采样", series))
            .foregroundStyle(color)
            .lineStyle(StrokeStyle(lineWidth: muted ? 1 : 1.7, lineCap: .round, lineJoin: .round, dash: dash))
            .interpolationMethod(metric.isCumulative ? .linear : .stepEnd)
            .zIndex(muted ? 0 : 1)
    }
}

@MainActor
private func captureMetricPicker(_ selection: Binding<CaptureReportMetric>,
                                 metrics: [CaptureReportMetric] = CaptureReportMetric.allCases) -> some View {
    Picker("指标", selection: selection) {
        ForEach(metrics, id: \.self) { Text($0.rawValue).tag($0) }
    }.labelsHidden().pickerStyle(.segmented).fixedSize()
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

    init(accumulator: CaptureAccumulator, port: Int, portName: String? = nil) {
        self.accumulator = accumulator
        let samples = accumulator.samples
        self.samples = samples
        self.port = port
        self.portName = portName ?? PortData.portName(port + 1)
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
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 7) {
                        Circle().fill(color).frame(width: 7, height: 7)
                        Text(portName + " · 采集曲线").font(Theme.medium.weight(.semibold))
                    }
                    let coverage = accumulator.hasCompleteSamples ? "\(samples.count) 个采样"
                        : "保留前 \(samples.count)/\(accumulator.sampleCount) 个采样"
                    Text(coverage + (gaps.isEmpty ? "" : " · 灰带为缺测"))
                        .font(Theme.small).foregroundStyle(.secondary)
                }
                Spacer()
            }
            captureMetricPicker($metric)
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
                        captureReading(time: sample.t, value: value, metric: metric, series: segment, color: color, isolated: isolated)
                    }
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
            .chartXSelection(range: $selectedRange)
            .chartOverlay { proxy in
                GeometryReader { geometry in
                    Color.clear.contentShape(Rectangle()).onContinuousHover { phase in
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
                }
            }
            .frame(height: 238)
            .overlay {
                if samples.isEmpty {
                    Text("等待采样数据").font(Theme.small).foregroundStyle(.secondary)
                }
            }
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text(selectedRange.map { String(format: "选区 %.1f–%.1f s", $0.lowerBound, $0.upperBound) } ?? "保留采样区间")
                    Spacer(minLength: 4)
                    if selectedRange != nil {
                        Button("清除选区") { selectedRange = nil }.buttonStyle(.plain).foregroundStyle(color)
                    }
                }
                Text(String(format: "缺测 %.1f s", selectedStatistics.missingSeconds)
                     + (selectedStatistics.containsSharedChannel ? " · 含 C3+A 共用通道" : "")
                     + (metric.isCumulative ? " · 从采样起点累计" : ""))
            }
            .font(Theme.small.monospacedDigit()).foregroundStyle(.secondary)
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
                captureMetricPicker($metric, metrics: [.power, .voltage, .current])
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
    @ViewState private var labels: ArchivePortLabels
    @ViewState private var metric = CaptureReportMetric.power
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

    private var axis: PowerAxis {
        metric.axis(maximum: ports.reduce(0) { max($0, $1.maxima[metric.index]) })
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
        HStack {
            Menu("采样明细") {
                ForEach(records.sorted { $0.portIndex < $1.portIndex }) { record in
                    Button(labels.name(record)) { sampleRecord = record }
                }
            }
            Button(records.count == 4 ? "导出四口 CSV" : "导出 CSV", systemImage: "square.and.arrow.up", action: exportCSV)
        }.fixedSize()
    }

    private func chart(zeroPorts: Set<Int>) -> some View {
        let axis = self.axis
        let start = retainedWindow.lowerBound
        let indices = plotIndices[metric.index]
        return Chart {
            if let selectedRange {
                RectangleMark(xStart: .value("选区开始", selectedRange.lowerBound),
                              xEnd: .value("选区结束", selectedRange.upperBound),
                              yStart: .value("下界", 0), yEnd: .value("上界", axis.upper))
                    .foregroundStyle(Color.accentColor.opacity(0.07))
            }
            ForEach(ports) { port in
                let readings = indices[port.port - 1]
                let muted = zeroPorts.contains(port.port)
                let color = muted ? Color.secondary.opacity(0.45) : Theme.portColors[port.port - 1]
                ForEach(readings.indices, id: \.self) { index in
                    let point = port.points[readings[index]]
                    let isolated = (index == 0 || port.points[readings[index - 1]].segment != point.segment)
                        && (index == readings.count - 1 || port.points[readings[index + 1]].segment != point.segment)
                    captureReading(time: point.time, value: metric.value(point), metric: metric, series: point.segment,
                                   color: color, isolated: isolated, muted: muted)
                }
            }
        }
        .chartXScale(domain: retainedWindow, range: .plotDimension(startPadding: 6, endPadding: 6))
        .modifier(CaptureChartAxes(metric: metric, axis: axis, duration: retainedWindow.upperBound.timeIntervalSince(start),
                                   time: { start.addingTimeInterval($0) }))
        .chartXSelection(range: $selectedRange)
        .frame(height: 300)
        .overlay {
            if indices.allSatisfy(\.isEmpty) {
                Text("此时段没有可绘制样本").font(Theme.small).foregroundStyle(.secondary)
            }
        }
    }

    var body: some View {
        let zeroPorts = zeroPortsByMetric[metric.index]
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                CaptureReportHeader(selectedRecord: selectedRecord, records: records, labels: labels) { comparing = true }
                ViewThatFits(in: .horizontal) {
                    HStack {
                        captureMetricPicker($metric)
                        Spacer(minLength: 12)
                        reportActions
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        captureMetricPicker($metric)
                        reportActions
                    }
                }
                HStack(spacing: 14) {
                    ForEach(ports) { port in
                        HStack(spacing: 5) {
                            Circle().fill(Theme.portColors[port.port - 1]).frame(width: 7, height: 7)
                            Text(portName(port.port)).font(Theme.small).lineLimit(1).help(portName(port.port))
                            if zeroPorts.contains(port.port) {
                                Text("0 \(metric.unit)").font(Theme.small.monospacedDigit()).foregroundStyle(.secondary).fixedSize()
                                    .help("该端口已保留的实测值均为零")
                            }
                        }
                    }
                }
                if hasTruncatedSamples {
                    Text("累计能量、电量、带载时长及峰值覆盖全程；图表与选区统计仅使用已保留样本")
                        .font(Theme.small).foregroundStyle(.secondary)
                }
                if let exportedPath {
                    Label(URL(fileURLWithPath: exportedPath).lastPathComponent, systemImage: "checkmark.circle")
                        .font(Theme.small).foregroundStyle(.secondary).help(exportedPath)
                }
                if let exportError {
                    Label("导出失败：\(exportError)", systemImage: "exclamationmark.triangle")
                        .font(Theme.small).foregroundStyle(Theme.bad)
                }
                chart(zeroPorts: zeroPorts)
                CaptureReportStatistics(selectedRecord: selectedRecord, records: records, ports: ports,
                                        labels: labels, selectedRange: $selectedRange)
            }
            .padding(24)
        }
        .onReceive(model.$devices.map { Self.portLabels($0, selectedRecord) }.removeDuplicates()) { updated in
            labels = updated
            onPortNameChange?(updated.name(selectedRecord))
        }
        .onChange(of: metric) { _, _ in selectedRange = nil }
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
