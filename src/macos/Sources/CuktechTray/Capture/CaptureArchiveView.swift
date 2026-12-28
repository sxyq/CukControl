import AppKit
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
        let color = Theme.portColors[port - 1]
        let energy = model.captureEnergyWh.map { String(format: "%.2f Wh", $0) } ?? "—"
        let peak = model.capturePeakPower.map { String(format: "%.1f W", $0) } ?? "—"
        let totalWatts = model.snapshot.measuredTotalWatts.map(WattStyle.text) ?? "—"
        let elapsed = model.captureStartedAt.map { CaptureResult.duration(Date().timeIntervalSince($0)) } ?? "0 秒"

        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(alignment: .center, spacing: 12) {
                        LiveRecordingIndicator()
                        VStack(alignment: .leading, spacing: 3) {
                            Text("四口采集中")
                                .font(Theme.large.weight(.semibold))
                            Label(model.device?.profile.label ?? model.deviceAddress, systemImage: "powerplug.portrait")
                                .font(Theme.small)
                                .foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 8)
                        Label(elapsed, systemImage: "timer")
                            .font(Theme.small.weight(.medium).monospacedDigit())
                            .contentTransition(.numericText())
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Theme.cardOn, in: Capsule())
                    }
                    Divider()
                    let energyItem = kpiItem("四口累计能量", systemImage: "bolt.fill", energy)
                    let peakItem = kpiItem("整机峰值功率", systemImage: "arrow.up.right.circle", peak)
                        .help("各轮四口合计功率的最高值")
                    let liveItem = kpiItem("当前整机功率", systemImage: "waveform.path.ecg", totalWatts)
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 16) {
                            energyItem
                            Divider().frame(height: 28)
                            peakItem
                            Divider().frame(height: 28)
                            liveItem
                        }
                        Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 12) {
                            GridRow {
                                energyItem
                                peakItem
                            }
                            GridRow {
                                liveItem
                                Color.clear
                            }
                        }
                    }
                }
                .padding(16)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: compact ? 2 : 4), spacing: 10) {
                    ForEach(1...4, id: \.self) { index in
                        LivePortCard(
                            name: model.displayPortName(index),
                            stats: ports[index - 1],
                            color: Theme.portColors[index - 1],
                            selected: index == port
                        ) {
                            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.16)) {
                                detailPort = index
                            }
                        }
                    }
                }

                if ports.contains(where: \.containsSharedChannel) {
                    Label("C3+A 共用计量时只累计一次，曲线与统计归入代表端口。", systemImage: "info.circle")
                        .font(Theme.small)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 14) {
                    let peakPower = stats.hasMeasuredOutput ? WattStyle.text(stats.peakPower) : "—"
                    let averagePower = stats.effectiveSeconds > 0 ? WattStyle.text(stats.averagePower) : "—"
                    let averageVoltage = stats.effectiveSeconds > 0 ? String(format: "%.1f V", stats.averageVoltage) : "—"
                    let averageCurrent = stats.effectiveSeconds > 0 ? String(format: "%.1f A", stats.averageCurrent) : "—"

                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 14) {
                            portBadge(name: model.displayPortName(port), color: color)
                            Spacer(minLength: 8)
                            portStat("峰值", systemImage: "arrow.up.right.circle", peakPower)
                            portStat("带载平均", systemImage: "gauge.with.dots.needle.50percent", averagePower)
                            portStat("平均电压", systemImage: "bolt", averageVoltage)
                            portStat("平均电流", systemImage: "arrow.right.circle", averageCurrent)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            portBadge(name: model.displayPortName(port), color: color)
                            HStack(spacing: 14) {
                                portStat("峰值", systemImage: "arrow.up.right.circle", peakPower)
                                portStat("带载平均", systemImage: "gauge.with.dots.needle.50percent", averagePower)
                                portStat("平均电压", systemImage: "bolt", averageVoltage)
                                portStat("平均电流", systemImage: "arrow.right.circle", averageCurrent)
                            }
                        }
                    }
                    Divider()
                    CaptureTraceView(accumulator: stats, port: port - 1, portName: model.displayPortName(port), isLive: true)
                        .id(port)
                }
                .padding(16)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
            }
            .monospacedDigit()
            .padding(24)
        }
    }

    private func kpiItem(_ title: String, systemImage: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Label(title, systemImage: systemImage)
                .font(Theme.small)
                .foregroundStyle(.secondary)
            Text(value)
                .font(Theme.large.weight(.semibold))
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func portBadge(name: String, color: Color) -> some View {
        HStack(spacing: 7) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(name).font(Theme.medium.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(color.opacity(0.11), in: Capsule())
        .overlay(Capsule().stroke(color.opacity(0.25), lineWidth: 1))
    }

    private func portStat(_ title: String, systemImage: String, _ value: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Text(title).foregroundStyle(.secondary)
            Text(value).fontWeight(.semibold).contentTransition(.numericText())
        }
        .font(Theme.small)
    }
}

private struct LiveRecordingIndicator: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var pulsing = false

    var body: some View {
        ZStack {
            if !reduceMotion && NSApp.isActive {
                Circle()
                    .stroke(Color.red.opacity(pulsing ? 0 : 0.5), lineWidth: 2)
                    .frame(width: 10, height: 10)
                    .scaleEffect(pulsing ? 2.2 : 1.0)
            }
            Circle()
                .fill(Color.red)
                .frame(width: 9, height: 9)
        }
        .frame(width: 24, height: 24)
        .background(Color.red.opacity(0.11), in: RoundedRectangle(cornerRadius: 8))
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) {
                pulsing = true
            }
        }
    }
}

private struct LivePortCard: View {
    let name: String
    let stats: CaptureAccumulator
    let color: Color
    let selected: Bool
    let action: () -> Void
    @ViewState private var isHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isLiveOutput: Bool {
        stats.samples.last?.live == true && stats.lastPower > 0
    }

    private var measured: Bool {
        stats.hasMeasuredOutput
    }

    private var statusText: String {
        if isLiveOutput { return "输出中" }
        if stats.containsSharedChannel && !measured { return "共用" }
        return "空载"
    }

    private var statusTint: Color {
        if isLiveOutput { return Theme.ok }
        if stats.containsSharedChannel && !measured { return .orange }
        return .secondary
    }

    private var livePowerText: String {
        if isLiveOutput { return WattStyle.text(stats.lastPower) }
        return measured ? "0.0 W" : "—"
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Circle().fill(color).frame(width: 7, height: 7)
                    Text(name).fontWeight(.semibold).lineLimit(1)
                    Spacer(minLength: 4)
                    Text(statusText)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(statusTint)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(statusTint.opacity(0.11), in: Capsule())
                }
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(livePowerText)
                        .font(Theme.large.weight(.semibold))
                        .foregroundStyle(isLiveOutput ? color : .primary)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Spacer(minLength: 2)
                    Text(measured ? String(format: "%.2f Wh", stats.energyWh) : "—")
                        .font(Theme.small.weight(.medium))
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                }
                HStack(spacing: 10) {
                    Label("\(stats.sampleCount) 次", systemImage: "waveform")
                    Spacer(minLength: 4)
                    Label(measured ? CaptureResult.duration(stats.effectiveSeconds)
                          : stats.containsSharedChannel ? DeviceSnapshot.mergedPassengerText : "—",
                          systemImage: "timer")
                }
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(selected ? color.opacity(0.10) : (isHovered ? Theme.cardOn : Theme.card),
                        in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12)
                .stroke(selected ? color.opacity(0.65) : Theme.border, lineWidth: selected ? 1.5 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.14)) {
                isHovered = hovering
            }
        }
        .accessibilityAddTraits(selected ? .isSelected : [])
        .help("查看\(name)的详情与曲线")
    }
}
