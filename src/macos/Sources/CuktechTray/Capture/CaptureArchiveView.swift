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

    var customTitle: String? { summary.customTitle }
    var displayTitle: String {
        if let customTitle, !customTitle.isEmpty { return customTitle }
        return timeRange
    }
    var isResumed: Bool { summary.isResumed == true }
    var isEmptyNoise: Bool {
        max(0, summary.endedAt.timeIntervalSince(summary.startedAt)) < 30
            && records.reduce(0) { $0 + $1.energyWh } < 0.001
    }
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
    @ObservedObject var model: PanelModel
    let selection: String?
    let records: [CaptureArchiveEntry]
    let reportRecords: [CaptureResult]
    let portFilter: Int
    let compact: Bool
    @ViewState private var archiveError: String?
    var body: some View {
        let transition: AnyTransition = .asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity)
        VStack(spacing: 0) {
            if selection == "live" {
                if let session = model.activeSession {
                    LiveSessionView(model: model, session: session, compact: compact)
                        .transition(transition)
                } else {
                    ContentUnavailableView("当前未在记录分段", systemImage: "waveform.path.ecg",
                                           description: Text("连接充电器并带载后将自动开始新分段。"))
                        .transition(transition)
                }
            } else if let entry = records.first(where: { $0.id == selection }) {
                if let report = entry.preferredReport(in: reportRecords, port: portFilter) {
                    CapturePortReportView(selectedRecord: report, records: reportRecords, model: model)
                        .id(report.id)
                        .transition(transition)
                } else if archiveError == nil {
                    ProgressView("正在读取历史记录")
                        .transition(.opacity)
                }
            } else {
                ContentUnavailableView("暂无历史记录", systemImage: "chart.xyaxis.line",
                                       description: Text("带载或自动切段后，记录会出现在左侧列表。"))
                    .transition(transition)
            }
            if let error = archiveError {
                Text(error).font(Theme.small).foregroundStyle(.red).padding()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(AppleMotion.navigation, value: selection)
        .onReceive(model.$archiveError) { archiveError = $0 }
    }
}

private struct LiveSessionView: View {
    @ObservedObject var model: PanelModel
    let session: LiveSessionSnapshot
    let compact: Bool
    @ViewState private var detailPort: Int?

    var body: some View {
        let ports = session.ports
        let defaultPort = ports.enumerated()
            .filter { $0.element.hasMeasuredOutput }
            .max { $0.element.energyWh < $1.element.energyWh }
            .map { $0.offset + 1 } ?? 1
        let port = detailPort ?? defaultPort
        let stats = ports[port - 1]
        let color = Theme.portColors[port - 1]
        let energy = String(format: "%.2f Wh", session.energyWh)
        let peak = session.peakPower.map { String(format: "%.1f W", $0) } ?? "—"
        let totalWatts = model.snapshot.measuredTotalWatts.map(WattStyle.text) ?? "—"
        let elapsed = CaptureResult.duration(Date().timeIntervalSince(session.startedAt))
        let activePortSet = Set((1...4).filter { ports[$0 - 1].samples.last?.live == true && ports[$0 - 1].lastPower > 0 })
        let selectedLive = stats.samples.last?.live == true && stats.lastPower > 0
        let focusedNeg = selectedLive ? model.snapshot.negotiations[port - 1].flatMap({ $0.isKnown ? $0 : nil }) : nil
        let deviceLabel = model.device?.profile.label ?? model.deviceAddress

        return ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center, spacing: 16) {
                    ChargerThumbnailView(activePorts: activePortSet, width: 52, height: 70, showLivePulse: true)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .center, spacing: 8) {
                            Text(session.customTitle?.isEmpty == false ? session.customTitle! : "当前充电段")
                                .font(Theme.large.weight(.semibold))
                                .lineLimit(1)
                            if let idleLeft = session.idleRemainingSeconds {
                                Text("空载 \(idleLeft)s 后切段")
                                    .font(.system(size: 11, weight: .medium).monospacedDigit())
                                    .foregroundStyle(.orange)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.orange.opacity(0.12), in: Capsule())
                            }
                            Spacer(minLength: 8)
                            Label(elapsed, systemImage: "timer")
                                .font(Theme.small.weight(.medium).monospacedDigit())
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Theme.cardOn, in: Capsule())
                            Button {
                                model.renameActiveSession()
                            } label: {
                                Label("备注", systemImage: "pencil")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            Button {
                                model.splitSession()
                            } label: {
                                Label("切分封存", systemImage: "scissors")
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                        }
                        let energyItem = kpiItem("累计", energy)
                        let peakItem = kpiItem("峰值", peak).help("各轮四口合计功率的最高值")
                        let liveItem = kpiItem("实时", totalWatts)
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: 16) {
                                energyItem
                                Divider().frame(height: 24)
                                peakItem
                                Divider().frame(height: 24)
                                liveItem
                            }
                            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 8) {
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
                }
                .padding(16)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
                .help(deviceLabel)

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: compact ? 2 : 4), spacing: 10) {
                    ForEach(1...4, id: \.self) { index in
                        LivePortCard(
                            portIndex: index,
                            name: model.displayPortName(index),
                            stats: ports[index - 1],
                            negotiation: model.snapshot.negotiations[index - 1],
                            color: Theme.portColors[index - 1],
                            selected: index == port
                        ) {
                            withAnimation(AppleMotion.control) {
                                detailPort = index
                            }
                        }
                    }
                }

                if ports.contains(where: \.containsSharedChannel) {
                    Label("C3+A 共用计量只计一次，归入代表端口。", systemImage: "info.circle")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 12) {
                    let peakPower = stats.hasMeasuredOutput ? WattStyle.text(stats.peakPower) : "—"
                    let averagePower = stats.effectiveSeconds > 0 ? WattStyle.text(stats.averagePower) : "—"
                    let averageVoltage = stats.effectiveSeconds > 0 ? String(format: "%.1f V", stats.averageVoltage) : "—"
                    let averageCurrent = stats.effectiveSeconds > 0 ? String(format: "%.1f A", stats.averageCurrent) : "—"

                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 14) {
                            portBadge(portIndex: port, name: model.displayPortName(port), active: selectedLive, color: color)
                            Spacer(minLength: 8)
                            if let focusedNeg { portStat("协议", focusedNeg.text) }
                            portStat("峰值", peakPower)
                            portStat("均功", averagePower)
                            portStat("电压", averageVoltage)
                            portStat("电流", averageCurrent)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            portBadge(portIndex: port, name: model.displayPortName(port), active: selectedLive, color: color)
                            HStack(spacing: 14) {
                                if let focusedNeg { portStat("协议", focusedNeg.text) }
                                portStat("峰值", peakPower)
                                portStat("均功", averagePower)
                                portStat("电压", averageVoltage)
                                portStat("电流", averageCurrent)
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
            .padding(compact ? 14 : 20)
        }
        .onChange(of: session.id) { _, _ in detailPort = nil }
        .task(id: "\(model.deviceAddress)|\(model.snapshot.connected)|\(model.snapshot.missingActiveNegotiationMask)") {
            guard model.snapshot.connected, model.snapshot.missingActiveNegotiationMask != 0 else { return }
            await model.device?.session?.readActiveNegotiations()
        }
    }

    private func kpiItem(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Text(value)
                .font(Theme.large.weight(.semibold))
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func portBadge(portIndex: Int, name: String, active: Bool, color: Color) -> some View {
        HStack(spacing: 7) {
            RealisticPortSocket(portIndex: portIndex, active: active, color: color, scale: 0.85)
            Text(name).font(Theme.medium.weight(.semibold))
        }
    }

    private func portStat(_ title: String, _ value: String) -> some View {
        HStack(spacing: 4) {
            Text(title).foregroundStyle(.secondary)
            Text(value).fontWeight(.semibold).contentTransition(.numericText())
        }
        .font(Theme.small)
    }
}

private struct LivePortCard: View {
    let portIndex: Int
    let name: String
    let stats: CaptureAccumulator
    let negotiation: Negotiation?
    let color: Color
    let selected: Bool
    let action: () -> Void
    @ViewState private var isHovered = false
    private var isLiveOutput: Bool {
        stats.samples.last?.live == true && stats.lastPower > 0
    }

    private var activeNeg: Negotiation? {
        guard isLiveOutput, let negotiation, negotiation.isKnown else { return nil }
        return negotiation
    }

    private var measured: Bool {
        stats.hasMeasuredOutput
    }

    private var livePowerText: String {
        if isLiveOutput { return WattStyle.text(stats.lastPower) }
        return measured ? "0.0 W" : "—"
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 7) {
                    RealisticPortSocket(portIndex: portIndex, active: isLiveOutput, color: color, scale: 0.92)
                    Text(name).fontWeight(.semibold).lineLimit(1)
                    Spacer(minLength: 4)
                    if isLiveOutput {
                        if let activeNeg {
                            Text(activeNeg.watts > 0 ? "\(activeNeg.protocolName) \(activeNeg.watts)W" : activeNeg.protocolName)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(color)
                                .padding(.horizontal, 5.5)
                                .padding(.vertical, 1.5)
                                .background(color.opacity(0.12), in: Capsule())
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                        }
                        Circle()
                            .fill(Theme.ok)
                            .frame(width: 7, height: 7)
                            .shadow(color: Theme.ok.opacity(0.6), radius: 3)
                    } else if stats.containsSharedChannel && !measured {
                        Text("共用")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.orange)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(Color.orange.opacity(0.12), in: Capsule())
                    }
                }
                Text(livePowerText)
                    .font(Theme.large.weight(.semibold))
                    .foregroundStyle(isLiveOutput ? color : (measured ? .primary : .secondary))
                    .contentTransition(.numericText())
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                HStack(spacing: 6) {
                    Text(measured ? String(format: "%.2f Wh", stats.energyWh) : "—")
                        .fontWeight(.medium)
                    Spacer(minLength: 4)
                    Text(measured ? CaptureResult.duration(stats.effectiveSeconds)
                         : stats.containsSharedChannel ? DeviceSnapshot.mergedPassengerText : "—")
                }
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(1)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(12)
            .background(selected ? color.opacity(0.10) : (isHovered ? Theme.cardOn : Theme.card),
                        in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12)
                .stroke(selected ? color.opacity(0.65) : Theme.border, lineWidth: selected ? 1.5 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .scaleEffect(isHovered ? 1.012 : 1.0)
        .onHover { hovering in
            withAnimation(AppleMotion.hover) {
                isHovered = hovering
            }
        }
        .accessibilityAddTraits(selected ? .isSelected : [])
        .help("查看\(name)的详情与曲线")
    }
}
