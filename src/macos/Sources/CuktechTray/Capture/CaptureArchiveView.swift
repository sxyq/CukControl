import SwiftUI
import CuktechCore

struct ArchivePortLabels: Equatable {
    private let names: [String]?

    init(_ profile: DeviceProfile?) {
        names = profile.map { (1...4).map($0.displayPortName) }
    }

    func name(_ port: Int, fallback: String) -> String { names?[port - 1] ?? fallback }
    func name(_ record: CaptureResult) -> String { name(record.portIndex, fallback: record.portName) }
}

extension CaptureResult {
    var sceneModeText: String { sceneMode.map(SceneMode.name) ?? "未记录" }
    var cableLabelText: String { cableLabel ?? "未记录" }

    func displayPortName(in model: PanelModel) -> String {
        model.archivePortName(portIndex, address: deviceAddress, fallback: portName)
    }
}

struct CaptureArchiveEntry: Identifiable {
    let records: [CaptureArchiveSummary]
    var summary: CaptureArchiveSummary { records[0] }
    var id: String { summary.archiveGroupID }

    init(records: [CaptureResult]) { self.records = records.map(CaptureArchiveSummary.init) }
    init(summaries: [CaptureArchiveSummary]) { records = summaries }

    var title: String {
        summary.startedAt.formatted(.dateTime.year().month(.twoDigits).day(.twoDigits))
    }
    var timeRange: String {
        let endFormat: Date.FormatStyle = Calendar.current.isDate(summary.startedAt, inSameDayAs: summary.endedAt)
            ? .dateTime.hour().minute().second() : .dateTime.year().month().day().hour().minute().second()
        return "\(summary.startedAt.formatted(.dateTime.hour().minute().second()))–\(summary.endedAt.formatted(endFormat))"
    }
    var periodText: String { "\(title) \(timeRange)" }
    var energyText: String {
        guard records.contains(where: { $0.sampleCount > 0 }) else { return "—" }
        return captureEnergyText(records.reduce(0) { $0 + $1.energyWh })
    }

    func preferredReport(in reports: [CaptureResult], port: Int) -> CaptureResult? {
        guard reports.first?.archiveGroupID == id else { return nil }
        return reports.first { $0.portIndex == port }
            ?? reports.max { $0.stats.peakPower < $1.stats.peakPower }
    }
}

struct CaptureArchivePortNames: View {
    @ObservedObject var model: PanelModel
    let entry: CaptureArchiveEntry

    var body: some View {
        let names = entry.records.map {
            model.archivePortName($0.portIndex, address: $0.deviceAddress, fallback: $0.portName)
        }.joined(separator: " / ")
        Text(names).foregroundStyle(.secondary).lineLimit(2).help(names)
    }
}

struct CaptureArchiveView: View {
    let model: PanelModel
    let selection: String?
    let records: [CaptureArchiveEntry]
    let reportRecords: [CaptureResult]
    let portFilter: Int
    let compact: Bool
    @ViewState private var archiveError: String?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            if selection == "live" {
                LiveCaptureView(model: model, compact: compact)
            } else if let entry = records.first(where: { $0.id == selection }) {
                if let report = entry.preferredReport(in: reportRecords, port: portFilter) {
                    CapturePortReportView(selectedRecord: report, records: reportRecords, model: model)
                        .id(report.id)
                        .transition(.opacity)
                } else if archiveError == nil {
                    ProgressView("正在读取采集记录")
                }
            } else {
                ContentUnavailableView("暂无采集记录", systemImage: "chart.xyaxis.line",
                                       description: Text("结束采集后，记录会出现在左侧列表。"))
            }
            if let error = archiveError {
                Text(error).font(Theme.small).foregroundStyle(.red).padding()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: selection)
        .onReceive(model.$archiveError) { archiveError = $0 }
    }
}

private struct LiveCaptureView: View {
    @ObservedObject var model: PanelModel
    let compact: Bool
    @ViewState private var detailPort: Int?

    var body: some View {
        if let port = model.capturePort, let stats = model.captureStatsByPort {
            liveCapture(stats, port: detailPort ?? port)
                .onChange(of: model.captureStartedAt) { detailPort = nil }
        } else {
            ContentUnavailableView("采集已结束", systemImage: "chart.xyaxis.line",
                                   description: model.archiveError == nil ? Text("保存完成后将打开本次报告。") : nil)
        }
        if let error = model.error { Text(error).foregroundStyle(.red) }
    }

    private func liveCapture(_ ports: [CaptureAccumulator], port: Int) -> some View {
        let stats = ports[port - 1]
        let energy = model.captureEnergyWh.map { String(format: "%.2f Wh", $0) } ?? "—"
        let peak = model.capturePeakPower.map { String(format: "%.1f W", $0) } ?? "—"
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Label("四口采集中", systemImage: "record.circle.fill").foregroundStyle(.red)
                    Spacer()
                    if let start = model.captureStartedAt {
                        Text(CaptureResult.duration(Date().timeIntervalSince(start)))
                    }
                }.font(Theme.medium.weight(.semibold))
                Text(model.device?.profile.label ?? model.deviceAddress).foregroundStyle(.secondary)
                HStack(spacing: 28) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("四口累计能量").foregroundStyle(.secondary)
                        Text(energy).font(Theme.large.weight(.semibold))
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("整机峰值功率").foregroundStyle(.secondary)
                        Text(peak).font(Theme.large.weight(.semibold))
                    }.help("各轮四口合计功率的最高值")
                }
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: compact ? 2 : 4)) {
                    ForEach(1...4, id: \.self) { index in
                        portButton(ports[index - 1], index: index, selected: index == port)
                    }
                }
                if ports.contains(where: \.containsSharedChannel) {
                    Text("C3+A 共用计量时只累计一次，曲线与统计归入代表端口。")
                        .foregroundStyle(.secondary)
                }
                let average = stats.effectiveSeconds > 0
                    ? String(format: "%.1f W · %.1f V · %.1f A", stats.averagePower, stats.averageVoltage, stats.averageCurrent) : "—"
                let peakPower = stats.hasMeasuredOutput
                    ? String(format: "%.1f W", stats.peakPower) : "—"
                Text("\(model.displayPortName(port))   峰值 \(peakPower)   带载平均 \(average)")
                    .fixedSize(horizontal: false, vertical: true)
                CaptureTraceView(accumulator: stats, port: port - 1, portName: model.displayPortName(port)).id(port)
            }
            .monospacedDigit()
            .padding(24)
        }
    }

    private func portButton(_ stats: CaptureAccumulator, index: Int, selected: Bool) -> some View {
        let color = Theme.portColors[index - 1]
        let measured = stats.hasMeasuredOutput
        return Button { detailPort = index } label: {
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Circle().fill(color).frame(width: 7, height: 7)
                    Text(model.displayPortName(index)).fontWeight(.semibold).lineLimit(1)
                }
                Text(measured ? String(format: "%.2f Wh", stats.energyWh) : "—").font(Theme.medium)
                Text("采样 \(stats.sampleCount) 次").foregroundStyle(.secondary)
                Text(measured ? "带载 \(CaptureResult.duration(stats.effectiveSeconds))"
                     : stats.containsSharedChannel ? DeviceSnapshot.mergedPassengerText : "带载 —")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(10)
            .background(selected ? color.opacity(0.10) : Theme.card, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(selected ? color : Theme.border))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
        .help("查看\(model.displayPortName(index))的详情与曲线")
    }
}
