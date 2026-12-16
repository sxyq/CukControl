#if os(macOS)
import AppKit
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
    var onClose: (() -> Void)? = nil
    @StateObject private var state = CaptureResultViewModel()
    @ViewState private var showReadings = false
    @ViewState private var outputFilter = 0
    @ViewState private var selectedSamples: Set<Double> = []
    @ViewState private var sortOrder = [KeyPathComparator(\CaptureSample.t)]

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.result.id == rhs.result.id }

    private var visibleSamples: [CaptureSample] {
        result.stats.samples.filter {
            outputFilter == 0 || (outputFilter == 1 ? $0.live && !$0.isSharedChannel : !$0.live || $0.isSharedChannel)
        }.sorted(using: sortOrder)
    }

    private var selectedReadings: [CaptureSample] {
        visibleSamples.filter { selectedSamples.contains($0.id) }
    }

    private var copiedReadings: String {
        (["时间(s)\t电压(V)\t电流(A)\t功率(W)\t状态"] + selectedReadings.map {
            String(format: "%.1f\t%.2f\t%.3f\t%.2f\t%@", $0.t, $0.voltage, $0.current, $0.power,
                   $0.isSharedChannel ? "C3+A 共用计量" : $0.live ? "输出" : "空载")
        }).joined(separator: "\n")
    }

    var body: some View {
      GeometryReader { geometry in
        let compact = geometry.size.width < 600 || geometry.size.height < 560
        ScrollView {
        VStack(spacing: 0) {
            header(compact: compact)
            Divider()
            if showReadings {
                sampleTable(compact: compact)
            } else {
                VStack(alignment: .leading, spacing: 18) {
                    CaptureTraceView(accumulator: result.stats, port: result.portIndex - 1)
                        .padding(20)
                        .background(.background, in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
                    electricalStatistics
                }
                .padding(compact ? 16 : 24)
            }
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
                    Text("\(result.portName) 采集记录").font(Theme.large.weight(.semibold))
                    Text("\(result.startedAt.formatted(date: .abbreviated, time: .standard)) — \(result.endedAt.formatted(date: Calendar.current.isDate(result.startedAt, inSameDayAs: result.endedAt) ? .omitted : .abbreviated, time: .standard))")
                        .font(Theme.small).foregroundStyle(.secondary).textSelection(.enabled)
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
                summaryMetric("平均功率", value: result.averageText, unit: "W")
                summaryMetric("峰值功率", value: result.peakText, unit: "W")
            }
            HStack(alignment: .center, spacing: 12) {
                Picker("记录内容", selection: $showReadings) {
                    Label("曲线与统计", systemImage: "chart.xyaxis.line").tag(false)
                    Label("采样读数", systemImage: "tablecells").tag(true)
                }
                .pickerStyle(.segmented).labelsHidden()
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
                Text(unit).font(Theme.medium).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func sampleTable(compact: Bool) -> some View {
        let samples = visibleSamples
        let selected = samples.filter { selectedSamples.contains($0.id) }
        let outputCount = result.stats.samples.reduce(into: 0) { count, sample in
            if sample.live && !sample.isSharedChannel { count += 1 }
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
                Picker("输出状态", selection: $outputFilter) {
                    Text("全部 \(result.stats.samples.count)").tag(0)
                    Text("输出 \(outputCount)").tag(1)
                    Text("空载/共用 \(result.stats.samples.count - outputCount)").tag(2)
                }.pickerStyle(.segmented).labelsHidden()
            }
            .padding(.horizontal, compact ? 16 : 24).padding(.vertical, compact ? 10 : 18)

            Table(samples, selection: $selectedSamples, sortOrder: $sortOrder) {
                TableColumn("时间 (s)", value: \.t) { sampleNumber($0.t, digits: 1) }.width(min: 80, ideal: 88)
                TableColumn("电压 (V)", value: \.voltage) { sampleNumber($0.voltage, digits: 2) }.width(min: 60, ideal: 72)
                TableColumn("电流 (A)", value: \.current) { sampleNumber($0.current, digits: 3) }.width(min: 60, ideal: 72)
                TableColumn("功率 (W)", value: \.power) { sampleNumber($0.power, digits: 2).fontWeight(.medium) }.width(min: 60, ideal: 72)
                TableColumn("状态") { sample in
                    HStack(spacing: 6) {
                        Circle().fill(sample.live && !sample.isSharedChannel ? Color.green : Color.secondary.opacity(0.55)).frame(width: 6, height: 6)
                        Text(sample.isSharedChannel ? "C3+A 共用计量" : sample.live ? "输出" : "空载")
                    }
                    .frame(minHeight: 20)
                }.width(min: 52, ideal: 68, max: 68)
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

    private func sampleNumber(_ value: Double, digits: Int) -> some View {
        Text(String(format: "%.\(digits)f", value))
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
                    Text("平均").gridColumnAlignment(.trailing)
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
        case .noLoad, .stopped: return Theme.dim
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

// MARK: - 窗口

final class CaptureResultController: NSObject, NSWindowDelegate {
    static let shared = CaptureResultController()

    private var window: NSWindow?
    var isVisible: Bool { window?.isVisible == true }

    func show(_ result: CaptureResult, records: [CaptureResult]) {
        window?.close()

        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 860, height: 740),
                           styleMask: [.titled, .closable, .resizable],
                           backing: .buffered,
                           defer: false)
        win.title = "四口采集报告 · \(result.deviceLabel)"
        win.animationBehavior = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? .none : .utilityWindow
        win.titlebarAppearsTransparent = true
        win.isMovableByWindowBackground = true
        win.contentMinSize = NSSize(width: 620, height: 0)
        win.collectionBehavior = [.moveToActiveSpace]
        win.delegate = self

        let host = FirstMouseHostingView(rootView:
            CapturePortReportView(selectedRecord: result, records: records)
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
