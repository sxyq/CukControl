import SwiftUI
import Charts
import CuktechCore

struct ChartReading: Identifiable {
    let port: Int
    let time: Double
    let value: Double
    let segment: Int
    var id: String { "\(port)-\(time)" }
}

private enum LiveMetric: String, CaseIterable {
    case power = "功率", voltage = "电压", current = "电流", energy = "Wh", charge = "mAh"
    var unit: String { switch self { case .power: "W"; case .voltage: "V"; case .current: "A"; case .energy: "Wh"; case .charge: "mAh" } }
}

/// 悬停只寻找最近的真实采样，不重新扫描全部曲线。
func nearestSampleIndex<T>(_ samples: [T], to time: Double, at: (T) -> Double) -> Int? {
    guard !samples.isEmpty else { return nil }
    var low = 0, high = samples.count
    while low < high {
        let middle = (low + high) / 2
        if at(samples[middle]) < time { low = middle + 1 } else { high = middle }
    }
    if low == 0 { return 0 }
    if low == samples.count { return low - 1 }
    return abs(at(samples[low]) - time) < abs(at(samples[low - 1]) - time) ? low : low - 1
}

struct PowerAxis {
    let upper: Double
    let ticks: [Double]
    init(maximum: Double) {
        let raw = max(0.1, maximum * 1.12) / 3
        let magnitude = pow(10.0, floor(log10(raw)))
        let step = [1.0, 2, 2.5, 5, 10].first { $0 * magnitude >= raw }! * magnitude
        upper = ceil(max(0.1, maximum * 1.12) / step) * step
        ticks = stride(from: 0.0, through: upper + step * 0.01, by: step).map { $0 }
    }
}

struct PowerChartView: View {
    @ObservedObject private var model: PanelModel
    let compact: Bool
    let focusedPort: Int?
    let onSelectPort: (Int?) -> Void
    private let points: [PowerPoint]
    private let dataByMetric: [LiveMetric: [[ChartReading]]]
    private let maximaByMetric: [LiveMetric: [Double]]
    private let availablePorts: [Int]
    private let hasSharedHistory: Bool
    private let portNames: [String]
    private let seconds: Int
    private let connected: Bool
    private let now: Double
    private let wallClockOffset: Double
    private var shownPorts: [Int] {
        let initial = focusedPort.map { $0 >= 3 && hasSharedHistory ? [2, 3] : [$0 - 1] } ?? availablePorts
        let selected = visiblePorts ?? Set(initial)
        return availablePorts.filter { selected.contains($0) }
    }
    private var tracks: [[ChartReading]] { dataByMetric[metric]! }
    private var hasReadings: Bool { shownPorts.contains { !tracks[$0].isEmpty } }
    private var axis: PowerAxis {
        PowerAxis(maximum: shownPorts.reduce(0) { max($0, maximaByMetric[metric]![$1]) })
    }
    @ViewState private var selectedTime: Double?
    @ViewState private var metric = LiveMetric.power
    @ViewState private var selectedRange: ClosedRange<Double>?
    @ViewState private var visiblePorts: Set<Int>?

    init(model: PanelModel, compact: Bool = false, focusedPort: Int? = nil,
         onSelectPort: @escaping (Int?) -> Void = { _ in }) {
        _model = ObservedObject(wrappedValue: model)
        self.compact = compact
        self.focusedPort = focusedPort
        self.onSelectPort = onSelectPort
        let seconds = model.chartSeconds
        self.seconds = seconds
        connected = model.snapshot.connected
        let now = PowerHistory.now
        self.now = now
        wallClockOffset = Date().timeIntervalSince1970 - now
        let points = model.chartPoints(Double(model.chartSeconds))
        self.points = points
        hasSharedHistory = points.contains { $0.mergedOwner != nil }
        let ports = Array(0..<4)
        availablePorts = ports
        portNames = (1...4).map { PortData.portName($0) }
        let windowStart = now - Double(seconds)
        var all: [LiveMetric: [[ChartReading]]] = [:]
        var maxima: [LiveMetric: [Double]] = [:]
        for metric in LiveMetric.allCases {
            all[metric] = Array(repeating: [], count: 4)
            maxima[metric] = Array(repeating: 0, count: 4)
        }
        for port in ports {
            var data = Array(repeating: [ChartReading](), count: LiveMetric.allCases.count)
            var peaks = Array(repeating: 0.0, count: data.count)
            var segments = [0, 0, 0]
            // W/V/A 共用相邻采样判断，各指标仍独立处理负值断点。
            for (index, point) in points.enumerated() {
                let startsSegment = index > 0 && !point.hasMeasuredInterval(at: port, since: points[index - 1])
                let sample = point.sample(at: port)
                let time = sample?.t ?? point.t
                for metric in 0..<3 {
                    if startsSegment { segments[metric] += 1 }
                    let value = metric == 0 ? point.at(port) : metric == 1 ? sample?.voltage ?? -1 : sample?.current ?? -1
                    guard value >= 0 else { segments[metric] += 1; continue }
                    data[metric].append(ChartReading(port: port, time: time, value: value, segment: segments[metric]))
                    peaks[metric] = max(peaks[metric], value)
                }
            }
            let cumulative = model.chartCumulative(port)
            let start = cumulative.first?.t ?? windowStart
            let baseline = model.chartStatistics(port: port, in: start...max(start, windowStart), seconds: Double(seconds))
            var segment = 0
            for point in cumulative {
                guard point.t >= windowStart, point.t <= now else { continue }
                guard point.hasMeasuredInterval else { segment += 1; continue }
                for metric in 3..<5 {
                    let value = metric == 3
                        ? max(0, point.outputEnergyWh - baseline.outputEnergyWh)
                        : max(0, point.outputChargeMAh - baseline.outputChargeMAh)
                    data[metric].append(ChartReading(port: port, time: point.t, value: value, segment: segment))
                    peaks[metric] = max(peaks[metric], value)
                }
            }
            for (index, metric) in LiveMetric.allCases.enumerated() {
                all[metric]![port] = data[index]
                maxima[metric]![port] = peaks[index]
            }
        }
        dataByMetric = all
        maximaByMetric = maxima
    }

    private var selected: PowerPoint? {
        selectedTime.flatMap { time in nearestSampleIndex(points, to: time, at: { $0.t }).map { points[$0] } }
    }

    private func selectedReading(port: Int) -> ChartReading? {
        guard let selected, selected.at(port) >= 0 else { return nil }
        let measuredTime = selected.sample(at: port)?.t ?? selected.t
        guard let index = nearestSampleIndex(tracks[port], to: measuredTime, at: { $0.time }) else { return nil }
        let reading = tracks[port][index]
        return reading.time == measuredTime ? reading : nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !compact {
                ScrollView(.horizontal) {
                    HStack(spacing: 4) {
                        ForEach(LiveMetric.allCases, id: \.self) { item in metricButton(item) }
                    }
                }.scrollIndicators(.hidden)
                HStack(spacing: 4) {
                    legendButton("全部", port: nil, color: .secondary)
                    ForEach(availablePorts, id: \.self) { port in
                        legendButton(portNames[port], port: port + 1, color: Theme.portColors[port])
                    }
                }
            }
            plot
            if !compact, selectedRange != nil {
                Button("清除选区") { selectedRange = nil }.buttonStyle(.plain)
            }
        }
        .onChange(of: focusedPort) { _, _ in visiblePorts = nil }
        .onChange(of: seconds) { _, _ in selectedRange = nil; selectedTime = nil }
    }

    private func metricButton(_ item: LiveMetric) -> some View {
        Button { metric = item; selectedRange = nil } label: {
            Text(item.rawValue).font(Theme.small.weight(.medium))
                .padding(.horizontal, 9).padding(.vertical, 6)
                .background(metric == item ? Color.accentColor.opacity(0.10) : .clear, in: Capsule())
                .overlay(Capsule().stroke(metric == item ? Color.accentColor.opacity(0.25) : .clear, lineWidth: 1))
        }.buttonStyle(.plain)
    }

    private func legendButton(_ title: String, port: Int?, color: Color) -> some View {
        let enabled = port.map { shownPorts.contains($0 - 1) } ?? (shownPorts.count == availablePorts.count)
        return Button {
            if let port {
                var visible = Set(shownPorts)
                if !visible.insert(port - 1).inserted { visible.remove(port - 1) }
                visiblePorts = visible
            } else {
                visiblePorts = Set(availablePorts)
                onSelectPort(nil)
            }
        } label: {
            HStack(spacing: 5) {
                if port != nil {
                    Image(systemName: enabled ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(enabled ? color : .secondary).font(Theme.small)
                }
                Text(title).font(Theme.small.weight(.medium))
            }
            .padding(.horizontal, 9).padding(.vertical, 6)
            .background(enabled ? color.opacity(0.10) : .clear, in: Capsule())
            .overlay(Capsule().stroke(enabled ? color.opacity(0.22) : .clear, lineWidth: 1))
        }.buttonStyle(.plain)
        .accessibilityLabel((enabled && port != nil ? "隐藏" : "显示") + title + "曲线")
        .accessibilityAddTraits(enabled ? .isSelected : [])
    }

    private var plot: some View {
        Chart {
            if let selectedRange {
                RectangleMark(xStart: .value("选区开始", selectedRange.lowerBound),
                              xEnd: .value("选区结束", selectedRange.upperBound),
                              yStart: .value("下界", 0), yEnd: .value("上界", axis.upper))
                    .foregroundStyle(.secondary.opacity(0.07))
            }
            ForEach(shownPorts, id: \.self) { port in
              ForEach(tracks[port]) { point in
                if shownPorts.count == 1 && metric != .energy && metric != .charge {
                    AreaMark(x: .value("时间", point.time), y: .value(metric.rawValue, point.value),
                             series: .value("连续采样", "\(point.port)-\(point.segment)"))
                        .foregroundStyle(LinearGradient(colors: [Theme.portColors[point.port].opacity(0.15),
                                                                 Theme.portColors[point.port].opacity(0.012)],
                                                        startPoint: .top, endPoint: .bottom))
                        .interpolationMethod(.monotone)
                }
                LineMark(x: .value("时间", point.time), y: .value(metric.rawValue, point.value),
                         series: .value("连续采样", "\(point.port)-\(point.segment)"))
                    .foregroundStyle(Theme.portColors[point.port])
                    .lineStyle(StrokeStyle(lineWidth: compact ? 1.8 : 2.3, lineCap: .round, lineJoin: .round))
                    .interpolationMethod(.monotone)
              }
            }
            if !compact, selected == nil, let last = points.last, metric == .power {
                ForEach(shownPorts, id: \.self) { port in
                    if last.at(port) >= 0 {
                        let time = last.sample(at: port)?.t ?? last.t
                        PointMark(x: .value("时间", time), y: .value("功率", last.at(port)))
                            .symbol {
                                FreshSampleDot(color: Theme.portColors[port]).id(time)
                            }
                    }
                }
            }
            if let selected, !compact {
                RuleMark(x: .value("时间", selected.t))
                    .foregroundStyle(.secondary.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
                    .annotation(position: .top, spacing: 6, overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(Date(timeIntervalSince1970: wallClockOffset + selected.t), format: .dateTime.hour().minute().second())
                            ForEach(shownPorts, id: \.self) { port in
                                let reading = selectedReading(port: port)
                                let name = selected.mergedOwner == port + 1 ? DeviceSnapshot.mergedPairName + " · " + portNames[port] : portNames[port]
                                Text(name + "  " + (reading.map {
                                    $0.value.formatted(.number.precision(.fractionLength(0...3))) + " " + metric.unit
                                } ?? "缺测"))
                                .foregroundStyle(Theme.portColors[port]).fontWeight(.semibold)
                            }
                        }.font(Theme.small.monospacedDigit()).padding(9)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 9))
                    }
                ForEach(shownPorts, id: \.self) { port in
                    if let reading = selectedReading(port: port) {
                        PointMark(x: .value("时间", reading.time), y: .value(metric.rawValue, reading.value))
                            .foregroundStyle(Theme.portColors[port]).symbolSize(32)
                    }
                }
            }
        }
        .chartXScale(domain: (now - Double(seconds))...now, range: .plotDimension(startPadding: 4, endPadding: 5))
        .chartYScale(domain: 0...axis.upper, range: .plotDimension(startPadding: 4, endPadding: 8))
        .chartPlotStyle { $0.clipped() }
        .chartYAxis {
            AxisMarks(position: .leading, values: axis.ticks) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [3, 4]))
                    .foregroundStyle(.primary.opacity(0.09))
                AxisValueLabel {
                    if let watts = value.as(Double.self) {
                        Text(watts.formatted(.number.precision(.fractionLength(0...2))))
                            .font(Theme.small.monospacedDigit())
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: compact ? 3 : 5)) { value in
                AxisValueLabel {
                    if let time = value.as(Double.self) {
                        Text(Date(timeIntervalSince1970: wallClockOffset + time), format: .dateTime.hour().minute().second())
                            .font(Theme.small.monospacedDigit()).fixedSize()
                    }
                }
            }
        }
        .chartLegend(.hidden)
        .chartXAxis(hasReadings ? .visible : .hidden)
        .chartYAxis(hasReadings ? .visible : .hidden)
        .chartXSelection(range: $selectedRange)
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Color.clear.contentShape(Rectangle()).onContinuousHover { phase in
                    switch phase {
                    case .active(let location):
                        if let frame = proxy.plotFrame, geometry[frame].contains(location),
                           let time: Double = proxy.value(atX: location.x - geometry[frame].minX),
                           let index = nearestSampleIndex(points, to: time, at: { $0.t }) {
                            let sampleTime = points[index].t
                            if selectedTime != sampleTime { selectedTime = sampleTime }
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
                    Text(shownPorts.isEmpty ? "选择上方端口显示曲线" : connected ? "等待\(metric.rawValue)采样" : "连接后显示曲线").font(Theme.small)
                }.foregroundStyle(.secondary).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .chartYAxisLabel {
            Text(metric.unit).font(Theme.small)
        }
        .frame(height: compact ? 90 : 190)
        .padding(.top, 8)
        .accessibilityLabel("端口\(metric.rawValue)曲线，最近 \(seconds / 60) 分钟")
    }

}

/// 只淡入新采样标记，历史阶梯、零值与缺测位置保持原样。
private struct FreshSampleDot: View {
    let color: Color
    @ViewState private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        Circle().fill(color).frame(width: 5, height: 5)
            .opacity(appeared ? 1 : 0)
            .onAppear {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { appeared = true }
            }
    }
}

