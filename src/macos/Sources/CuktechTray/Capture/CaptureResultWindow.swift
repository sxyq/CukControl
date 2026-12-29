#if os(macOS)
import AppKit
import Combine
import SwiftUI
import UniformTypeIdentifiers
import CuktechCore

/// 采集结束与历史记录共用的详情。
final class CaptureResultViewModel: ObservableObject {
    @Published var copied = false
    @Published var exportedPath: String?
    @Published var exportError: String?
}

struct CaptureResultView: View, Equatable {
    let result: CaptureResult
    let portName: String
    var onClose: (() -> Void)? = nil
    @StateObject private var state = CaptureResultViewModel()
    @ViewState private var showReadings = false
    @ViewState private var outputFilter = 0
    @ViewState private var selectedSamples: Set<Double> = []
    @ViewState private var sortOrder = [KeyPathComparator(\CaptureSample.t)]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.result.id == rhs.result.id && lhs.portName == rhs.portName }

    private var visibleSamples: [CaptureSample] {
        result.stats.samples.filter {
            outputFilter == 0 || (outputFilter == 1) == ($0.live && $0.power >= 0 && !$0.isSharedChannel)
        }.sorted(using: sortOrder)
    }

    private var selectedReadings: [CaptureSample] {
        visibleSamples.filter { selectedSamples.contains($0.id) }
    }

    private var copiedReadings: String {
        (["时间(s)\t电压(V)\t电流(A)\t功率(W)\t状态"] + selectedReadings.map {
            [String(format: "%.1f", $0.t), $0.reading($0.voltage), $0.reading($0.current),
             $0.reading($0.power), $0.statusText].joined(separator: "\t")
        }).joined(separator: "\n")
    }

    var body: some View {
      GeometryReader { geometry in
        let compact = geometry.size.width < 600 || geometry.size.height < 560
        let contentAnim: Animation? = reduceMotion ? nil : .spring(response: 0.30, dampingFraction: 0.86)
        ScrollView {
        VStack(spacing: 0) {
            header(compact: compact)
            Divider()
            Group {
                if showReadings {
                    sampleTable(compact: compact)
                        .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
                } else {
                    VStack(alignment: .leading, spacing: 18) {
                        CaptureTraceView(accumulator: result.stats, port: result.portIndex - 1, portName: portName)
                            .padding(20)
                            .background(.background, in: RoundedRectangle(cornerRadius: 14))
                            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
                        electricalStatistics
                    }
                    .padding(compact ? 16 : 24)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
                }
            }
            .animation(contentAnim, value: showReadings)
            Divider()
            footer(compact: compact)
        }
        .frame(maxWidth: .infinity)
        .background(.clear)
        }
        .scrollBounceBehavior(.basedOnSize)
      }
      .frame(minHeight: 0)
      .font(Theme.small)
    }

    private func header(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: compact ? 12 : 20) {
            HStack(alignment: .top) {
                Image(systemName: "waveform.path")
                    .font(Theme.large.weight(.medium))
                    .foregroundStyle(Theme.portColors[result.portIndex - 1])
                    .frame(width: 42, height: 42)
                    .background(Theme.portColors[result.portIndex - 1].opacity(0.10),
                                in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 5) {
                    Text("\(portName) 采集记录").font(Theme.large.weight(.semibold))
                    Text("\(result.startedAt.formatted(date: .abbreviated, time: .standard)) — \(result.endedAt.formatted(date: Calendar.current.isDate(result.startedAt, inSameDayAs: result.endedAt) ? .omitted : .abbreviated, time: .standard))")
                        .font(Theme.small).foregroundStyle(.secondary).textSelection(.enabled)
                    Text("模式 \(result.sceneModeText) · 线材 \(result.cableLabelText)").foregroundStyle(.secondary)
                }
                Spacer(minLength: 8)
                Text(result.reason.shortText)
                    .font(Theme.small.weight(.medium)).foregroundStyle(reasonColor)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(.quaternary, in: Capsule())
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), alignment: .leading)], alignment: .leading, spacing: 14) {
                summaryMetric("输出能量", value: result.energyText, unit: "Wh")
                summaryMetric("输出电量", value: result.outputChargeText, unit: "mAh")
                summaryMetric("带载平均功率", value: result.averageText, unit: "W")
                summaryMetric("峰值功率", value: result.peakText, unit: "W")
            }
            HStack(alignment: .center, spacing: 12) {
                UnifiedSegmentedControl(
                    items: [false, true],
                    selection: showReadings,
                    horizontalPadding: 10,
                    height: 24,
                    fontSize: 12,
                    label: { $0 ? "采样读数" : "曲线与统计" },
                    systemImage: { $0 ? "tablecells" : "chart.xyaxis.line" }
                ) { next in
                    showReadings = next
                }
                Spacer(minLength: 0)
                Label(result.totalDurationText, systemImage: "clock")
                    .font(Theme.small.monospacedDigit()).foregroundStyle(.secondary).fixedSize()
            }
        }
        .padding(.horizontal, compact ? 16 : 24)
        .padding(.vertical, compact ? 12 : 24)
    }

    private func summaryMetric(_ title: String, value: String, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(Theme.small).foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value).font(Theme.large.weight(.semibold)).monospacedDigit()
                if value != "—" { Text(unit).font(Theme.medium).foregroundStyle(.secondary) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func sampleTable(compact: Bool) -> some View {
        let samples = visibleSamples
        let selected = samples.filter { selectedSamples.contains($0.id) }
        let outputCount = result.stats.samples.reduce(into: 0) { count, sample in
            if sample.live && sample.power >= 0 && !sample.isSharedChannel { count += 1 }
        }
        return VStack(spacing: 0) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("采样明细").font(Theme.medium.weight(.semibold))
                    if !compact {
                        Text("点击列标题排序 · ⌘C 复制所选行")
                            .font(Theme.small).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                UnifiedSegmentedControl(
                    items: [0, 1, 2],
                    selection: outputFilter,
                    horizontalPadding: 8,
                    height: 24,
                    fontSize: 11.5,
                    label: { filter in
                        switch filter {
                        case 0: return "全部 \(result.stats.samples.count)"
                        case 1: return "输出 \(outputCount)"
                        default: return "空载/共用/缺测 \(result.stats.samples.count - outputCount)"
                        }
                    }
                ) { next in
                    outputFilter = next
                }
            }
            .padding(.horizontal, compact ? 16 : 24).padding(.vertical, compact ? 10 : 18)

            Table(samples, selection: $selectedSamples, sortOrder: $sortOrder) {
                TableColumn("时间 (s)", value: \.t) { sampleNumber(String(format: "%.1f", $0.t)) }.width(min: 80, ideal: 88)
                TableColumn("电压 (V)", value: \.voltage) { sampleNumber($0.reading($0.voltage)) }.width(min: 60, ideal: 72)
                TableColumn("电流 (A)", value: \.current) { sampleNumber($0.reading($0.current)) }.width(min: 60, ideal: 72)
                TableColumn("功率 (W)", value: \.power) { sampleNumber($0.reading($0.power)).fontWeight(.medium) }.width(min: 60, ideal: 72)
                TableColumn("状态") { sample in
                    HStack(spacing: 6) {
                        Circle().fill(sample.live && !sample.isSharedChannel ? Color.green : Color.secondary.opacity(0.55)).frame(width: 6, height: 6)
                        Text(sample.statusText)
                    }
                    .frame(minHeight: 20)
                }.width(min: 116, ideal: 124)
            }
            .font(Theme.small.monospacedDigit())
            .frame(minHeight: 240)
            .tableStyle(.inset(alternatesRowBackgrounds: true))
            .controlSize(.small)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.border, lineWidth: 1))
            .overlay {
                if samples.isEmpty {
                    ContentUnavailableView("没有符合条件的采样", systemImage: "line.3.horizontal.decrease",
                                           description: Text("选择其他输出状态查看读数。"))
                }
            }
            .onCopyCommand { selected.isEmpty ? [] : [NSItemProvider(object: copiedReadings as NSString)] }
            .onChange(of: outputFilter) { _, _ in selectedSamples.removeAll() }
            .padding(.horizontal, compact ? 16 : 24)

            HStack {
                Text("显示 \(samples.count) / \(result.stats.samples.count) 个采样")
                Spacer()
                if !selected.isEmpty { Text("已选 \(selected.count) 行") }
                Button("复制所选", systemImage: "doc.on.doc") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(copiedReadings, forType: .string)
                }
                .buttonStyle(.borderless)
                .disabled(selected.isEmpty).controlSize(.small)
                .help("复制为制表符分列的数据，可直接粘贴到电子表格；支持 ⌘C")
            }
            .font(Theme.small).foregroundStyle(.secondary)
            .padding(.horizontal, compact ? 16 : 24).padding(.vertical, compact ? 10 : 14)
        }
    }

    private func sampleNumber(_ value: String) -> some View {
        Text(value)
            .monospacedDigit()
            .frame(maxWidth: .infinity, minHeight: 20, alignment: .trailing)
            .lineLimit(1)
    }

    private var electricalStatistics: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("电气统计").font(Theme.medium.weight(.semibold))
            Grid(horizontalSpacing: 24, verticalSpacing: 12) {
                GridRow {
                    Text("指标").frame(maxWidth: .infinity, alignment: .leading)
                    Text("带载平均").gridColumnAlignment(.trailing)
                    Text("峰值").gridColumnAlignment(.trailing)
                }.foregroundStyle(.secondary)
                Divider().gridCellUnsizedAxes(.horizontal)
                GridRow {
                    Text("电压 · V").frame(maxWidth: .infinity, alignment: .leading)
                    Text(result.averageVoltageText)
                    Text(result.peakVoltageText)
                }
                Divider().gridCellUnsizedAxes(.horizontal)
                GridRow {
                    Text("电流 · A").frame(maxWidth: .infinity, alignment: .leading)
                    Text(result.averageCurrentText)
                    Text(result.peakCurrentText)
                }
                Divider().gridCellUnsizedAxes(.horizontal)
                GridRow {
                    Text("功率 · W").frame(maxWidth: .infinity, alignment: .leading)
                    Text(result.averageText)
                    Text(result.peakText)
                }
            }.font(Theme.medium.monospacedDigit()).textSelection(.enabled)
            Divider()
            HStack(spacing: 24) {
                row("有效输出", result.activeDurationText)
                row("电压区间", result.voltageText)
                row("换档", "\(result.stats.voltageChanges) 次")
            }
            Text("平均值按有效输出时长计算 · \(result.stats.sampleCount) 个采样 · C3+A 共用读数只累计一次")
                .font(Theme.small).foregroundStyle(.secondary)
        }
        .padding(20)
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
    }

    private func footer(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if result.stats.sampleCount > result.stats.samples.count {
                Text("曲线与读数保留前 \(result.stats.samples.count) 个样本；累计统计涵盖整段采集。")
                    .font(Theme.small).foregroundStyle(.secondary)
            }
            if let path = state.exportedPath {
                Label(URL(fileURLWithPath: path).lastPathComponent, systemImage: "checkmark.circle")
                    .font(Theme.small).foregroundStyle(.secondary)
                    .lineLimit(1).truncationMode(.middle).help(path).textSelection(.enabled)
            }
            if let error = state.exportError {
                Label("导出失败：\(error)", systemImage: "exclamationmark.triangle")
                    .font(Theme.small).foregroundStyle(Theme.bad)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 10) {
                    Text(subtitle).font(Theme.medium).foregroundStyle(.secondary).fixedSize()
                    Spacer(minLength: 8)
                    footerActions
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(subtitle).font(Theme.medium).foregroundStyle(.secondary)
                        .lineLimit(1).truncationMode(.middle)
                    HStack {
                        Spacer(minLength: 0)
                        footerActions
                    }
                }
            }
            .controlSize(.regular)
        }
        .padding(.horizontal, compact ? 16 : 24).padding(.vertical, compact ? 12 : 16)
    }

    private var footerActions: some View {
        GlassEffectContainer(spacing: 10) {
            HStack(spacing: 10) {
                Button(state.copied ? "已复制" : "复制摘要", systemImage: "doc.on.doc") {
                    let pb = NSPasteboard.general
                    pb.clearContents()
                    pb.setString(result.summaryText, forType: .string)
                    state.copied = true
                }.buttonStyle(.glass)
                Button("导出 CSV", systemImage: "square.and.arrow.up") { exportCSV() }
                    .buttonStyle(.glassProminent)
                    .help("导出本记录当前保留的采样，含时间、电压、电流、功率及输出状态")
                if let onClose { Button("完成", action: onClose) }
            }
        }
        .fixedSize()
    }

    /// 导出逐秒数据。用系统保存面板而不是直接写进「下载」：
    /// macOS 上用户习惯自己挑位置，硬塞目录反而像在乱放文件。
    private func exportCSV() {
        let panel = NSSavePanel()
        panel.title = "导出采样读数"
        panel.message = "导出当前保留的 \(result.stats.samples.count) 个采样：时间、电压、电流、功率、是否带载"
        panel.nameFieldStringValue = result.defaultFileName
        panel.allowedContentTypes = [.commaSeparatedText]
        panel.canCreateDirectories = true
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            // 前置 BOM：Excel 靠它认 UTF-8，否则中文表头打开就是乱码。
            var data = Data([0xEF, 0xBB, 0xBF])
            data.append(Data(result.csvText().utf8))
            try data.write(to: url, options: .atomic)
            state.exportedPath = url.path
            state.exportError = nil
        } catch {
            state.exportedPath = nil
            state.exportError = error.localizedDescription
        }
    }

    private var reasonColor: Color {
        switch result.reason {
        case .disconnected: return Theme.bad
        case .noData: return Color(red: 251 / 255, green: 191 / 255, blue: 36 / 255)
        case .noLoad, .stopped, .automatic: return Theme.dim
        }
    }

    private var subtitle: String {
        var parts = [result.deviceLabel]
        if let fw = result.firmware, !fw.isEmpty { parts.append(fw) }
        return parts.joined(separator: " · ")
    }

    private func row(_ name: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(name)
                .font(Theme.small)
                .foregroundColor(Theme.dim)
            Spacer(minLength: 0)
            Text(value)
                .font(Theme.small.monospacedDigit())
                .foregroundColor(Theme.fg)
        }
    }

}

private func captureReportTitle(_ record: CaptureResult, records: [CaptureResult], portName: String) -> String {
    if record.reason == .automatic { return "自动充电摘要" }
    if records.count == 4 { return "四口历史报告" }
    if records.count > 1 { return "多口历史报告" }
    return "\(portName) 历史报告"
}

func captureEnergyText(_ energy: Double) -> String {
    CaptureResult.formatEnergy(energy) + " Wh"
}

struct CaptureReportHeader: View {
    let selectedRecord: CaptureResult
    let records: [CaptureResult]
    let labels: ArchivePortLabels
    let onCompare: () -> Void
    @ViewState private var headerWidth: CGFloat = 720

    var body: some View {
        let narrow = headerWidth < 540
        let energy = records.reduce(0) { $0 + $1.stats.outputEnergyWh }
        let hasEnergy = records.contains { $0.stats.hasMeasuredOutput }
        let single = records.count == 1
        let duration = selectedRecord.groupEffectiveSeconds ?? (single ? selectedRecord.activeSeconds : nil)
        let singlePeak = selectedRecord.stats.peakPower > 0 || selectedRecord.stats.samples.contains {
            $0.power >= 0 && $0.sharedPassenger != true
        }
        let peak = selectedRecord.groupPeakPower ?? (single && singlePeak ? selectedRecord.stats.peakPower : nil)
        let average = duration.flatMap { $0 > 0 ? WattStyle.text(energy * 3600 / $0) : nil }
        let loadTime = duration.flatMap { $0 > 0 || hasEnergy ? CaptureResult.duration($0) : nil }
        let energyMetric = metric("能量", hasEnergy ? captureEnergyText(energy) : "—")
        let durationMetric = metric("带载", loadTime ?? "—")
        let averageMetric = metric("均功", average ?? "—")
        let peakMetric = metric("峰值", peak.map(WattStyle.text) ?? "—")
        let activePorts = records.filter { $0.stats.firstActiveAt != nil }.sorted { $0.portIndex < $1.portIndex }
        let activePortSet = Set(activePorts.map(\.portIndex))
        let archive = CaptureArchiveEntry(records: [selectedRecord])
        let modeName = selectedRecord.sceneMode.map(SceneMode.name)

        return VStack(alignment: .leading, spacing: narrow ? 10 : 14) {
            HStack(alignment: .center, spacing: narrow ? 10 : 14) {
                ChargerThumbnailView(activePorts: activePortSet, width: narrow ? 38 : 46, height: narrow ? 52 : 62)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(captureReportTitle(selectedRecord, records: records, portName: labels.name(selectedRecord)))
                            .font((narrow ? Theme.medium : Theme.large).weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                        if let modeName {
                            Text(modeName)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(Theme.cardOn, in: Capsule())
                                .fixedSize()
                        }
                    }
                    ViewThatFits(in: .horizontal) {
                        Text(archive.periodText).fixedSize(horizontal: true, vertical: false)
                        Text(archive.timeRange).lineLimit(1)
                    }
                    .font(Theme.small.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .help(archive.periodText)
                }
                Spacer(minLength: 6)
                Button(action: onCompare) {
                    Label("对比", systemImage: "chart.xyaxis.line")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .fixedSize()
                .help("对比另一次充电")
            }

            Group {
                if !narrow {
                    HStack(spacing: 12) {
                        energyMetric
                        Divider().frame(height: 26)
                        durationMetric
                        Divider().frame(height: 26)
                        averageMetric
                        Divider().frame(height: 26)
                        peakMetric
                    }
                } else {
                    Grid(alignment: .leading, horizontalSpacing: 14, verticalSpacing: 10) {
                        GridRow {
                            energyMetric
                            durationMetric
                        }
                        GridRow {
                            averageMetric
                            peakMetric
                        }
                    }
                }
            }
            .padding(.horizontal, narrow ? 12 : 16)
            .padding(.vertical, narrow ? 10 : 13)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { headerWidth = $0 }
    }

    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Text(value)
                .font(Theme.large.weight(.semibold))
                .monospacedDigit()
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.78)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct CaptureReportStatistics: View {
    private struct EnergyBar: Identifiable {
        let id: Int
        let ports: [Int]
        let name: String
        let energy: Double?
    }

    let selectedRecord: CaptureResult
    let records: [CaptureResult]
    let ports: [CaptureReportPort]
    let labels: ArchivePortLabels
    @Binding var selectedRange: ClosedRange<Date>?
    var zoomedRange: ClosedRange<Date>? = nil
    @ViewState private var showDetails = true
    @ViewState private var cardWidth: CGFloat = 720
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private func portName(_ port: Int) -> String {
        labels.name(port, fallback: records.first { $0.portIndex == port }?.portName ?? PortData.portName(port))
    }

    private func hasMeasurement(_ port: CaptureReportPort, totals: CaptureReportTotals, range: ClosedRange<Date>) -> Bool {
        totals.retainedObservedSeconds > 0 || totals.effectiveSeconds > 0 || totals.energyWh > 0 || totals.peakPower > 0
            || port.points.contains { !$0.isBoundary && $0.sample.power >= 0 && $0.sample.sharedPassenger != true && range.contains($0.time) }
    }

    var body: some View {
        let activeWindow = zoomedRange ?? (selectedRecord.startedAt...selectedRecord.endedAt)
        let range = selectedRange?.clamped(to: activeWindow) ?? activeWindow
        let isSubset = selectedRange != nil || zoomedRange != nil
        let totals = Dictionary(uniqueKeysWithValues: ports.map { ($0.port, $0.totals(in: range)) })
        let shared = totals.values.contains(where: \.containsSharedChannel)
        let pair = [DeviceSnapshot.c3PortIndex, DeviceSnapshot.aPortIndex]
        let recordedPorts = Set(records.map(\.portIndex))
        let recordedPortList = ports.filter { recordedPorts.contains($0.port) }
        let aliases = pair.map { index in
            let name = portName(index)
            return name == PortData.portName(index) ? nil : name
        }.compactMap { $0 }
        let sharedName = (["\(DeviceSnapshot.mergedPairName) 合计"] + aliases).joined(separator: " / ")
        let bars = ports.compactMap { track -> EnergyBar? in
            let port = track.port
            if shared && port == DeviceSnapshot.aPortIndex { return nil }
            let merged = shared && port == DeviceSnapshot.c3PortIndex
            guard merged || recordedPorts.contains(port) else { return nil }
            let indices = merged ? pair : [port]
            let measured = indices.compactMap { index -> CaptureReportTotals? in
                let track = ports[index - 1]
                guard let value = totals[index] else { return nil }
                return hasMeasurement(track, totals: value, range: range) ? value : nil
            }
            return EnergyBar(id: port, ports: indices, name: merged ? sharedName : portName(port),
                             energy: measured.isEmpty ? nil : measured.reduce(0) { $0 + $1.energyWh })
        }
        let maximum = bars.compactMap(\.energy).max() ?? 0
        let totalEnergy = bars.compactMap(\.energy).reduce(0, +)
        let toggleAnim: Animation? = reduceMotion ? nil : .smooth(duration: showDetails ? 0.38 : 0.28, extraBounce: 0)
        let resetAnim: Animation? = reduceMotion ? nil : .smooth(duration: 0.28, extraBounce: 0)
        let detailColumns = cardWidth >= 640 ? min(4, max(1, recordedPortList.count)) : (cardWidth >= 330 ? min(2, max(1, recordedPortList.count)) : 1)
        let narrow = cardWidth < 500

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(selectedRange != nil ? "选区能量" : (zoomedRange != nil ? "视窗能量" : "输出能量"))
                    .font(Theme.medium.weight(.semibold))
                if isSubset {
                    Text("\(range.lowerBound.formatted(date: .omitted, time: .standard))–\(range.upperBound.formatted(date: .omitted, time: .standard))")
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Theme.cardOn, in: Capsule())
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                if selectedRange != nil {
                    Button {
                        withAnimation(resetAnim) { selectedRange = nil }
                    } label: {
                        Label("清除选区", systemImage: "xmark.circle.fill")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
            Grid(alignment: .leading, horizontalSpacing: narrow ? 8 : 12, verticalSpacing: 9) {
                ForEach(bars) { bar in
                    let barActive = (bar.energy ?? 0) > 0
                    GridRow {
                        HStack(spacing: 6) {
                            HStack(spacing: 3) {
                                ForEach(bar.ports, id: \.self) { index in
                                    RealisticPortSocket(
                                        portIndex: index,
                                        active: barActive,
                                        color: Theme.portColors[index - 1],
                                        scale: bar.ports.count > 1 ? 0.58 : (narrow ? 0.68 : 0.78)
                                    )
                                }
                            }
                            Text(bar.name)
                                .fontWeight(.medium)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                                .help(bar.name)
                        }
                        .frame(width: narrow ? 74 : 122, alignment: .leading)
                        GeometryReader { area in
                            Capsule().fill(Theme.cardOn)
                                .overlay(alignment: .leading) {
                                    if let energy = bar.energy, energy > 0, maximum > 0 {
                                        let colors = bar.ports.map { Theme.portColors[$0 - 1] }
                                        Capsule().fill(LinearGradient(colors: [colors[0], colors[colors.count - 1]],
                                                                      startPoint: .leading, endPoint: .trailing))
                                            .frame(width: area.size.width * CGFloat(energy / maximum))
                                            .animation(reduceMotion ? nil : .easeOut(duration: 0.28), value: energy)
                                    }
                                }
                        }
                        .frame(height: 9).accessibilityHidden(true)
                        HStack(spacing: 5) {
                            if !narrow, let energy = bar.energy, energy > 0, totalEnergy > 0 {
                                Text("\(Int((energy / totalEnergy * 100).rounded()))%")
                                    .font(.system(size: 11).monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                            Text(bar.energy.map(captureEnergyText) ?? "—")
                                .fontWeight(.medium)
                                .monospacedDigit()
                                .contentTransition(.numericText())
                        }
                        .fixedSize()
                        .gridColumnAlignment(.trailing)
                        .accessibilityLabel(bar.energy.map(captureEnergyText) ?? "无实测样本")
                    }
                }
            }
            .padding(.bottom, 2)

            Divider()

            VStack(alignment: .leading, spacing: 0) {
                Button {
                    showDetails.toggle()
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .rotationEffect(.degrees(showDetails ? 90 : 0))
                        Text("端口明细")
                            .font(Theme.small.weight(.semibold))
                        Spacer(minLength: 4)
                        if !showDetails {
                            Text("\(recordedPortList.count) 口 · 点击展开")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .transition(.opacity)
                        }
                    }
                    .padding(.vertical, 2)
                    .contentShape(Rectangle())
                    .animation(toggleAnim, value: showDetails)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("端口明细")
                .accessibilityValue(showDetails ? "已展开" : "已收起")

                SmoothCollapsible(isExpanded: showDetails, openDuration: 0.38, closeDuration: 0.28, drift: 6) {
                    VStack(alignment: .leading, spacing: 10) {
                        let device = [selectedRecord.deviceLabel, selectedRecord.firmware].compactMap { $0 }
                            .filter { !$0.isEmpty }.joined(separator: " · ")
                        let period = isSubset
                            ? "\(selectedRange != nil ? "选区" : "缩放") \(range.lowerBound.formatted(date: .omitted, time: .standard))–\(range.upperBound.formatted(date: .omitted, time: .standard))"
                            : CaptureArchiveEntry(records: [selectedRecord]).periodText

                        portDetailGrid(columns: detailColumns, ports: recordedPortList, totals: totals, range: range)

                        if cardWidth >= 520 {
                            HStack(spacing: 12) {
                                Text(device).textSelection(.enabled)
                                Text(period)
                                if shared {
                                    Text("C3+A 共用计量按代表端口计一次")
                                }
                            }
                            .font(.system(size: 11).monospacedDigit())
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                        } else {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(device).textSelection(.enabled)
                                Text(period)
                                if shared {
                                    Text("C3+A 共用计量按代表端口计一次")
                                }
                            }
                            .font(.system(size: 11).monospacedDigit())
                            .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 10)
                }
            }
        }
        .padding(narrow ? 12 : 16)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { cardWidth = $0 }
    }

    private func portDetailGrid(columns: Int, ports: [CaptureReportPort],
                                totals: [Int: CaptureReportTotals], range: ClosedRange<Date>) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: columns),
                  alignment: .leading, spacing: 10) {
            ForEach(ports) { port in
                if let metrics = totals[port.port] {
                    detail(port, totals: metrics, range: range)
                }
            }
        }
    }

    private func detail(_ port: CaptureReportPort, totals: CaptureReportTotals, range: ClosedRange<Date>) -> some View {
        let matched = records.first { $0.portIndex == port.port }
        let cable = matched?.cableLabel.flatMap { $0.isEmpty ? nil : $0 }
        let proto = matched?.protocolLabel.flatMap { $0.isEmpty ? nil : $0 }
        let measured = hasMeasurement(port, totals: totals, range: range)
        let active = measured && totals.energyWh > 0
        let energy = measured ? captureEnergyText(totals.energyWh) : "—"
        let charge = measured ? String(format: "%.0f mAh", totals.chargeMAh) : nil
        let average = totals.effectiveSeconds > 0 ? WattStyle.text(totals.energyWh * 3600 / totals.effectiveSeconds) : "—"
        let peak = measured && totals.sampleCount > 0 ? WattStyle.text(totals.peakPower) : "—"
        let duration = measured ? CaptureResult.duration(totals.effectiveSeconds) : "—"
        let color = Theme.portColors[port.port - 1]
        let coverage = [
            totals.retainedObservedSeconds > 0 ? String(format: "保留样本观测 %.0f s", totals.retainedObservedSeconds) : nil,
            totals.unretainedSampleSeconds > 0 ? String(format: "未保留样本 %.0f s", totals.unretainedSampleSeconds) : nil,
            totals.containsSharedChannel ? "含 C3+A 共用计量" : nil
        ].compactMap { $0 }.joined(separator: " · ")

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 7) {
                RealisticPortSocket(portIndex: port.port, active: active, color: color, scale: 0.92)
                Text(portName(port.port)).fontWeight(.semibold).lineLimit(1)
                Spacer(minLength: 4)
                if let proto {
                    Text(proto)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(color)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(color.opacity(0.12), in: Capsule())
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                } else if let cable {
                    Text(cable)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Theme.cardOn, in: Capsule())
                        .lineLimit(1)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(energy)
                    .font(Theme.medium.weight(.semibold))
                    .foregroundStyle(active ? .primary : .secondary)
                if let charge {
                    Text(charge)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
            }
            HStack(spacing: 0) {
                miniStat("均", average)
                miniStat("峰", peak)
                miniStat("时长", duration)
            }
            if proto != nil, let cable {
                Text(cable)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .monospacedDigit()
        .padding(11)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.background.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
        .help(coverage.isEmpty ? portName(port.port) : "\(portName(port.port)) · \(coverage)")
    }

    private func miniStat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: 11.5, weight: .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.72)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct CaptureComparisonSheet: View {
    let model: PanelModel
    let records: [CaptureResult]
    let selected: CaptureResult
    @Environment(\.dismiss) private var dismiss
    @ViewState private var entries: [CaptureArchiveEntry] = []
    @ViewState private var otherID: String?
    @ViewState private var otherRecords: [CaptureResult] = []
    @ViewState private var labelsByAddress: [String: ArchivePortLabels] = [:]
    @ViewState private var leftPort: Int?
    @ViewState private var rightPort: Int?
    @ViewState private var loadError: String?

    private func load(_ entry: CaptureArchiveEntry) {
        otherID = entry.id
        otherRecords = []
        rightPort = nil
        loadError = nil
        model.loadCaptureGroup(entry.id) { result in
            guard otherID == entry.id else { return }
            switch result {
            case .success(let group): otherRecords = group
            case .failure(let error): loadError = error.localizedDescription
            }
        }
    }

    private func source(_ group: [CaptureResult], port: Int?) -> CaptureResult? {
        group.first { $0.portIndex == port } ?? group.max { $0.stats.peakPower < $1.stats.peakPower }
    }

    private func portName(_ record: CaptureResult) -> String {
        record.deviceAddress.flatMap { labelsByAddress[$0] }?.name(record) ?? record.portName
    }

    private func sourceRow(_ title: String, color: Color, record: CaptureResult,
                           group: [CaptureResult], port: Binding<Int?>) -> some View {
        HStack(spacing: 12) {
            Label(title, systemImage: "circle.fill").foregroundStyle(color).fontWeight(.medium)
            VStack(alignment: .leading, spacing: 3) {
                Text("采集 " + record.startedAt.formatted(date: .numeric, time: .standard)).monospacedDigit()
                Text(record.deviceLabel).foregroundStyle(.secondary).textSelection(.enabled)
                Text(portName(record)).fontWeight(.medium)
                let setup = "模式 \(record.sceneModeText) · 线材 \(record.cableLabelText)"
                Text(setup).foregroundStyle(.secondary).lineLimit(1).help(setup)
            }
            Spacer()
            UnifiedSegmentedControl(
                items: group.map(\.portIndex),
                selection: record.portIndex,
                horizontalPadding: 10,
                height: 24,
                fontSize: 12,
                label: { PortData.portName($0) }
            ) { next in
                port.wrappedValue = next
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("充电记录对比").font(Theme.large.weight(.semibold))
                Spacer()
                Menu(otherID == nil ? "选择另一条记录" : "更换对比记录") {
                    ForEach(entries) { entry in
                        Button("\(entry.periodText) · \(entry.summary.deviceLabel)") { load(entry) }
                    }
                }.fixedSize().disabled(entries.isEmpty)
                Button("完成") { dismiss() }.keyboardShortcut(.defaultAction)
            }
            if let first = source(records, port: leftPort) {
                sourceRow("本次", color: .blue, record: first, group: records, port: $leftPort)
                if let second = source(otherRecords, port: rightPort) {
                    sourceRow("对比", color: .orange, record: second, group: otherRecords, port: $rightPort)
                    Divider()
                    CaptureComparisonChart(first, second).id([first.id, second.id])
                } else if let message = loadError ?? model.archiveError {
                    Text(message).foregroundStyle(Theme.bad)
                } else if otherID != nil {
                    ProgressView("正在读取对比记录").frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ContentUnavailableView(entries.isEmpty ? "暂无其他采集记录" : "请选择另一条记录",
                                           systemImage: "chart.xyaxis.line",
                                           description: Text("可跨日期、设备和端口对比。两条曲线分别从首次带载时刻开始。"))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(24).frame(width: 760, height: 630).font(Theme.small)
        .onAppear { model.loadCaptureSummaries() }
        .onReceive(model.$devices.map { devices in
            Dictionary(uniqueKeysWithValues: devices.map { ($0.id, ArchivePortLabels($0.profile)) })
        }.removeDuplicates()) { labelsByAddress = $0 }
        .onReceive(model.$archiveSummaries) { summaries in
            let groups = Dictionary(grouping: summaries, by: \.archiveGroupID)
            entries = groups.filter { $0.key != selected.archiveGroupID }
                .map { CaptureArchiveEntry(summaries: $0.value) }
                .sorted { $0.summary.startedAt > $1.summary.startedAt }
        }
    }
}

// MARK: - 窗口

final class CaptureResultController: NSObject, NSWindowDelegate {
    static let shared = CaptureResultController()

    private var window: NSWindow?
    var isVisible: Bool { window?.isVisible == true }

    func show(_ result: CaptureResult, records: [CaptureResult], model: PanelModel) {
        window?.close()

        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 860, height: 740),
                           styleMask: [.titled, .closable, .resizable, .fullSizeContentView],
                           backing: .buffered,
                           defer: false)
        win.title = captureReportTitle(result, records: records, portName: result.displayPortName(in: model))
        win.animationBehavior = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? .none : .utilityWindow
        win.titlebarAppearsTransparent = true
        win.isReleasedWhenClosed = false
        win.isMovableByWindowBackground = true
        win.contentMinSize = NSSize(width: 620, height: 0)
        win.collectionBehavior = [.moveToActiveSpace]
        win.delegate = self

        let host = FirstMouseHostingView(rootView:
            CapturePortReportView(selectedRecord: result, records: records, model: model) { [weak win] portName in
                let title = captureReportTitle(result, records: records, portName: portName)
                if win?.title != title { win?.title = title }
            }
                .background(WindowBackdrop().ignoresSafeArea())
                .materialActiveAppearance(.active)
        )
        host.sizingOptions = []
        win.contentView = host
        win.center()
        NSApp.activate(ignoringOtherApps: true)
        win.makeKeyAndOrderFront(nil)

        window = win
    }

    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow, window === closing else { return }
        closing.delegate = nil
        closing.contentView = nil
        window = nil
    }
}
#endif
