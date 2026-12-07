#if os(macOS)
import AppKit
import SwiftUI
import CuktechCore

final class PanelModel: ObservableObject {
    @Published var device: TrayDevice?
    @Published var devices: [DeviceChoice] = []
    @Published var snapshot = DeviceSnapshot()
    @Published var busy = false
    @Published var error: String?
    @Published var portFeedback: String?
    @Published var pinned = false
    @Published var alwaysOnTop = false
    @Published var pollInterval = 2.0
    @Published var chartSeconds = 300
    @Published var classicDeviceView = false
    @Published var capturePort: Int?
    var captureStats: CaptureAccumulator? {
        willSet { if Self.isPresenting { objectWillChange.send() } }
    }
    @Published var captureStartedAt: Date?
    @Published var deviceAddress = ""
    @Published var captures: [CaptureResult] = []
    @Published var archiveError: String?
    @Published var captureReportOrder: [String] = []

    var onReconnect: (() -> Void)?
    var onSetPort: ((Int, Bool) -> Void)?
    var onSetScene: ((Int) -> Void)?
    var onQuit: (() -> Void)?
    var onPinChanged: ((Bool) -> Void)?
    var onShowAbout: (() -> Void)?
    var onShowSettings: (() -> Void)?
    var onShowDashboard: (() -> Void)?
    var onPair: (() -> Void)?
    var onAddDevice: (() -> Void)?
    var onSelectDevice: ((String) -> Void)?
    var onToggleDevice: (() -> Void)?
    var onRenameDevice: (() -> Void)?
    var onForgetDevice: (() -> Void)?
    var onPollIntervalChanged: ((Double) -> Void)?
    var onStartCapture: ((Int) -> Void)?
    var onStopCapture: (() -> Void)?
    var onChartSecondsChanged: ((Int) -> Void)?
    var onDevicePresentationChanged: ((Bool) -> Void)?
    var onCaptureReportOrderChanged: (([String]) -> Void)?
    private let capturesDirectory = AppSettings.directory.appendingPathComponent("Captures", isDirectory: true)
    private let capturesQueue = DispatchQueue(label: "io.ultratree.capture-files", qos: .utility)

    /// 只控制画面发布；历史与采集仍接收每次真实采样。
    static var isPresenting: Bool {
        NSApp.isActive && NSApp.windows.contains {
            $0.canBecomeKey && !$0.isMiniaturized && $0.occlusionState.contains(.visible)
        }
    }

    func loadCaptures() {
        capturesQueue.async { [self] in
            do {
                try FileManager.default.createDirectory(at: capturesDirectory, withIntermediateDirectories: true,
                                                        attributes: [.posixPermissions: 0o700])
                try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: capturesDirectory.path)
                let files = try FileManager.default.contentsOfDirectory(at: capturesDirectory, includingPropertiesForKeys: nil)
                    .filter { $0.pathExtension == "json" || $0.lastPathComponent.hasSuffix(".json.gz") }
                    .sorted { $0.pathExtension == "gz" && $1.pathExtension != "gz" }
                var results: [String: CaptureResult] = [:]
                var unreadable = 0
                for file in files {
                    do {
                        let data: Data
                        if file.pathExtension == "gz" {
                            let gzip = Process(), output = Pipe()
                            gzip.executableURL = URL(fileURLWithPath: "/usr/bin/gzip")
                            gzip.arguments = ["-dc", file.path]
                            gzip.standardOutput = output
                            try gzip.run()
                            data = output.fileHandleForReading.readDataToEndOfFile()
                            gzip.waitUntilExit()
                            guard gzip.terminationStatus == 0 else { throw CocoaError(.fileReadCorruptFile) }
                        } else { data = try Data(contentsOf: file) }
                        let records: [CaptureResult]
                        if let batch = try? JSONDecoder().decode([CaptureResult].self, from: data) {
                            guard batch.count == 4, Set(batch.map(\.portIndex)) == Set([1, 2, 3, 4]),
                                  let first = batch.first,
                                  batch.allSatisfy({ $0.startedAt == first.startedAt &&
                                      $0.endedAt == first.endedAt && $0.deviceAddress == first.deviceAddress }) else {
                                throw CocoaError(.fileReadCorruptFile)
                            }
                            records = batch
                        } else {
                            records = [try JSONDecoder().decode(CaptureResult.self, from: data)]
                        }
                        guard records.allSatisfy({ (1...4).contains($0.portIndex) && $0.startedAt <= $0.endedAt }) else {
                            throw CocoaError(.fileReadCorruptFile)
                        }
                        for result in records { results[result.id] = result }
                    } catch {
                        unreadable += 1
                    }
                }
                let loaded = results.values.sorted { $0.startedAt > $1.startedAt }
                let warning = unreadable == 0 ? nil : "\(unreadable) 个采集文件无法读取，原文件已保留。"
                DispatchQueue.main.async {
                    self.captures = loaded
                    self.archiveError = warning
                }
            } catch {
                let message = error.localizedDescription
                DispatchQueue.main.async { self.archiveError = "读取采集记录失败：\(message)" }
            }
        }
    }

    func saveCaptures(_ records: [CaptureResult]) {
        let file = capturesDirectory.appendingPathComponent(CaptureArchiveEntry(records: records).id + ".json")
        let ids = Set(records.map(\.id))
        capturesQueue.async { [self] in
            do {
                try FileManager.default.createDirectory(at: capturesDirectory, withIntermediateDirectories: true,
                                                       attributes: [.posixPermissions: 0o700])
                try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: capturesDirectory.path)
                try JSONEncoder().encode(records).write(to: file, options: .atomic)
                let gzip = Process()
                gzip.executableURL = URL(fileURLWithPath: "/usr/bin/gzip")
                gzip.arguments = ["-f", file.path]
                try gzip.run()
                gzip.waitUntilExit()
                guard gzip.terminationStatus == 0 else { throw CocoaError(.fileWriteUnknown) }
                DispatchQueue.main.async {
                    self.captures.removeAll { ids.contains($0.id) }
                    self.captures.insert(contentsOf: records, at: 0)
                    self.archiveError = nil
                }
            } catch {
                let message = error.localizedDescription
                DispatchQueue.main.async { self.archiveError = "保存采集记录失败：\(message)" }
            }
        }
    }

    func flushCaptureWrites() {
        capturesQueue.sync {}
    }

    func deleteCapture(_ results: [CaptureResult]) {
        capturesQueue.async { [self] in
            let recordIDs = Set(results.map(\.id))
            let archiveID = CaptureArchiveEntry(records: results).id
            let archiveFiles = ["json", "json.gz"].map {
                capturesDirectory.appendingPathComponent(archiveID + "." + $0)
            }
            let archiveExists = archiveFiles.contains { FileManager.default.fileExists(atPath: $0.path) }
            var deletedIDs = Set<String>()
            do {
                var found = false
                for id in recordIDs.sorted() {
                    var removed = false
                    for ext in ["json", "json.gz"] {
                        let file = capturesDirectory.appendingPathComponent(id + "." + ext)
                        if FileManager.default.fileExists(atPath: file.path) {
                            found = true
                            try FileManager.default.removeItem(at: file)
                            removed = true
                        }
                    }
                    if removed { deletedIDs.insert(id) }
                }
                for file in archiveFiles {
                    if FileManager.default.fileExists(atPath: file.path) {
                        found = true
                        try FileManager.default.removeItem(at: file)
                    }
                }
                guard found else { throw CocoaError(.fileNoSuchFile) }
                DispatchQueue.main.async {
                    self.captures.removeAll { recordIDs.contains($0.id) }
                    self.archiveError = nil
                }
            } catch {
                let message = error.localizedDescription
                let removed = archiveExists ? Set<String>() : deletedIDs
                DispatchQueue.main.async {
                    self.captures.removeAll { removed.contains($0.id) }
                    self.archiveError = "删除采集记录失败：\(message)"
                }
            }
        }
    }

    func setCaptureReportOrder(_ order: [String]) {
        captureReportOrder = order
        onCaptureReportOrderChanged?(order)
    }

    func reconnect() { onReconnect?() }
    func setPort(_ index: Int, _ enabled: Bool) {
        onSetPort?(index, enabled)
    }
    func setScene(_ mode: Int) {
        onSetScene?(mode)
    }
    func togglePin() {
        pinned.toggle()
        onPinChanged?(pinned)
    }
    func setPollInterval(_ value: Double) {
        pollInterval = value
        onPollIntervalChanged?(value)
    }
    func setChartSeconds(_ value: Int) {
        chartSeconds = value
        onChartSecondsChanged?(value)
    }
    func setClassicDeviceView(_ value: Bool) {
        classicDeviceView = value
        onDevicePresentationChanged?(value)
    }
    func startCapture() { onStartCapture?(1) }
    func stopCapture() { onStopCapture?() }
    private var history: PowerHistory { device?.history ?? PowerHistory() }
    func chartPoints(_ seconds: Double) -> [PowerPoint] { history.snapshot(seconds) }
    // 实时历史逐轮记录成功与缺读；nil/断开点负责切断积分，不用等待时长猜测缺测。
    func chartCumulative(_ port: Int) -> [CaptureOutputPoint] {
        history.cumulativeOutput(port: port, maximumGap: .infinity)
    }
    func chartStatistics(port: Int, in range: ClosedRange<Double>?, seconds: Double) -> CaptureStatistics {
        let interval = range ?? (PowerHistory.now - seconds...PowerHistory.now)
        return history.statistics(port: port, in: interval, maximumGap: .infinity)
    }
    static let spanChoices = [60, 300, 900, 1800]
    static func spanLabel(_ seconds: Int) -> String { "\(seconds / 60) 分钟" }
    var captureHeadline: String? {
        guard let stats = captureStats, let start = captureStartedAt else { return nil }
        return "\(CaptureResult.duration(Date().timeIntervalSince(start))) · \(String(format: "%.3f", stats.energyWh)) Wh"
    }
}

struct DeviceSelectionMenu: View {
    @ObservedObject var model: PanelModel

    var body: some View {
        Menu {
            ForEach(model.devices) { choice in
                Button {
                    model.onSelectDevice?(choice.id)
                } label: {
                    Label("\(choice.profile.label) · \(choice.status)",
                          systemImage: choice.id == model.deviceAddress ? "checkmark" : "powerplug.portrait")
                }
            }
            if let device = model.device {
                Divider()
                Button("重新配对这台…") { model.onPair?() }
                Button("改名…") { model.onRenameDevice?() }
                Button(device.profile.enabled ? "停用这台" : "启用这台") { model.onToggleDevice?() }
                Button("忘记这台…", role: .destructive) { model.onForgetDevice?() }
            }
            Button("添加设备…") { model.onAddDevice?() }
        } label: {
            Label(model.device?.profile.shortLabel ?? "选择设备", systemImage: "powerplug.portrait")
                .lineLimit(1)
        }
        .menuStyle(.borderlessButton)
        .accessibilityLabel("设备：\(model.device?.profile.label ?? "未配对")")
    }
}

enum Theme {
    static let small: Font = .system(size: 13)
    static let medium: Font = .system(size: 16)
    static let large: Font = .system(size: 24)
    static let fg = Color.primary
    static let dim = Color.secondary
    static let card = Color.primary.opacity(0.035)
    static let content = Color(nsColor: .windowBackgroundColor).opacity(0.12)
    static let cardOn = Color.primary.opacity(0.08)
    static let border = Color.primary.opacity(0.07)
    static let ok = Color.green
    static let bad = Color.red
    static let portColors: [Color] = [Color(red: 0.23, green: 0.48, blue: 0.85),
                                      Color(red: 0.12, green: 0.59, blue: 0.53),
                                      Color(red: 0.78, green: 0.48, blue: 0.18),
                                      Color(red: 0.57, green: 0.43, blue: 0.76)]
    static func color(_ value: RGB) -> Color { Color(red: value.r, green: value.g, blue: value.b) }
}

enum DashboardPresentation: Equatable {
    case monitor, mode, preview

    static let transitionDuration = 0.16
    static let animation = Animation.timingCurve(1.0 / 3, 0, 2.0 / 3, 1, duration: transitionDuration)
}

struct PanelView: View {
    @ObservedObject var model: PanelModel
    @ObservedObject var discovery: WizardModel
    var compact = true
    var fixedCompactWidth = true
    var availableWidth: CGFloat = 378
    @ViewState private var expandedPort: Int?
    @ViewState private var selectedPort = 1
    @ViewState private var showAllPorts = false
    @ViewState private var presentation = DashboardPresentation.monitor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var snap: DeviceSnapshot { model.snapshot }
    private var paired: Bool { !model.deviceAddress.isEmpty }
    private var selectingMode: Bool { presentation == .mode }
    private var selectingPreview: Bool { presentation == .preview }

    private var powerReadout: some View {
        HStack(alignment: .firstTextBaseline, spacing: 7) {
            Text("实时总输出")
                .font(Theme.small.weight(.medium)).foregroundStyle(.secondary)
            Spacer()
            Text(snap.connected ? WattStyle.format(snap.totalWatts) : "—")
                .font(Theme.large.weight(.semibold))
                .monospacedDigit().contentTransition(.numericText())
                .foregroundStyle(Theme.color(snap.totalColor))
            Text("W").font(Theme.medium).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 14).padding(.vertical, 11)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 12))
    }

    var body: some View {
        Group {
            if fixedCompactWidth { compactPanel.frame(width: 378) } else { dashboardPanel }
        }
        .tint(.blue)
        .font(Theme.small)
    }

    private var compactPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                DeviceSelectionMenu(model: model).font(Theme.medium.weight(.semibold))
                Spacer()
                ConnectionBadge(connected: snap.connected)
            }
            powerReadout
            if !snap.connected { connectionBanner(compact: true) }
            VStack(spacing: 0) {
                ForEach(snap.ports, id: \.index) { port in
                    PortMonitorRow(model: model, port: port, expanded: expandedPort == port.index, compact: true) {
                        expandedPort = expandedPort == port.index ? nil : port.index
                    }
                    if port.index != 4 { Divider() }
                }
            }
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: expandedPort)
            if snap.pairMerged {
                Text("C3 与 A 共用读数，合计计入一次。").font(Theme.small).foregroundStyle(.secondary)
            }
            chartSection(compact: true)
            captureBanner(compact: true)
            if let feedback = model.portFeedback { Text(feedback).foregroundStyle(.secondary) }
            if let error = model.error { Text(error).font(Theme.small).foregroundStyle(.red) }
            compactActions
        }
        .padding(20)
    }

    private var dashboardPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            dashboardHeader
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if !snap.connected { connectionBanner(compact: false) }
                    entitySection
                    if selectingMode {
                        ModeSelectionCards(model: model)
                            .transition(.opacity)
                    } else if !selectingPreview {
                        chartSection(compact: false)
                            .transition(.opacity)
                    }
                    if !selectingPreview {
                        captureBanner(compact: false)
                            .transition(.opacity)
                    }
                    if let feedback = model.portFeedback { Text(feedback).foregroundStyle(.secondary) }
                    if let error = model.error { Text(error).font(Theme.medium).foregroundStyle(.red) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .onChange(of: selectedPort) { _, _ in showAllPorts = false }
    }

    private var dashboardHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(selectingMode ? "充电模式" : selectingPreview ? "设备预览" : model.device?.profile.shortLabel ?? "实时监测")
                .font(Theme.large.weight(.semibold))
                .lineLimit(1)
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
            if !compact { ConnectionBadge(connected: snap.connected).frame(width: 98, height: 30) }
            HStack(spacing: 12) {
                modeEntry
                sceneAction
            }
            .frame(width: 234, height: 30, alignment: .trailing)
            .fixedSize(horizontal: true, vertical: false)
        }
        .frame(height: 54)
        .transaction { $0.animation = nil }
    }

    private var sceneAction: some View {
        Button {
            changeScene(to: selectingPreview ? .monitor : .preview)
        } label: {
            HStack(spacing: 4) {
                Image(systemName: selectingPreview ? "chevron.left" : "arrow.up.left.and.arrow.down.right")
                    .frame(width: 14)
                Text(selectingPreview ? "返回监测" : "展开预览")
            }
            .font(Theme.small.weight(.medium))
            .fixedSize()
            .frame(width: 100, height: 30)
            .background(Theme.card, in: Capsule())
            .overlay(Capsule().stroke(Theme.border, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(width: 100, height: 30)
        .accessibilityLabel(selectingPreview ? "返回监测" : "展开预览")
    }

    private var entitySection: some View {
        let horizontal = !compact && !selectingMode && !selectingPreview
        let layout = compact || selectingMode || selectingPreview
            ? AnyLayout(VStackLayout(spacing: 20))
            : AnyLayout(HStackLayout(alignment: .center, spacing: 16))
        return VStack(spacing: 5) {
            layout {
                DeviceEntityView(snapshot: snap, selectedPort: $selectedPort, modeEmphasis: selectingMode,
                                 previewMode: selectingPreview, classicDeviceView: model.classicDeviceView)
                    .frame(maxWidth: selectingMode ? 500 : .infinity)
                    .frame(width: horizontal ? (availableWidth - 16) * 0.58 : nil)
                    .frame(height: selectingMode ? 330 : selectingPreview ? 470 : 240)
                if !selectingMode && !selectingPreview {
                    selectedPortDetails.frame(width: horizontal ? (availableWidth - 16) * 0.42 : nil)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var selectedPortDetails: some View {
        PortInspectorView(model: model, portIndex: selectedPort)
            .id(selectedPort)
            .transition(.opacity)
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: selectedPort)
    }

    @ViewBuilder
    private func chartSection(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: compact ? 8 : 16) {
            HStack {
                Text("输出趋势").font(compact ? Theme.medium.weight(.medium) : Theme.large.weight(.semibold))
                Spacer()
                Picker("时间范围", selection: Binding(get: { model.chartSeconds }, set: { model.setChartSeconds($0) })) {
                    ForEach(PanelModel.spanChoices, id: \.self) { Text("最近 " + PanelModel.spanLabel($0)).tag($0) }
                }
                .pickerStyle(.menu).labelsHidden().fixedSize().controlSize(.small)
            }
            PowerChartView(model: model, compact: compact, focusedPort: showAllPorts || compact ? nil : selectedPort) { port in
                if let port { selectedPort = port; showAllPorts = false } else { showAllPorts = true }
            }.id(model.deviceAddress).frame(height: compact ? 90 : nil)
        }
        .padding(.vertical, compact ? 0 : 4)
    }

    private var modeEntry: some View {
        Button { changeScene(to: selectingMode ? .monitor : .mode) } label: {
            HStack(spacing: 6) {
                if selectingMode {
                    Image(systemName: "chevron.left")
                    Text("返回监测")
                } else {
                    Label(snap.connected ? SceneMode.name(snap.sceneMode) : "充电模式", systemImage: "slider.horizontal.3")
                    Image(systemName: "chevron.right").font(Theme.small)
                }
            }
            .font(Theme.small.weight(.medium))
            .lineLimit(1)
            .frame(width: 122, height: 30, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(selectingMode ? "返回监测" : "打开充电模式选择")
    }

    private func changeScene(to next: DashboardPresentation) {
        withAnimation(reduceMotion ? nil : DashboardPresentation.animation) {
            presentation = next
        }
    }

    @ViewBuilder
    private func connectionBanner(compact: Bool) -> some View {
        let message = snap.error ?? (paired ? snap.status : discovery.scanError ?? (discovery.scanning
            ? "正在发现附近设备…"
            : discovery.nearby.contains(where: \.isCuktechCharger)
                ? "已发现充电器，使用米家完成配对。"
                : "首次配对后，即可读取实时端口与功率数据。"))
        HStack(spacing: 12) {
            Image(systemName: "info.circle.fill").foregroundStyle(.orange)
            Text(message).font(compact ? Theme.small : Theme.medium).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            if model.device?.profile.enabled == false {
                Button("启用设备") { model.onToggleDevice?() }.buttonStyle(.glass)
            } else if compact {
                Button(paired ? "重新连接" : "开始配对") {
                    if paired { model.reconnect() } else { model.onPair?() }
                }.buttonStyle(.glassProminent).controlSize(.small)
            } else {
                Button(paired ? "重新连接" : "配对充电器") {
                    if paired { model.reconnect() } else { model.onPair?() }
                }.buttonStyle(.borderedProminent)
            }
        }
        .padding(compact ? 0 : 16)
        .background {
            if !compact { RoundedRectangle(cornerRadius: 14).fill(Theme.card) }
        }
        .overlay {
            if !compact { RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1) }
        }
    }

    @ViewBuilder
    private func captureBanner(compact: Bool) -> some View {
        if let capture = model.captureHeadline {
            HStack(spacing: 12) {
                Label(capture, systemImage: "record.circle.fill").foregroundStyle(.red)
                Spacer(minLength: 8)
            }
            .font(compact ? Theme.small : Theme.medium)
            .padding(compact ? 10 : 14)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 13))
        }
    }

    private var compactActions: some View {
        GlassEffectContainer(spacing: 8) {
            HStack(spacing: 8) {
                Menu {
                    Picker("读取间隔", selection: Binding(get: { model.pollInterval }, set: { model.setPollInterval($0) })) {
                        ForEach([1.0, 2, 3, 5, 10], id: \.self) { Text("每 \(Int($0)) 秒").tag($0) }
                    }
                    Divider()
                    Button("关于 \(BuildInfo.appName)") { model.onShowAbout?() }
                } label: { Label("每 \(Int(model.pollInterval)) 秒", systemImage: "clock") }
                .menuStyle(.borderlessButton).fixedSize()
                Spacer()
                Button { model.togglePin() } label: { Image(systemName: model.pinned ? "pin.fill" : "pin") }
                    .help(model.pinned ? "取消固定，点外收起" : "固定菜单栏面板")
                    .accessibilityLabel(model.pinned ? "取消固定面板" : "固定面板")
                Button { model.onShowSettings?() } label: { Image(systemName: "gearshape") }
                    .help("设备设置").accessibilityLabel("设备设置")
                Button { model.onShowDashboard?() } label: { Image(systemName: "arrow.up.left.and.arrow.down.right") }
                    .help("打开独立监测窗口").accessibilityLabel("打开独立监测窗口")
            }
            .buttonStyle(.glass).controlSize(.small)
        }
    }

}

final class PanelController: NSObject, NSPopoverDelegate {
    let model = PanelModel()
    private var popover: NSPopover?
    private var button: NSStatusBarButton?

    override init() {
        super.init()
        model.onPinChanged = { [weak self] pinned in
            self?.popover?.behavior = pinned ? .applicationDefined : .transient
        }
    }
    func toggle(relativeTo button: NSStatusBarButton?) {
        if popover?.isShown == true { close() } else { show(relativeTo: button) }
    }
    func show(relativeTo button: NSStatusBarButton?) {
        guard let button else { return }
        self.button = button
        if popover == nil {
            let pop = NSPopover()
            pop.delegate = self
            pop.contentViewController = NSHostingController(rootView: PanelView(model: model, discovery: WizardController.shared.model))
            popover = pop
        }
        popover?.behavior = model.pinned ? .applicationDefined : .transient
        popover?.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover?.contentViewController?.view.window?.level = model.alwaysOnTop ? .floating : .normal
    }
    func close() { popover?.performClose(nil) }
    func setAlwaysOnTop(_ value: Bool) {
        model.alwaysOnTop = value
        popover?.contentViewController?.view.window?.level = value ? .floating : .normal
    }
}
#endif
