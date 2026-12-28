#if os(macOS)
import AppKit
import SwiftUI
import CuktechCore

private struct OutputSummaryCacheKey: Equatable {
    let deviceID: String
    let historyRevision: UUID
    let seconds: Int
    let windowEnd: Int
}

struct UndoableArchiveDeletion: Equatable, Identifiable {
    let id: String
    let label: String
}

final class PanelModel: ObservableObject {
    @Published var device: TrayDevice?
    @Published var devices: [DeviceChoice] = []
    @Published var snapshot = DeviceSnapshot()
    @Published var busy = false
    @Published var error: String?
    @Published var portFeedback: String?
    @Published var pinned = false
    @Published var alwaysOnTop = false
    @Published var monitorVisible = false
    @Published var popoverVisible = false
    var hasVisiblePanel: Bool { monitorVisible || popoverVisible }
    @Published var pollInterval = 2.0
    @Published var chartSeconds = 300
    @Published var chartVisiblePorts: Set<Int>?
    @Published var chartMetric = LiveMetric.power
    @Published var chartSelectedRange: ClosedRange<Double>?
    @Published var deviceViewpoint = ChargerViewpoint.front
    @Published var devicePoseRequest = 0
    @Published var classicDeviceView = false
    @Published var selectedPort: Int?
    @Published var capturePort: Int?
    var captureStatsByPort: [CaptureAccumulator]? { device?.captureStatsByPort }
    var capturePeakPower: Double? { device?.capturePeakPower }
    var captureEnergyWh: Double? {
        guard let stats = captureStatsByPort, stats.contains(where: \.hasAnyData) else { return nil }
        return stats.reduce(0) { $0 + $1.energyWh }
    }
    @Published var captureStartedAt: Date?
    weak var chargerMetalView: ChargerMetalView?
    @Published var deviceAddress = ""
    @Published var archiveSummaries: [CaptureArchiveSummary] = []
    @Published var archiveError: String?
    @Published var captureReportOrder: [String] = []
    @Published var undoableDeletion: UndoableArchiveDeletion?
    @Published var availableUpdate: UpdateChecker.Release?

    var onReconnect: (() -> Void)?
    var onSetPort: ((Int, Bool) -> Void)?
    var onSetScene: ((Int) -> Void)?
    var onQuit: (() -> Void)?
    var onPinChanged: ((Bool) -> Void)?
    var onShowAbout: (() -> Void)?
    var onShowUpdateNotice: (() -> Void)?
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
    private let captureArchiveStore = CaptureArchiveStore()
    private var archiveSummariesLoaded = false
    private var pendingArchiveDeletion: (entry: CaptureArchiveEntry, task: Task<Void, Never>)?
    private var chartProjectionCache = PowerChartProjectionCache()
    private var outputSummaryCache: (key: OutputSummaryCacheKey, summary: OutputSummary)?
    private typealias AxisState = (device: String?, seconds: Int, metric: LiveMetric,
                                 ports: [Int], revision: Int, projectionTime: Double,
                                 historyRevision: UUID, axis: PowerAxis,
                                 candidate: PowerAxis?, stableSince: Double?, lastExpansionTime: Double)
    private var chartAxisCache: [LiveMetric: AxisState] = [:]
    private var chartAxisRevision = 0

    init() {}

    func refreshSnapshot() {
        if let latest = device?.snapshot, snapshot != latest { snapshot = latest }
    }

    func loadCaptureSummaries() {
        guard !archiveSummariesLoaded else { return }
        captureArchiveStore.loadSummaries { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let loaded):
                let pendingIDs = Set(self.pendingArchiveDeletion?.entry.records.map(\.id) ?? [])
                var summaries = Dictionary(uniqueKeysWithValues: loaded.summaries.filter { !pendingIDs.contains($0.id) }.map { ($0.id, $0) })
                for summary in self.archiveSummaries where !pendingIDs.contains(summary.id) {
                    summaries[summary.id] = summary
                }
                self.archiveSummaries = summaries.values.sorted { $0.startedAt > $1.startedAt }
                self.archiveError = loaded.unreadable == 0 ? nil : "\(loaded.unreadable) 个采集文件无法读取，原文件已保留。"
                self.archiveSummariesLoaded = true
            case .failure(let error):
                self.archiveError = "读取采集记录失败：\(error.localizedDescription)"
            }
        }
    }

    func saveCaptures(_ records: [CaptureResult], onSaved: @escaping () -> Void) {
        captureArchiveStore.save(records) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let saved):
                let ids = Set(saved.map(\.id))
                self.archiveSummaries = saved + self.archiveSummaries.filter { !ids.contains($0.id) }
                self.archiveError = nil
                onSaved()
            case .failure(let error):
                self.archiveError = "保存采集记录失败：\(error.localizedDescription)"
            }
        }
    }

    func loadCaptureGroup(_ id: String, completion: @escaping (Result<[CaptureResult], Error>) -> Void) {
        captureArchiveStore.loadGroup(id, completion)
    }

    func deleteCapture(_ summaries: [CaptureArchiveSummary]) {
        captureArchiveStore.delete(summaries) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let ids):
                self.archiveSummaries.removeAll { ids.contains($0.id) }
                self.archiveError = nil
            case .failure(let error):
                self.archiveError = "删除采集记录失败：\(error.localizedDescription)"
            }
        }
    }

    func quickDeleteCapture(_ entry: CaptureArchiveEntry) {
        commitPendingArchiveDeletion()
        let ids = Set(entry.records.map(\.id))
        archiveSummaries.removeAll { ids.contains($0.id) }
        undoableDeletion = UndoableArchiveDeletion(id: entry.id, label: entry.timeRange)
        let task = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            self?.commitPendingArchiveDeletion()
        }
        pendingArchiveDeletion = (entry, task)
    }

    @discardableResult
    func undoQuickDeleteCapture() -> String? {
        guard let pending = pendingArchiveDeletion else { return nil }
        pending.task.cancel()
        pendingArchiveDeletion = nil
        undoableDeletion = nil
        var summaries = Dictionary(uniqueKeysWithValues: archiveSummaries.map { ($0.id, $0) })
        for record in pending.entry.records {
            summaries[record.id] = record
        }
        archiveSummaries = summaries.values.sorted { $0.startedAt > $1.startedAt }
        return pending.entry.id
    }

    func commitPendingArchiveDeletion() {
        guard let pending = pendingArchiveDeletion else { return }
        pending.task.cancel()
        pendingArchiveDeletion = nil
        undoableDeletion = nil
        deleteCapture(pending.entry.records)
    }

    func flushCaptureWrites() {
        commitPendingArchiveDeletion()
        captureArchiveStore.flush()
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
        chartSelectedRange = nil
        chartAxisRevision += 1
        onChartSecondsChanged?(value)
    }
    func setChartMetric(_ value: LiveMetric) {
        chartMetric = value
        chartSelectedRange = nil
        chartAxisRevision += 1
    }
    func toggleChartPort(_ port: Int?) {
        guard let port else {
            chartVisiblePorts = nil
            chartAxisRevision += 1
            return
        }
        var visible = chartVisiblePorts ?? Set(0..<4)
        if !visible.insert(port).inserted { visible.remove(port) }
        chartVisiblePorts = visible
        chartAxisRevision += 1
    }
    func setDeviceViewpoint(_ value: ChargerViewpoint, animated: Bool) {
        deviceViewpoint = value
        devicePoseRequest += 1
        chargerMetalView?.setViewpoint(value, request: devicePoseRequest, animated: animated)
    }
    func setClassicDeviceView(_ value: Bool) {
        classicDeviceView = value
        onDevicePresentationChanged?(value)
    }
    func displayPortName(_ index: Int) -> String {
        device?.profile.displayPortName(index) ?? PortData.portName(index)
    }
    func archivePortName(_ index: Int, address: String?, fallback: String) -> String {
        Self.archiveProfile(in: devices, address: address)?.displayPortName(index) ?? fallback
    }
    static func archiveProfile(in devices: [DeviceChoice], address: String?) -> DeviceProfile? {
        devices.first { $0.id == address }?.profile
    }
    var detailPort: Int {
        selectedPort ?? snapshot.ports.first { $0.enabled && $0.hasData && !$0.idle && !snapshot.isMergedPassenger($0) }?.index ?? 1
    }
    func startCapture(port: Int? = nil) { onStartCapture?(port ?? detailPort) }
    func stopCapture() { onStopCapture?() }
    private var history: PowerHistory { device?.history ?? PowerHistory() }

    func outputSummary(seconds: Int) -> OutputSummary {
        guard let device else { return .empty }
        let now = PowerHistory.now
        let key = OutputSummaryCacheKey(deviceID: device.profile.id,
                                        historyRevision: device.history.contentRevision, seconds: seconds,
                                        windowEnd: Int(now))
        if let cached = outputSummaryCache, cached.key == key { return cached.summary }
        let range = (now - Double(seconds))...now
        let statistics = device.history.outputSummaryStatistics(in: range)
        let hasSamples = statistics.sampleCount > 0
        let summary = OutputSummary(peakPower: statistics.peakPower,
                                    averagePower: hasSamples && statistics.effectiveSeconds > 0
                                        ? statistics.energyWh * 3600 / statistics.effectiveSeconds : nil,
                                    energyWh: hasSamples ? statistics.energyWh : nil)
        outputSummaryCache = (key, summary)
        return summary
    }

    func chartProjection(metrics: Set<Int> = Set(0..<5), ports: Set<Int> = Set(0..<4),
                         at now: Double = PowerHistory.now) -> PowerChartProjection {
        chartProjectionCache.projection(for: history, deviceID: device?.profile.id,
                                        seconds: chartSeconds, metrics: metrics, ports: ports, at: now)
    }
    func chartAxis(for projection: PowerChartProjection, metric: LiveMetric, ports: [Int]) -> PowerAxis {
        let deviceID = device?.profile.id
        if let cached = chartAxisCache[metric], cached.device == deviceID,
           cached.seconds == chartSeconds, cached.metric == metric,
           cached.ports == ports, cached.revision == chartAxisRevision,
           cached.projectionTime == projection.now, cached.historyRevision == projection.contentRevision {
            return cached.axis
        }
        let candidate = PowerAxis(tracks: projection.readings[metric.index], ports: ports,
                                  window: (projection.now - Double(chartSeconds))...projection.now,
                                  minimumRange: metric.minimumRange) { ($0.time, $0.value) }
        if let cached = chartAxisCache[metric], cached.device == deviceID,
           cached.seconds == chartSeconds, cached.metric == metric,
           cached.ports == ports, cached.revision == chartAxisRevision {
            var axis = cached.axis
            var pending = cached.candidate
            var stableSince = cached.stableSince
            var lastExpansionTime = cached.lastExpansionTime
            let expands = candidate.lower < axis.lower || candidate.upper > axis.upper
            if expands {
                axis = candidate
                pending = nil
                stableSince = nil
                lastExpansionTime = projection.now
            } else if chartSelectedRange == nil {
                let oldSpan = max(axis.upper - axis.lower, metric.minimumRange)
                let candidateSpan = max(candidate.upper - candidate.lower, metric.minimumRange)
                if candidateSpan <= oldSpan * 0.8 {
                    if stableSince == nil { stableSince = projection.now }
                    pending = candidate
                    if let stableSince, projection.now - max(stableSince, lastExpansionTime) >= 8 {
                        axis = candidate
                        pending = nil
                        self.chartAxisCache[metric] = (deviceID, chartSeconds, metric, ports, chartAxisRevision,
                                               projection.now, projection.contentRevision, axis, pending, nil,
                                               lastExpansionTime)
                        return axis
                    }
                } else {
                    pending = nil
                    stableSince = nil
                }
            } else {
                pending = nil
                stableSince = nil
            }
            chartAxisCache[metric] = (deviceID, chartSeconds, metric, ports, chartAxisRevision,
                               projection.now, projection.contentRevision, axis, pending, stableSince,
                               lastExpansionTime)
            return axis
        }
        chartAxisCache[metric] = (deviceID, chartSeconds, metric, ports, chartAxisRevision,
                           projection.now, projection.contentRevision, candidate, nil, nil, projection.now)
        return candidate
    }
    func logHistorySamplingSummary() {
        guard let device else { return }
        let projection = chartProjectionCache.projection(for: device.history, deviceID: device.profile.id,
                                                         seconds: 1800)
        let formatter = ISO8601DateFormatter()
        let summary = (0..<4).map { port -> String in
            let readings = projection.readings[0][port]
            var span = 0.0
            var maximumInterval: Double?
            var maximumContinuousInterval: Double?
            var segments = Set<Int>()
            if let first = readings.first, let last = readings.last {
                span = last.time - first.time
                for (previous, reading) in zip(readings, readings.dropFirst()) {
                    let interval = reading.time - previous.time
                    maximumInterval = max(maximumInterval ?? interval, interval)
                    if previous.segment == reading.segment {
                        maximumContinuousInterval = max(maximumContinuousInterval ?? interval, interval)
                    }
                }
            }
            for reading in readings { segments.insert(reading.segment) }
            let interval = maximumInterval.map { String(format: "%.3f", $0) } ?? "n/a"
            let continuous = maximumContinuousInterval.map { String(format: "%.3f", $0) } ?? "n/a"
            let breaks = projection.boundaryCounts[port]
            let first = readings.first.map { formatter.string(from: $0.wallTime) } ?? "n/a"
            let latest = readings.last.map { formatter.string(from: $0.wallTime) } ?? "n/a"
            return "\(PortData.portName(port + 1)) count=\(readings.count) span=\(String(format: "%.1f", span))s maxInterval=\(interval)s maxContinuous=\(continuous)s segments=\(segments.count) missing=\(breaks[0]) disconnected=\(breaks[1]) shared=\(breaks[2]) first=\(first) latest=\(latest)"
        }.joined(separator: "; ")
        let logger = LogFile(url: AppSettings.logURL)
        logger.write("[history] live Bluetooth history: \(summary)")
        logger.flush()
    }
    func clearChartProjection() {
        guard !hasVisiblePanel else { return }
        chartProjectionCache.clear()
        outputSummaryCache = nil
        chartAxisCache.removeAll()
    }
    static let spanChoices = [60, 300, 900, 1800]
    static func spanLabel(_ seconds: Int) -> String { "\(seconds / 60) 分钟" }
    var captureHeadline: String? {
        guard let start = captureStartedAt else { return nil }
        let energy = captureEnergyWh.map { String(format: "%.2f Wh", $0) } ?? "—"
        return "四口采集 · \(CaptureResult.duration(Date().timeIntervalSince(start))) · \(energy)"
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
            Label(model.devices.count > 1 ? (model.device?.profile.shortLabel ?? "选择设备")
                  : (model.device?.profile.displayName ?? "选择设备"), systemImage: "powerplug.portrait")
                .lineLimit(1)
                .truncationMode(.middle)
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

    static let transitionDuration = 0.38
    static let animation = Animation.timingCurve(1.0 / 3, 0, 2.0 / 3, 1, duration: transitionDuration)
}

struct DevicePresentationState: Equatable {
    var modeProgress: CGFloat
    var previewProgress: CGFloat
    var monitorProgress: CGFloat

    static let monitorScale: CGFloat = 1
    static let modeScale: CGFloat = 1.22
    static let previewScale: CGFloat = 1.38

    init(modeProgress: CGFloat, previewProgress: CGFloat) {
        let mode = max(0, modeProgress)
        let preview = max(0, previewProgress)
        let total = mode + preview
        let divisor = max(1, total)
        self.modeProgress = mode / divisor
        self.previewProgress = min(1 - self.modeProgress, preview / divisor)
        self.monitorProgress = 1 - (self.modeProgress + self.previewProgress)
    }

    var scale: Float {
        Float(Self.monitorScale + (Self.modeScale - Self.monitorScale) * modeProgress
              + (Self.previewScale - Self.monitorScale) * previewProgress)
    }

    var isAnimating: Bool {
        (modeProgress > 0 && modeProgress < 1) || (previewProgress > 0 && previewProgress < 1)
    }
}

enum DashboardLayoutMetrics {
    static let compactDashboardInset: CGFloat = 12
    static let regularDashboardInset: CGFloat = 28
    static let compactVerticalInset: CGFloat = 10
    static let regularVerticalInset: CGFloat = 14
    static let dashboardHeaderHeight: CGFloat = 34
    static let dashboardSectionSpacing: CGFloat = 12
    static let detailSpacing: CGFloat = 16
    static let entityMinimumWidth: CGFloat = 320
    static let entityMaximumWidth: CGFloat = 560
    static let portMinimumWidth: CGFloat = 96
    static let portMaximumWidth: CGFloat = 125
    static let portWidthFraction: CGFloat = 0.16
    static let portCardScale: CGFloat = 0.92
    static let modelPortSpacing: CGFloat = 12
    static let detailMinimumWidth: CGFloat = 280
    static let detailMaximumWidth: CGFloat = 380
    static let detailWidthFraction: CGFloat = 0.39
    static let monitorMinimumHeight: CGFloat = 240
    static let monitorHeightFraction: CGFloat = 0.48
    static let cameraMaximumHeight: CGFloat = 360
    static var compactWindowBreakpoint: CGFloat {
        entityMinimumWidth + detailSpacing + detailMinimumWidth + regularDashboardInset * 2
    }
}

struct DashboardSceneMetrics {
    let monitorSize: CGSize
    let modeSize: CGSize
    let previewSize: CGSize
    let detailWidth: CGFloat
    let portColumnWidth: CGFloat
    let portCardWidth: CGFloat
    let cameraReferenceSize: CGSize
    let contentHeight: CGFloat

    var canvasSize: CGSize { previewSize }

    init(width: CGFloat, height: CGFloat?, compact: Bool) {
        typealias M = DashboardLayoutMetrics
        let width = max(0, width)
        // Preserve the original camera fit at a given window content width, independent of the new columns.
        let referenceDetail = min(M.detailMaximumWidth, max(M.detailMinimumWidth, width * 0.38))
        let referenceWidth = min(M.entityMaximumWidth, compact ? width : max(0, width - referenceDetail - M.detailSpacing))
        let referenceColumns = max(0, referenceWidth - M.modelPortSpacing)
        let referenceCard = min(referenceColumns, 136, max(104, referenceColumns * 0.26))
        let referenceHeight = compact
            ? min(280, max(200, referenceWidth * 0.70))
            : min(M.cameraMaximumHeight, max(M.monitorMinimumHeight, referenceWidth * 0.73))
        cameraReferenceSize = CGSize(width: referenceColumns - referenceCard, height: referenceHeight)

        let monitorWidth: CGFloat
        portCardWidth = min(referenceColumns, M.portMaximumWidth, max(M.portMinimumWidth, referenceCard * M.portCardScale))
        contentHeight = max(0, (height ?? 0) - M.dashboardSectionSpacing)
        if compact {
            monitorWidth = referenceWidth
            detailWidth = min(width, M.detailMaximumWidth)
            portColumnWidth = portCardWidth
        } else {
            let rowWidth = min(width - M.detailSpacing, M.entityMaximumWidth + M.detailMaximumWidth)
            let columnsWidth = rowWidth - M.modelPortSpacing
            detailWidth = max(M.detailMinimumWidth, rowWidth - M.entityMaximumWidth,
                              columnsWidth * M.detailWidthFraction)
            monitorWidth = rowWidth - detailWidth
            portColumnWidth = max(portCardWidth, columnsWidth * M.portWidthFraction)
        }
        let monitorHeight = compact ? referenceHeight : max(M.monitorMinimumHeight, contentHeight * M.monitorHeightFraction)
        monitorSize = CGSize(width: monitorWidth, height: monitorHeight)
        modeSize = CGSize(width: min(width, 540), height: referenceHeight * 1.16)
        previewSize = CGSize(width: width, height: max(modeSize.height + 36, min(524, height ?? 524)))
    }

    func entitySize(for state: DevicePresentationState) -> CGSize {
        CGSize(width: monitorSize.width * state.monitorProgress + modeSize.width * state.modeProgress
               + previewSize.width * state.previewProgress,
               height: monitorSize.height * state.monitorProgress + modeSize.height * state.modeProgress
               + previewSize.height * state.previewProgress)
    }
}

private struct DashboardResolvedLayout {
    let width: CGFloat
    let monitorWidth: CGFloat
    let monitorEntityHeight: CGFloat
    let detailWidth: CGFloat
    let monitorStageHeight: CGFloat
    let monitorDetailY: CGFloat
    let stageHeight: CGFloat
    let trendHeight: CGFloat
}

// One interpolated vector drives placement and visible content, including reversals.
private struct DashboardTransition<Content: View>: View, Animatable {
    var mode: CGFloat
    var preview: CGFloat
    let render: (DevicePresentationState) -> Content

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(mode, preview) }
        set { mode = newValue.first; preview = newValue.second }
    }

    var body: some View {
        render(DevicePresentationState(modeProgress: mode, previewProgress: preview))
    }
}

private struct DashboardSceneLayout: Layout {
    var presentationState: DevicePresentationState
    var metrics: DashboardSceneMetrics
    var compact: Bool
    var availableWidth: CGFloat
    var availableHeight: CGFloat?
    private static var lastDiagnosticKey = ""
    private static let diagnosticLog = LogFile(url: AppSettings.logURL)

    private var progress: (mode: CGFloat, preview: CGFloat, monitor: CGFloat) {
        (presentationState.modeProgress, presentationState.previewProgress, presentationState.monitorProgress)
    }

    private func dimensions(_ proposal: ProposedViewSize, _ subviews: Subviews) -> DashboardResolvedLayout {
        let width = max(0, proposal.width ?? availableWidth)
        let progress = self.progress
        let detailWidth = metrics.detailWidth
        let monitorWidth = metrics.monitorSize.width
        let monitorEntityHeight = metrics.monitorSize.height
        let modeHeight = metrics.modeSize.height
        let previewHeight = metrics.previewSize.height
        let detailHeight = subviews[1].sizeThatFits(.init(width: detailWidth, height: nil)).height
        let monitorStageHeight = compact
            ? monitorEntityHeight + DashboardLayoutMetrics.detailSpacing + detailHeight
            : max(monitorEntityHeight, detailHeight)
        let monitorDetailY = compact
            ? monitorEntityHeight + DashboardLayoutMetrics.detailSpacing
            : monitorStageHeight / 2
        let stageHeight = monitorStageHeight * progress.monitor + modeHeight * progress.mode + previewHeight * progress.preview
        let trendMinimum = subviews[2].sizeThatFits(.init(width: width, height: nil)).height
        let trendHeight = max(trendMinimum, metrics.contentHeight - monitorStageHeight)
        return DashboardResolvedLayout(width: width, monitorWidth: monitorWidth,
                                       monitorEntityHeight: monitorEntityHeight,
                                       detailWidth: detailWidth,
                                       monitorStageHeight: monitorStageHeight,
                                       monitorDetailY: monitorDetailY, stageHeight: stageHeight,
                                       trendHeight: trendHeight)
    }

    private func logDiagnostics(_ layout: DashboardResolvedLayout,
                                progress: (mode: CGFloat, preview: CGFloat, monitor: CGFloat)) {
        guard progress.monitor == 1 || progress.mode == 1 || progress.preview == 1 else { return }
        let state = progress.monitor == 1 ? "monitor" : progress.mode == 1 ? "mode" : "preview"
        let windowSize = NSApp.keyWindow?.frame.size ?? .zero
        guard windowSize.width > 0, windowSize.height > 0,
              layout.width > 0, layout.monitorWidth > 0 else { return }
        let key = String(format: "%.1f|%.1f|%.1f|%.1f|%.1f|%.1f|%@",
                         windowSize.width, windowSize.height, layout.width,
                         layout.monitorWidth, layout.monitorEntityHeight, layout.detailWidth, state)
        guard key != Self.lastDiagnosticKey else { return }
        Self.lastDiagnosticKey = key
        Self.diagnosticLog.write("[layout] windowWidthPt=\(windowSize.width) windowHeightPt=\(windowSize.height) contentWidthPt=\(layout.width) contentHeightPt=\(availableHeight ?? 0) entityGroupWidthPt=\(layout.monitorWidth) entityGroupHeightPt=\(layout.monitorEntityHeight) modelViewportWidthPt=\(metrics.canvasSize.width) modelViewportHeightPt=\(metrics.canvasSize.height) portCardWidthPt=\(metrics.portCardWidth) detailWidthPt=\(layout.detailWidth) page=\(state)")
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let layout = dimensions(proposal, subviews)
        let progress = self.progress
        logDiagnostics(layout, progress: progress)
        let contentProposal = ProposedViewSize(width: layout.width, height: nil)
        let modeHeight = progress.mode > 0 ? subviews[3].sizeThatFits(contentProposal).height : 0
        let contentHeight = layout.trendHeight * progress.monitor + modeHeight * progress.mode
        let spacing = DashboardLayoutMetrics.dashboardSectionSpacing * (1 - progress.preview)
        return CGSize(width: layout.width, height: layout.stageHeight + spacing + contentHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let layout = dimensions(proposal, subviews)
        let progress = self.progress
        logDiagnostics(layout, progress: progress)
        let expanded = 1 - progress.monitor
        let monitorOffset = (layout.width - layout.monitorWidth - DashboardLayoutMetrics.detailSpacing - layout.detailWidth) / 2
        let entityX = compact ? layout.width / 2
            : (monitorOffset + layout.monitorWidth / 2) * progress.monitor + layout.width / 2 * expanded
        let monitorEntityY = compact ? layout.monitorEntityHeight / 2 : layout.monitorStageHeight / 2
        let entityY = monitorEntityY * progress.monitor + layout.stageHeight / 2 * expanded
        subviews[0].place(at: CGPoint(x: bounds.minX + entityX, y: bounds.minY + entityY),
                          anchor: .center, proposal: .init(width: metrics.canvasSize.width,
                                                          height: metrics.canvasSize.height))
        let detailX = compact ? (layout.width - layout.detailWidth) / 2
            : monitorOffset + layout.monitorWidth + DashboardLayoutMetrics.detailSpacing
        let detailY = layout.monitorDetailY * progress.monitor + layout.stageHeight / 2 * expanded
        subviews[1].place(at: CGPoint(x: bounds.minX + detailX + 24 * expanded, y: bounds.minY + detailY),
                          anchor: compact ? .topLeading : .leading,
                          proposal: .init(width: layout.detailWidth, height: nil))
        let contentY = bounds.minY + layout.stageHeight + DashboardLayoutMetrics.dashboardSectionSpacing * (1 - progress.preview)
        for index in subviews.indices.dropFirst(2) {
            let offset = index == 2 ? 18 * expanded : 18 * (1 - progress.mode)
            subviews[index].place(at: CGPoint(x: bounds.minX, y: contentY + offset),
                                  anchor: .topLeading,
                                  proposal: .init(width: layout.width, height: index == 2 ? layout.trendHeight : nil))
        }
    }
}

struct PanelView: View {
    @ObservedObject var model: PanelModel
    @ObservedObject var discovery: WizardModel
    var compact = true
    var fixedCompactWidth = true
    var availableWidth: CGFloat = 378
    var availableHeight: CGFloat?
    @ViewState private var expandedPort: Int?
    @ViewState private var showTrend = false
    @ViewState private var panelRevealed = false
    private var selectedPort: Int { model.detailPort }
    @ViewState private var presentation = DashboardPresentation.monitor
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var snap: DeviceSnapshot { model.snapshot }
    private var paired: Bool { !model.deviceAddress.isEmpty }
    private var selectingMode: Bool { presentation == .mode }
    private var selectingPreview: Bool { presentation == .preview }

    private var powerReadout: some View {
        let total = snap.measuredTotalWatts
        let ports = snap.ports.filter { $0.enabled && $0.hasData && !$0.idle && $0.watts > 0 && !snap.isMergedPassenger($0) }
        return HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(compact ? "整机" : "整机实时功率").foregroundStyle(.secondary).fixedSize()
            Text(total.map(WattStyle.text) ?? "—")
                .font(.system(size: compact ? 23 : 28, weight: .semibold))
                .foregroundStyle((total ?? 0) > 0 ? Color.primary : .secondary)
                .monospacedDigit().contentTransition(.numericText()).lineLimit(1).minimumScaleFactor(0.7)
                .layoutPriority(1)
            if !compact || fixedCompactWidth {
                if fixedCompactWidth { Spacer(minLength: 0) }
                if let total {
                    Text(total == 0 ? "当前无输出" : ports.map { snap.rowName($0) }.joined(separator: " · ") + " 输出中")
                        .foregroundStyle(.secondary).lineLimit(1)
                } else if snap.connected {
                    Text(snap.ports.contains(where: \.enabled) ? "等待完整读数" : "端口已关闭").foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        Group {
            if fixedCompactWidth { compactPanel.frame(width: 378) } else { dashboardPanel }
        }
        .font(Theme.small)
    }

    private var compactPanel: some View {
        let springAnim: Animation? = reduceMotion ? nil : .spring(response: 0.30, dampingFraction: 0.85)
        let total = snap.measuredTotalWatts
        let activePorts = snap.ports.filter { $0.enabled && $0.hasData && !$0.idle && $0.watts > 0.05 && !snap.isMergedPassenger($0) }
        let activePortSet = Set(activePorts.map(\.index))
        let trendSummary = model.outputSummary(seconds: model.chartSeconds)

        return VStack(alignment: .leading, spacing: 11) {
            // Layer 1: Hero Card
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 10) {
                    ChargerThumbnailView(activePorts: activePortSet, width: 34, height: 46)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            DeviceSelectionMenu(model: model).font(Theme.medium.weight(.semibold))
                            Spacer(minLength: 4)
                            ConnectionBadge(connected: snap.connected)
                        }
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(total.map(WattStyle.text) ?? "—")
                                .font(.system(size: 26, weight: .semibold))
                                .foregroundStyle((total ?? 0) > 0.05 ? Color.primary : .secondary)
                                .monospacedDigit().contentTransition(.numericText())
                                .lineLimit(1).minimumScaleFactor(0.75)
                            Spacer(minLength: 4)
                            if let total {
                                Text(total <= 0.05 ? "当前无输出" : activePorts.map { snap.rowName($0) }.joined(separator: " · ") + " 输出中")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            } else if snap.connected {
                                Text(snap.ports.contains(where: \.enabled) ? "等待完整读数" : "端口已关闭")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                if !snap.connected {
                    Divider()
                    connectionBanner(compact: true)
                }
            }
            .padding(13)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
            .opacity(panelRevealed || reduceMotion ? 1 : 0)
            .offset(y: panelRevealed || reduceMotion ? 0 : -6)

            if let update = model.availableUpdate {
                Button {
                    model.onShowUpdateNotice?()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.down.circle.fill")
                            .foregroundStyle(Color.accentColor)
                        Text("发现新版本 \(update.version)")
                            .fontWeight(.medium)
                        Spacer()
                        Text("查看")
                            .foregroundStyle(Color.accentColor)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 11))
                    .overlay(RoundedRectangle(cornerRadius: 11).stroke(Color.accentColor.opacity(0.25), lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            // Layer 2: Unified 4-Port Hardware Bay Card
            VStack(spacing: 0) {
                ForEach(snap.ports, id: \.index) { port in
                    PortMonitorRow(model: model, port: port, expanded: expandedPort == port.index, compact: true) {
                        withAnimation(springAnim) {
                            expandedPort = expandedPort == port.index ? nil : port.index
                        }
                    }
                    if port.index != 4 {
                        Divider().padding(.horizontal, 10)
                    }
                }
            }
            .padding(.vertical, 2)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
            .clipped()
            .opacity(panelRevealed || reduceMotion ? 1 : 0)
            .offset(y: panelRevealed || reduceMotion ? 0 : 8)
            .scaleEffect(panelRevealed || reduceMotion ? 1 : 0.985)

            if snap.pairMerged {
                Text("C3 与 A 共用读数，合计计入一次。")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
            }

            // Layer 3: Collapsible Trend Drawer + Footer
            VStack(alignment: .leading, spacing: 0) {
                Button {
                    withAnimation(springAnim) {
                        showTrend.toggle()
                    }
                } label: {
                    HStack(spacing: 8) {
                        Label("输出趋势", systemImage: "chart.xyaxis.line")
                            .font(Theme.small.weight(.medium))
                        Spacer(minLength: 4)
                        if !showTrend, let peak = trendSummary.peakPower {
                            Text("峰值 \(WattStyle.text(peak))")
                                .font(.system(size: 11).monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                            .rotationEffect(.degrees(showTrend ? 90 : 0))
                            .animation(springAnim, value: showTrend)
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if showTrend {
                    Divider()
                    chartSection(compact: true, active: model.popoverVisible)
                        .padding(12)
                        .transition(.asymmetric(
                            insertion: .opacity.combined(with: .move(edge: .top)).combined(with: .scale(scale: 0.98, anchor: .top)),
                            removal: .opacity.combined(with: .move(edge: .top))
                        ))
                }
            }
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
            .clipped()
            .opacity(panelRevealed || reduceMotion ? 1 : 0)
            .offset(y: panelRevealed || reduceMotion ? 0 : 10)

            captureBanner(compact: true)
            if let feedback = model.portFeedback { Text(feedback).foregroundStyle(.secondary) }
            if let error = model.error { Text(error).font(Theme.small).foregroundStyle(.red) }
            compactActions
                .opacity(panelRevealed || reduceMotion ? 1 : 0)
        }
        .padding(16)
        .animation(springAnim, value: model.availableUpdate != nil)
        .animation(springAnim, value: expandedPort)
        .animation(springAnim, value: showTrend)
        .onAppear {
            if reduceMotion {
                panelRevealed = true
            } else {
                panelRevealed = false
                withAnimation(.spring(response: 0.30, dampingFraction: 0.84)) {
                    panelRevealed = true
                }
            }
        }
        .onDisappear {
            panelRevealed = false
        }
    }

    private var dashboardPanel: some View {
        VStack(alignment: .leading, spacing: DashboardLayoutMetrics.dashboardSectionSpacing) {
            dashboardHeader
            ScrollView {
                VStack(alignment: .leading, spacing: DashboardLayoutMetrics.dashboardSectionSpacing) {
                    if !snap.connected { connectionBanner(compact: false) }
                    entitySection
                    if selectingPreview {
                        previewHints
                    } else {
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
    }

    private var dashboardHeader: some View {
        HStack(alignment: .center, spacing: 12) {
            if selectingMode || selectingPreview {
                Text(selectingMode ? "充电模式" : "设备预览")
                    .font(Theme.large.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(compact ? 0.65 : 1)
                    .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
            } else {
                powerReadout
                Spacer(minLength: 0)
            }
            HStack(spacing: compact ? 8 : 12) {
                modeEntry
                sceneAction
            }
            .frame(width: compact ? 182 : 234, height: 30, alignment: .trailing)
            .fixedSize(horizontal: true, vertical: false)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .frame(height: DashboardLayoutMetrics.dashboardHeaderHeight)
    }

    private var previewHints: some View {
        VStack(spacing: 8) {
            Text("拖动旋转 · 双击复位 · 点击端口选中 · 点击插脚收放")
            Text("轻点触摸键翻页 · 长按触摸键旋转屏幕")
            Text("预览操作仅改变模型，切换充电模式和端口供电会控制实机。")
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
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
            .frame(width: compact ? 84 : 100, height: 30)
            .contentShape(Rectangle())
        }
        .buttonStyle(.bordered)
        .controlSize(.small)
        .frame(width: compact ? 84 : 100, height: 30)
        .accessibilityLabel(selectingPreview ? "返回监测" : "展开预览")
    }

    private var entitySection: some View {
        let monitoring = !selectingMode && !selectingPreview
        let details = PortInspectorView(model: model, portIndex: selectedPort)
            .animation(.easeInOut(duration: 0.18), value: selectedPort)
        let metrics = DashboardSceneMetrics(width: availableWidth, height: availableHeight, compact: compact)
        return DashboardTransition(mode: selectingMode ? 1 : 0, preview: selectingPreview ? 1 : 0) { state in
            let mode = state.modeProgress
            let monitor = state.monitorProgress
            let expansion = 1 - monitor
            return DashboardSceneLayout(presentationState: state, metrics: metrics, compact: compact,
                                 availableWidth: availableWidth, availableHeight: availableHeight) {
                DeviceEntityView(model: model, snapshot: snap, selectedPort: selectedPortBinding,
                                 modeEmphasis: selectingMode, previewMode: selectingPreview,
                                 presentationState: state, sceneMetrics: metrics,
                                 classicDeviceView: model.classicDeviceView)
                    .zIndex(0)
                details
                    .scaleEffect(1 - 0.14 * expansion, anchor: .trailing)
                    .opacity(Double(monitor)).allowsHitTesting(monitoring).accessibilityHidden(!monitoring)
                    .zIndex(1)
                chartSection(compact: false, active: monitor > 0 && model.monitorVisible)
                    .scaleEffect(y: max(0.01, monitor), anchor: .top)
                    .opacity(Double(monitor)).allowsHitTesting(monitoring).accessibilityHidden(!monitoring)
                    .zIndex(1)
                if mode > 0 {
                    ModeSelectionCards(model: model)
                        .scaleEffect(0.94 + 0.06 * mode, anchor: .top)
                        .opacity(Double(mode)).allowsHitTesting(selectingMode).accessibilityHidden(!selectingMode)
                        .transition(.identity).zIndex(1)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var selectedPortBinding: Binding<Int> {
        Binding(
            get: { selectedPort },
            set: { model.selectedPort = $0 }
        )
    }

    @ViewBuilder
    private func chartSection(compact: Bool, active: Bool = true) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if !compact {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("输出趋势").font(Theme.medium.weight(.semibold)).fixedSize()
                    Spacer(minLength: 0)
                    OutputSummaryView(summary: active ? model.outputSummary(seconds: model.chartSeconds) : .empty)
                }
            }
            PowerChartView(model: model, compact: compact, active: active)
                .id(model.deviceAddress)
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
            .frame(width: compact ? 90 : 122, height: 30, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .frame(width: compact ? 90 : 122, height: 30)
        .accessibilityLabel(selectingMode ? "返回监测" : "打开充电模式选择")
    }

    private func changeScene(to next: DashboardPresentation) {
        withAnimation(DashboardPresentation.animation) {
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
                Button { model.onShowAbout?() } label: {
                    Image(systemName: "info.circle")
                        .overlay(alignment: .topTrailing) {
                            if model.availableUpdate != nil {
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 6, height: 6)
                                    .offset(x: 3, y: -2)
                            }
                        }
                }
                .help(model.availableUpdate.map { "发现新版本 \($0.version)，点按查看" } ?? "关于 \(BuildInfo.appName)")
                .accessibilityLabel("关于 \(BuildInfo.appName)")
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
    private weak var button: NSStatusBarButton?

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
        model.refreshSnapshot()
        self.button = button
        if popover == nil {
            let pop = NSPopover()
            pop.delegate = self
            pop.animates = !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
            pop.contentViewController = NSHostingController(rootView: PanelView(model: model, discovery: WizardController.shared.model))
            popover = pop
        }
        popover?.animates = !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        popover?.behavior = model.pinned ? .applicationDefined : .transient
        popover?.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover?.contentViewController?.view.window?.level = model.alwaysOnTop ? .floating : .normal
        model.popoverVisible = true
    }
    func close() {
        guard let popover else { return }
        if popover.isShown { popover.performClose(nil) }
        else { popoverDidClose(Notification(name: NSPopover.didCloseNotification, object: popover)) }
    }
    func popoverDidClose(_ notification: Notification) {
        guard let closing = notification.object as? NSPopover, popover === closing else { return }
        closing.delegate = nil
        closing.contentViewController = nil
        popover = nil
        button = nil
        model.popoverVisible = false
        model.clearChartProjection()
    }
    func setAlwaysOnTop(_ value: Bool) {
        model.alwaysOnTop = value
        popover?.contentViewController?.view.window?.level = value ? .floating : .normal
    }
}
#endif
