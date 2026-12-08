import AppKit
import SwiftUI
import Charts
import UniformTypeIdentifiers
import CuktechCore

private enum CaptureMetric: String, CaseIterable {
    case power = "功率", voltage = "电压", current = "电流", energy = "Wh", charge = "mAh"
    var unit: String {
        switch self { case .power: "W"; case .voltage: "V"; case .current: "A"; case .energy: "Wh"; case .charge: "mAh" }
    }
    func value(_ sample: CaptureSample) -> Double {
        switch self {
        case .power: sample.power; case .voltage: sample.voltage; case .current: sample.current
        case .energy, .charge: -1
        }
    }
    var digits: Int { self == .current || self == .charge ? 3 : 2 }
    var index: Int { switch self { case .power: 0; case .voltage: 1; case .current: 2; case .energy: 3; case .charge: 4 } }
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
    @ViewState private var metric = CaptureMetric.power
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

    init(accumulator: CaptureAccumulator, port: Int) {
        self.accumulator = accumulator
        let samples = accumulator.samples
        self.samples = samples
        self.port = port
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
                if sample.t - previousTime > CaptureAccumulator.maximumSampleGap {
                    segment += 1
                    missing.append(TraceGap(start: previousTime, end: sample.t))
                }
            }
            if !cumulative[index].hasMeasuredInterval { segment += 1 }
            segments.append(segment)
            if sample.sharedPassenger != true {
                maxima[0] = max(maxima[0], sample.power)
                maxima[1] = max(maxima[1], sample.voltage)
                maxima[2] = max(maxima[2], sample.current)
            }
            if cumulative[index].hasMeasuredInterval {
                maxima[3] = max(maxima[3], cumulative[index].outputEnergyWh)
                maxima[4] = max(maxima[4], cumulative[index].outputChargeMAh)
            }
        }
        self.segments = segments
        gaps = missing
        axes = maxima.map { PowerAxis(maximum: $0) }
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
        if samples[index].sharedPassenger == true { return -1 }
        return metric == .energy ? cumulative[index].outputEnergyWh : metric == .charge ? cumulative[index].outputChargeMAh : metric.value(samples[index])
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 7) {
                        Circle().fill(color).frame(width: 7, height: 7)
                        Text(PortData.portName(port + 1) + " · 采集曲线").font(Theme.medium.weight(.semibold))
                    }
                    let coverage = accumulator.sampleCount == 0 ? "尚无采样" : accumulator.hasCompleteSamples
                        ? "完整采样记录" : "保留前 \(samples.count)/\(accumulator.sampleCount) 个采样，统计覆盖全程"
                    Text(coverage + " · 含空载零值" + (gaps.isEmpty ? "" : " · 灰带为缺测"))
                        .font(Theme.small).foregroundStyle(.secondary)
                }
                Spacer()
            }
            HStack(spacing: 4) {
                ForEach(CaptureMetric.allCases, id: \.self) { item in
                    Button { metric = item } label: {
                        Text(item.rawValue).font(Theme.small.weight(.medium))
                            .padding(.horizontal, 10).padding(.vertical, 6)
                            .background(metric == item ? color.opacity(0.1) : .clear, in: Capsule())
                            .overlay(Capsule().stroke(metric == item ? color.opacity(0.25) : .clear, lineWidth: 1))
                    }.buttonStyle(.plain)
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
                    if value >= 0 && ((metric != .energy && metric != .charge) || cumulative[index].hasMeasuredInterval) {
                    AreaMark(x: .value("时间", sample.t), y: .value(metric.rawValue, value),
                             series: .value("连续采样", segments[index]))
                        .foregroundStyle(LinearGradient(colors: [color.opacity(0.19), color.opacity(0.015)],
                                                        startPoint: .top, endPoint: .bottom))
                        .interpolationMethod(.monotone)
                    LineMark(x: .value("时间", sample.t), y: .value(metric.rawValue, value),
                             series: .value("连续采样", segments[index]))
                        .foregroundStyle(color)
                        .lineStyle(StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                        .interpolationMethod(.monotone)
                    }
                }
                if let index = selectedIndex {
                    let sample = samples[index]
                    let value = value(at: index)
                    RuleMark(x: .value("时间", sample.t))
                        .foregroundStyle(.secondary.opacity(0.35))
                        .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        .annotation(position: .top, spacing: 8, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(String(format: "%.1f s", sample.t))
                                    Spacer(minLength: 12)
                                    Text(sample.isSharedChannel ? "C3+A 共用计量" : sample.live ? "输出" : "空载")
                                        .foregroundStyle(.secondary)
                                }
                                Text(String(format: "%.2f V  ·  %.3f A", sample.voltage, sample.current))
                                if !sample.isSharedChannel {
                                    Text(String(format: "%.*f %@", metric.digits, value, metric.unit))
                                        .foregroundStyle(color).fontWeight(.semibold)
                                }
                            }
                            .font(Theme.small.monospacedDigit()).padding(10)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
                        }
                    if value >= 0 {
                        PointMark(x: .value("时间", sample.t), y: .value(metric.rawValue, value))
                            .foregroundStyle(color).symbolSize(38)
                    }
                }
            }
            .chartXScale(domain: 0...max(1, maximumSampleTime), range: .plotDimension(startPadding: 4, endPadding: 5))
            .chartYScale(domain: 0...upperBound, range: .plotDimension(startPadding: 4, endPadding: 8))
            .chartPlotStyle { $0.clipped() }
            .chartXSelection(range: $selectedRange)
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { value in
                    AxisValueLabel {
                        if let seconds = value.as(Double.self) {
                            Text(String(format: "%d:%02d", Int(seconds) / 60, Int(seconds) % 60))
                                .font(Theme.small.monospacedDigit())
                                .fixedSize()
                        }
                    }
                }
            }
            .chartXAxisLabel(alignment: .trailing) {
                Text("采集时间 · 分:秒").font(Theme.small)
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: axes[metric.index].ticks) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                        .foregroundStyle(.primary.opacity(0.09))
                    AxisValueLabel {
                        if let number = value.as(Double.self) {
                            Text(number.formatted(.number.precision(.fractionLength(0...2))) + " " + metric.unit)
                                .font(Theme.small.monospacedDigit())
                        }
                    }
                }
            }
            .chartLegend(.hidden)
            .frame(height: 238)
            .padding(.top, 4)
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
                     + ((metric == .energy || metric == .charge) ? " · 曲线从采样起点累计" : ""))
            }
            .font(Theme.small.monospacedDigit()).foregroundStyle(.secondary)
            .overlay {
                if samples.isEmpty {
                    Text("等待采样数据").font(Theme.small).foregroundStyle(.secondary)
                }
            }
        .accessibilityLabel("\(PortData.portName(port + 1)) \(metric.rawValue)采集曲线，\(samples.count) 个采样")
        .font(Theme.small)
            HStack {
                if let index = selectedIndex {
                    let sample = samples[index]
                    Text(String(format: "%.1f s", sample.t))
                    Text(sample.isSharedChannel ? "C3+A 共用计量"
                         : sample.power >= 0 ? String(format: "%.*f %@", metric.digits, value(at: index), metric.unit)
                         : "缺测")
                        .foregroundStyle(color).fontWeight(.semibold)
                    Spacer()
                    if !sample.isSharedChannel {
                        Label(sample.live ? "输出" : "空载", systemImage: sample.live ? "bolt.fill" : "minus")
                    }
                } else {
                    Text("移动指针查看精确读数")
                    Spacer()
                    Label("\(samples.count) 个采样", systemImage: "waveform.path")
                }
            }.font(Theme.small.monospacedDigit()).foregroundStyle(.secondary)
        }
        .onChange(of: selectedRange) { _, range in
            rangeStatistics = range.map { accumulator.statistics(in: $0) }
        }
    }
}

struct CapturePortReportView: View {
    let selectedRecord: CaptureResult
    let window: ClosedRange<Date>
    private let retainedWindow: ClosedRange<Date>
    private let records: [CaptureResult]
    private let ports: [CaptureReportPort]
    private let hasTruncatedSamples: Bool
    private let exportDirectory: URL?
    @ViewState private var metric = CaptureReportMetric.power
    @ViewState private var selectedRange: ClosedRange<Date>?
    @ViewState private var sampleRecord: CaptureResult?
    @ViewState private var exportedPath: String?
    @ViewState private var exportError: String?

    init(selectedRecord: CaptureResult, records: [CaptureResult], exportDirectory: URL? = nil) {
        self.selectedRecord = selectedRecord
        self.records = records
        self.exportDirectory = exportDirectory
        let window = selectedRecord.startedAt...selectedRecord.endedAt
        self.window = window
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
        ports = (1...4).map { CaptureReportPort.build(port: $0, selectedRecord: selectedRecord, records: records, window: window) }
        hasTruncatedSamples = records.contains { !$0.stats.hasCompleteSamples }
    }

    private var reportRange: ClosedRange<Date> {
        guard let selectedRange else { return window }
        return max(window.lowerBound, selectedRange.lowerBound)...min(window.upperBound, selectedRange.upperBound)
    }

    private var axis: PowerAxis {
        PowerAxis(maximum: ports.reduce(0) { max($0, $1.maxima[metric.index]) })
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("四口历史报告").font(Theme.large.weight(.semibold))
                    Text(selectedRecord.deviceLabel).font(Theme.small).foregroundStyle(.secondary)
                    Text(CaptureArchiveEntry(records: [selectedRecord]).periodText)
                        .font(Theme.small.monospacedDigit()).foregroundStyle(.secondary)
                }
                HStack(spacing: 4) {
                    ForEach(CaptureReportMetric.allCases, id: \.self) { item in
                        Button { metric = item } label: {
                            Text(item.rawValue).font(Theme.small.weight(.medium))
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(metric == item ? Color.accentColor.opacity(0.1) : .clear, in: Capsule())
                                .overlay(Capsule().stroke(metric == item ? Color.accentColor.opacity(0.25) : .clear, lineWidth: 1))
                        }.buttonStyle(.plain)
                    }
                }
                HStack(spacing: 14) {
                    ForEach(ports) { port in
                        HStack(spacing: 5) {
                            Circle().fill(Theme.portColors[port.port - 1]).frame(width: 7, height: 7)
                            Text(PortData.portName(port.port)).font(Theme.small)
                        }
                    }
                }
                HStack {
                    Menu("采样明细") {
                        ForEach(records.sorted { $0.portIndex < $1.portIndex }) { record in
                            Button(PortData.portName(record.portIndex)) { sampleRecord = record }
                        }
                    }
                    Spacer()
                    Button("导出四口 CSV", systemImage: "square.and.arrow.up", action: exportCSV)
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
                Chart {
                    ForEach(ports) { port in
                        ForEach(port.points) { point in
                            let value = metric.value(point)
                            if value >= 0 && (!point.isBoundary || metric == .energy || metric == .charge) {
                                AreaMark(x: .value("时间", point.time), y: .value(metric.rawValue, value),
                                         series: .value("连续采样", point.segment))
                                    .foregroundStyle(LinearGradient(colors: [Theme.portColors[port.port - 1].opacity(0.18), .clear],
                                                                    startPoint: .top, endPoint: .bottom))
                                    .interpolationMethod(.monotone)
                                LineMark(x: .value("时间", point.time), y: .value(metric.rawValue, value),
                                         series: .value("连续采样", point.segment))
                                    .foregroundStyle(Theme.portColors[port.port - 1])
                                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                                    .interpolationMethod(.monotone)
                            }
                        }
                    }
                    if let selectedRange {
                        RectangleMark(xStart: .value("选区开始", selectedRange.lowerBound),
                                      xEnd: .value("选区结束", selectedRange.upperBound),
                                      yStart: .value("下界", 0), yEnd: .value("上界", axis.upper))
                            .foregroundStyle(Color.accentColor.opacity(0.07))
                    }
                }
                .chartXScale(domain: retainedWindow)
                .chartYScale(domain: 0...axis.upper)
                .chartXSelection(range: $selectedRange)
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 5)) { value in
                        AxisValueLabel {
                            if let date = value.as(Date.self) {
                                let format: Date.FormatStyle = retainedWindow.upperBound.timeIntervalSince(retainedWindow.lowerBound) < 300
                                    ? .dateTime.hour().minute().second() : .dateTime.hour().minute()
                                Text(date.formatted(format)).font(Theme.small.monospacedDigit())
                            }
                        }
                    }
                }
                .chartXAxisLabel(alignment: .trailing) {
                    Text("采样时间").font(Theme.small)
                }
                .chartYAxis {
                    AxisMarks(position: .leading, values: axis.ticks) { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                            .foregroundStyle(.primary.opacity(0.09))
                        AxisValueLabel {
                            if let number = value.as(Double.self) {
                                Text(number.formatted(.number.precision(.fractionLength(0...2))) + " " + metric.unit)
                                    .font(Theme.small.monospacedDigit())
                            }
                        }
                    }
                }
                .chartLegend(.hidden)
                .chartPlotStyle { $0.clipped() }
                .frame(height: 300)
                .overlay {
                    if !ports.contains(where: { !$0.points.isEmpty }) {
                        Text("此时段没有可绘制样本").font(Theme.small).foregroundStyle(.secondary)
                    }
                }
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(selectedRange == nil ? "时段统计" : "选中时段统计")
                            .font(Theme.medium.weight(.semibold))
                        Spacer()
                        if selectedRange != nil {
                            Button("清除选区") { selectedRange = nil }.buttonStyle(.plain)
                        }
                    }
                    ForEach(ports) { port in
                        let totals = port.totals(in: reportRange)
                        HStack(alignment: .firstTextBaseline) {
                            HStack(spacing: 6) {
                                Circle().fill(Theme.portColors[port.port - 1]).frame(width: 7, height: 7)
                                Text(PortData.portName(port.port)).fontWeight(.medium)
                            }
                            Spacer()
                            if totals.sampleCount > 0 || totals.retainedObservedSeconds > 0 || totals.unretainedSampleSeconds > 0 {
                                VStack(alignment: .trailing, spacing: 2) {
                                    if totals.sampleCount > 0 || totals.retainedObservedSeconds > 0 {
                                        Text(String(format: "%.3f Wh · %.1f mAh", totals.energyWh, totals.chargeMAh))
                                        Text(String(format: "峰值 %.1f W · 带载 %.0f s", totals.peakPower, totals.effectiveSeconds))
                                            .foregroundStyle(.secondary)
                                    } else {
                                        Text("此时段样本未保留，统计未知")
                                            .foregroundStyle(.secondary)
                                    }
                                    if totals.unretainedSampleSeconds > 0 {
                                        Text(String(format: "未保留样本区间 %.0f s", totals.unretainedSampleSeconds))
                                            .foregroundStyle(.secondary)
                                    }
                                    if totals.retainedObservedSeconds > 0 {
                                        Text(String(format: "保留样本观测 %.0f s", totals.retainedObservedSeconds))
                                            .foregroundStyle(.secondary)
                                    }
                                    if totals.containsSharedChannel {
                                        Text("C3+A 共用计量，不拆分为单口")
                                            .foregroundStyle(.secondary)
                                    }
                                }.font(Theme.small.monospacedDigit())
                            } else if totals.containsSharedChannel {
                                Text("C3+A 共用计量，不拆分为单口")
                                    .font(Theme.small).foregroundStyle(.secondary)
                            } else {
                                Text("无历史读数").font(Theme.small).foregroundStyle(.secondary)
                            }
                        }
                    }
                    if let selectedRange {
                        Text("选区 \(selectedRange.lowerBound.formatted(.dateTime.hour().minute().second())) – \(selectedRange.upperBound.formatted(.dateTime.hour().minute().second()))")
                            .font(Theme.small).foregroundStyle(.secondary)
                    }
                }
            }
            .padding(24)
        }
        .onChange(of: metric) { _, _ in selectedRange = nil }
        .sheet(item: $sampleRecord) { record in
            CaptureResultView(result: record).frame(minWidth: 620, minHeight: 540)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .font(Theme.small)
    }

    private func exportCSV() {
        do {
            var lines = ["端口,时间(s),电压(V),电流(A),功率(W),带载"]
            for record in records.sorted(by: { $0.portIndex < $1.portIndex }) {
                let port = PortData.portName(record.portIndex)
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
