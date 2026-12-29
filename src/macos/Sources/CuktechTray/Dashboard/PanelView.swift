#if os(macOS)
import AppKit
import QuartzCore
import SwiftUI
import CuktechCore

private struct OutputSummaryCacheKey: Equatable {
    let deviceID: String
    let historyRevision: UUID
    let seconds: Int
    let windowEnd: Int
}

struct WindowInsightSummary: Equatable {
    let totalEnergyWh: Double
    let totalChargeMAh: Double
    let effectiveSeconds: Double
    let averagePower: Double?
    let peakPower: Double?
    let portEnergies: [Double]
    let hasSamples: Bool

    static let empty = WindowInsightSummary(
        totalEnergyWh: 0,
        totalChargeMAh: 0,
        effectiveSeconds: 0,
        averagePower: nil,
        peakPower: nil,
        portEnergies: [0, 0, 0, 0],
        hasSamples: false
    )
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
    @Published var recordingStatus: AutoRecordingStatus = .disconnected
    @Published var activeSession: LiveSessionSnapshot?
    @Published var resumableSession: ResumableSessionInfo?
    weak var chargerMetalView: ChargerMetalView?
    @Published var deviceAddress = ""
    @Published var archiveSummaries: [CaptureArchiveSummary] = []
    @Published var archiveError: String?
    @Published var captureReportOrder: [String] = []
    @Published var availableUpdate: UpdateChecker.Release?
    @Published var presentingUpdateNotice = false
    @Published var showingGuide = false
    @Published var guideRequestToken = UUID()
    @Published var connectedPulseID: UUID?
    private(set) var lastConnectedAt: Date?

    var onReconnect: (() -> Void)?
    var onSetPort: ((Int, Bool) -> Void)?
    var onSetScene: ((Int) -> Void)?
    var onQuit: (() -> Void)?
    var onPinChanged: ((Bool) -> Void)?
    var onShowAbout: (() -> Void)?
    var onShowUpdateNotice: (() -> Void)?
    var onShowSettings: (() -> Void)?
    var onShowDashboard: (() -> Void)?
    var onGuideCompleted: (() -> Void)?
    var onPair: (() -> Void)?
    var onAddDevice: (() -> Void)?
    var onSelectDevice: ((String) -> Void)?
    var onToggleDevice: (() -> Void)?
    var onRenameDevice: (() -> Void)?
    var onForgetDevice: (() -> Void)?
    var onPollIntervalChanged: ((Double) -> Void)?
    var onSplitSession: (() -> Void)?
    var onToggleRecordingPaused: (() -> Void)?
    var onRenameActiveSession: (() -> Void)?
    var onResolveResumableSession: ((Bool) -> Void)?
    var onChartSecondsChanged: ((Int) -> Void)?
    var onDevicePresentationChanged: ((Bool) -> Void)?
    var onCaptureReportOrderChanged: (([String]) -> Void)?
    let telemetryStore = TelemetryStore()
    private var archiveSummariesLoaded = false
    private var chartProjectionCache = PowerChartProjectionCache()
    private typealias RawSummaryStats = (energyWh: Double, peakPower: Double?, effectiveSeconds: Double, sampleCount: Int)
    private var outputSummaryCache: (key: OutputSummaryCacheKey, raw: RawSummaryStats, summary: OutputSummary)?
    private var windowInsightCache: (key: OutputSummaryCacheKey, summary: WindowInsightSummary)?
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

    func startGuide() {
        showingGuide = true
        guideRequestToken = UUID()
    }

    func recordConnectionSuccess() {
        lastConnectedAt = Date()
        connectedPulseID = UUID()
    }

    func loadCaptureSummaries(force: Bool = false) {
        guard force || !archiveSummariesLoaded else { return }
        telemetryStore.loadSummaries { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let list):
                self.archiveSummaries = list
                self.archiveError = nil
                self.archiveSummariesLoaded = true
            case .failure(let error):
                self.archiveError = "读取历史记录失败：\(error.localizedDescription)"
            }
        }
    }

    func loadCaptureGroup(_ id: String, completion: @escaping (Result<[CaptureResult], Error>) -> Void) {
        telemetryStore.loadGroup(id, completion: completion)
    }

    func renameCapture(groupID: String, title: String?) {
        let trimmed = title?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = (trimmed?.isEmpty == true) ? nil : trimmed
        archiveSummaries = archiveSummaries.map { item in
            guard item.archiveGroupID == groupID else { return item }
            return CaptureArchiveSummary(
                sessionID: item.sessionID,
                portIndex: item.portIndex,
                portName: item.portName,
                startedAt: item.startedAt,
                endedAt: item.endedAt,
                energyWh: item.energyWh,
                sampleCount: item.sampleCount,
                reason: item.reason,
                deviceAddress: item.deviceAddress,
                deviceName: item.deviceName,
                sceneMode: item.sceneMode,
                cableLabel: item.cableLabel,
                customTitle: normalized,
                peakPower: item.peakPower,
                isResumed: item.isResumed
            )
        }
        telemetryStore.renameSession(id: groupID, customTitle: normalized) { [weak self] result in
            if case .failure(let error) = result {
                self?.archiveError = "重命名记录失败：\(error.localizedDescription)"
                self?.loadCaptureSummaries(force: true)
            }
        }
    }

    func mergeCaptures(newerID: String, olderID: String, completion: ((String?) -> Void)? = nil) {
        telemetryStore.mergeSessions(newerID: newerID, olderID: olderID) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let targetID):
                self.archiveError = nil
                self.loadCaptureSummaries(force: true)
                completion?(targetID)
            case .failure(let error):
                self.archiveError = "合并分段失败：\(error.localizedDescription)"
                completion?(nil)
            }
        }
    }

    func deleteCapture(_ summaries: [CaptureArchiveSummary]) {
        guard !summaries.isEmpty else { return }
        let ids = Set(summaries.map(\.id))
        let groupIDs = Array(Set(summaries.map(\.archiveGroupID)))
        archiveSummaries.removeAll { ids.contains($0.id) }
        telemetryStore.deleteSessions(ids: groupIDs) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let deletedIDs):
                self.archiveSummaries.removeAll { deletedIDs.contains($0.id) }
                self.archiveError = nil
            case .failure(let error):
                self.archiveError = "删除历史记录失败：\(error.localizedDescription)"
                self.loadCaptureSummaries(force: true)
            }
        }
    }

    func pruneExpiredHistory(olderThanDays days: Int, completion: ((Result<Int, Error>) -> Void)? = nil) {
        telemetryStore.pruneArchivedSessions(olderThanDays: days) { [weak self] result in
            if case .success(let deleted) = result, deleted > 0 {
                self?.loadCaptureSummaries(force: true)
            }
            completion?(result)
        }
    }

    func flushCaptureWrites() {
        telemetryStore.flush()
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
    func splitSession() { onSplitSession?() }
    func toggleRecordingPaused() { onToggleRecordingPaused?() }
    func renameActiveSession() { onRenameActiveSession?() }
    func resolveResumableSession(resume: Bool) { onResolveResumableSession?(resume) }
    private var history: PowerHistory { device?.history ?? PowerHistory() }

    private func summaryStatisticsCached(for device: TrayDevice, seconds: Int, now: Double)
        -> (key: OutputSummaryCacheKey, raw: RawSummaryStats, summary: OutputSummary) {
        let bucket = seconds >= 900 ? Int(now / 3) : Int(now)
        let key = OutputSummaryCacheKey(deviceID: device.profile.id,
                                        historyRevision: device.history.contentRevision,
                                        seconds: seconds,
                                        windowEnd: bucket)
        if let cached = outputSummaryCache, cached.key == key { return cached }
        let range = (now - Double(seconds))...now
        let statistics = device.history.outputSummaryStatistics(in: range)
        let hasSamples = statistics.sampleCount > 0
        let summary = OutputSummary(peakPower: statistics.peakPower,
                                    averagePower: hasSamples && statistics.effectiveSeconds > 0
                                        ? statistics.energyWh * 3600 / statistics.effectiveSeconds : nil,
                                    energyWh: hasSamples ? statistics.energyWh : nil)
        let entry = (key, statistics, summary)
        outputSummaryCache = entry
        return entry
    }

    func outputSummary(seconds: Int) -> OutputSummary {
        guard let device else { return .empty }
        return summaryStatisticsCached(for: device, seconds: seconds, now: PowerHistory.now).summary
    }

    func windowInsights(seconds: Int) -> WindowInsightSummary {
        guard let device else { return .empty }
        let now = PowerHistory.now
        let bucket = seconds >= 900 ? Int(now / 3) : Int(now)
        let key = OutputSummaryCacheKey(deviceID: device.profile.id,
                                        historyRevision: device.history.contentRevision, seconds: seconds,
                                        windowEnd: bucket)
        if let cached = windowInsightCache, cached.key == key { return cached.summary }
        let summaryStats = summaryStatisticsCached(for: device, seconds: seconds, now: now).raw
        let range = (now - Double(seconds))...now
        let portStats = (0..<4).map { device.history.statistics(port: $0, in: range) }
        let portEnergies = portStats.map(\.outputEnergyWh)
        let totalCharge = portStats.reduce(0.0) { $0 + $1.outputChargeMAh }
        let hasSamples = summaryStats.sampleCount > 0 || portStats.contains { $0.sampleCount > 0 }
        let average = hasSamples && summaryStats.effectiveSeconds > 0
            ? summaryStats.energyWh * 3600 / summaryStats.effectiveSeconds
            : nil
        let result = WindowInsightSummary(
            totalEnergyWh: summaryStats.energyWh,
            totalChargeMAh: totalCharge,
            effectiveSeconds: summaryStats.effectiveSeconds,
            averagePower: average,
            peakPower: summaryStats.peakPower,
            portEnergies: portEnergies,
            hasSamples: hasSamples
        )
        windowInsightCache = (key, result)
        return result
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
        windowInsightCache = nil
        chartAxisCache.removeAll()
    }
    static let spanChoices = [60, 300, 900, 1800]
    static func spanLabel(_ seconds: Int) -> String { "\(seconds / 60) 分钟" }
    var captureHeadline: String? {
        guard let session = activeSession else { return nil }
        let title = session.customTitle?.isEmpty == false ? session.customTitle! : "自动记录"
        return "\(title) · \(CaptureResult.duration(Date().timeIntervalSince(session.startedAt))) · \(String(format: "%.2f Wh", session.energyWh))"
    }
}

struct DeviceSelectionMenu: View {
    @ObservedObject var model: PanelModel
    var showIcon = true
    @ViewState private var showingPopover = false
    @ViewState private var isHovered = false
    var body: some View {
        let title = model.devices.count > 1 ? (model.device?.profile.shortLabel ?? "选择设备")
            : (model.device?.profile.displayName ?? "选择设备")
        Button {
            withAnimation(AppleMotion.control) {
                showingPopover.toggle()
            }
        } label: {
            HStack(spacing: 5) {
                if showIcon {
                    Image(systemName: "powerplug.portrait")
                }
                Text(title)
                    .lineLimit(1)
                    .truncationMode(.middle)
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(showingPopover ? Color.accentColor : .secondary)
                    .rotationEffect(.degrees(showingPopover ? 180 : 0))
                    .animation(AppleMotion.control, value: showingPopover)
            }
            .padding(.horizontal, showIcon ? 6 : 5)
            .padding(.vertical, 3)
            .background(
                showingPopover
                    ? Color.accentColor.opacity(0.11)
                    : (isHovered ? Color.primary.opacity(0.06) : Color.clear),
                in: RoundedRectangle(cornerRadius: 7)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(TactilePressButtonStyle())
        .onHover { hovering in
            withAnimation(AppleMotion.hover) {
                isHovered = hovering
            }
        }
        .accessibilityLabel("设备：\(model.device?.profile.label ?? "未配对")")
        .popover(isPresented: $showingPopover, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 6) {
                if !model.devices.isEmpty {
                    ForEach(model.devices) { choice in
                        let selected = choice.id == model.deviceAddress
                        OptionPopoverRow(
                            title: choice.profile.displayName,
                            subtitle: model.devices.count > 1 ? "\(choice.profile.mac.suffix(5)) · \(choice.status)" : choice.status,
                            selected: selected
                        ) {
                            showingPopover = false
                            model.onSelectDevice?(choice.id)
                        } leading: {
                            Circle()
                                .fill(choice.connected ? Theme.ok : Color.secondary.opacity(0.55))
                                .frame(width: 7, height: 7)
                        }
                    }
                    Divider()
                }
                if let device = model.device {
                    OptionPopoverRow(title: "重新配对这台", action: {
                        showingPopover = false
                        model.onPair?()
                    }) {
                        Image(systemName: "arrow.triangle.2.circlepath").frame(width: 16)
                    }
                    OptionPopoverRow(title: "改名", action: {
                        showingPopover = false
                        model.onRenameDevice?()
                    }) {
                        Image(systemName: "pencil").frame(width: 16)
                    }
                    OptionPopoverRow(title: device.profile.enabled ? "停用这台" : "启用这台", action: {
                        showingPopover = false
                        model.onToggleDevice?()
                    }) {
                        Image(systemName: device.profile.enabled ? "pause.circle" : "play.circle").frame(width: 16)
                    }
                    OptionPopoverRow(title: "忘记这台", tint: Theme.bad, action: {
                        showingPopover = false
                        model.onForgetDevice?()
                    }) {
                        Image(systemName: "trash").foregroundStyle(Theme.bad).frame(width: 16)
                    }
                    Divider()
                }
                OptionPopoverRow(title: "添加设备", action: {
                    showingPopover = false
                    model.onAddDevice?()
                }) {
                    Image(systemName: "plus.circle").frame(width: 16)
                }
            }
            .padding(10)
            .popoverGlassContainer(width: 236)
        }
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

    static let transitionDuration = AppleMotion.navigationDuration
    static let animation = Animation.smooth(duration: transitionDuration, extraBounce: 0)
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
    static let regularDashboardInset: CGFloat = 20
    static let compactVerticalInset: CGFloat = 10
    static let regularVerticalInset: CGFloat = 14
    static let dashboardHeaderHeight: CGFloat = 34
    static let dashboardSectionSpacing: CGFloat = 12
    static let detailSpacing: CGFloat = 20
    static let entityMinimumWidth: CGFloat = 320
    static let entityMaximumWidth: CGFloat = 460
    static let portMinimumWidth: CGFloat = 96
    static let portMaximumWidth: CGFloat = 125
    static let portWidthFraction: CGFloat = 0.16
    static let portCardScale: CGFloat = 0.92
    static let modelPortSpacing: CGFloat = 12
    static let detailMinimumWidth: CGFloat = 280
    static let detailMaximumWidth: CGFloat = 560
    static let detailWidthFraction: CGFloat = 0.45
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
    let compact: Bool

    var canvasSize: CGSize { previewSize }

    init(width: CGFloat, height: CGFloat?, compact: Bool) {
        typealias M = DashboardLayoutMetrics
        self.compact = compact
        let width = max(0, width)
        // Preserve the original camera fit at a given window content width, independent of the stage split.
        let referenceDetail = min(380, max(M.detailMinimumWidth, width * 0.38))
        let referenceWidth = min(560, compact ? width : max(0, width - referenceDetail - 16))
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
            let availableRow = max(0, width - M.detailSpacing)
            detailWidth = min(M.detailMaximumWidth,
                              max(M.detailMinimumWidth,
                                  availableRow - M.entityMaximumWidth,
                                  availableRow * M.detailWidthFraction))
            monitorWidth = min(M.entityMaximumWidth, max(0, availableRow - detailWidth))
            portColumnWidth = portCardWidth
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
        let excess = max(0, layout.width - layout.monitorWidth - DashboardLayoutMetrics.detailSpacing - layout.detailWidth)
        let extraMidSpacing = min(36, excess * 0.4)
        let midSpacing = DashboardLayoutMetrics.detailSpacing + extraMidSpacing
        let monitorOffset = max(0, (excess - extraMidSpacing) / 2)
        let entityX = compact ? layout.width / 2
            : (monitorOffset + layout.monitorWidth / 2) * progress.monitor + layout.width / 2 * expanded
        let monitorEntityY = compact ? layout.monitorEntityHeight / 2 : layout.monitorStageHeight / 2
        let entityY = monitorEntityY * progress.monitor + layout.stageHeight / 2 * expanded
        subviews[0].place(at: CGPoint(x: bounds.minX + entityX, y: bounds.minY + entityY),
                          anchor: .center, proposal: .init(width: metrics.canvasSize.width,
                                                          height: metrics.canvasSize.height))
        let detailX = compact ? (layout.width - layout.detailWidth) / 2
            : monitorOffset + layout.monitorWidth + midSpacing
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
    var availableWidth: CGFloat = 384
    var availableHeight: CGFloat?
    @ViewState private var expandedPort: Int?
    @ViewState private var showTrend = false
    private var selectedPort: Int { model.detailPort }
    @ViewState private var presentation = DashboardPresentation.monitor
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
            if fixedCompactWidth { compactPanel.frame(width: 384) } else { dashboardPanel }
        }
        .font(Theme.small)
    }

    private var compactPanel: some View {
        CompactPanelBody(
            model: model,
            discovery: discovery,
            expandedPort: $expandedPort,
            showTrend: $showTrend
        ) {
            connectionBanner(compact: true)
        } trendContent: {
            chartSection(compact: true, active: model.popoverVisible)
        } captureBanner: {
            captureBanner(compact: true)
        } actionsBar: {
            compactActions
        }
    }

    private var dashboardPanel: some View {
        VStack(alignment: .leading, spacing: DashboardLayoutMetrics.dashboardSectionSpacing) {
            dashboardHeader
            ScrollView {
                VStack(alignment: .leading, spacing: DashboardLayoutMetrics.dashboardSectionSpacing) {
                    SmoothCollapsible(isExpanded: !snap.connected, drift: 4) {
                        connectionBanner(compact: false)
                    }
                    entitySection
                    if presentation == .monitor {
                        DashboardInsightsView(model: model, active: model.monitorVisible)
                            .transition(.opacity)
                    }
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
        .overlay(alignment: .top) {
            ConnectionEstablishedBanner(
                deviceName: model.device?.profile.displayName ?? "CUKTECH 10 Ultra",
                firmware: snap.firmware,
                pulseID: model.connectedPulseID,
                connectedAt: model.lastConnectedAt
            )
            .padding(.top, 4)
            .allowsHitTesting(false)
        }
        .onReceive(model.$guideRequestToken) { _ in
            guard model.showingGuide, presentation != .monitor else { return }
            changeScene(to: .monitor)
        }
        .task(id: "\(model.deviceAddress)|\(model.monitorVisible)|\(snap.connected)|\(snap.missingActiveNegotiationMask)") {
            guard model.monitorVisible, snap.connected, snap.missingActiveNegotiationMask != 0 else { return }
            await model.device?.session?.readActiveNegotiations()
        }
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
                    .anchorPreference(key: DashboardGuideAnchorKey.self, value: .bounds) { [.totalPower: $0] }
                Spacer(minLength: 0)
            }
            HStack(spacing: compact ? 8 : 12) {
                modeEntry
                sceneAction
            }
            .frame(width: compact ? 182 : 234, height: 30, alignment: .trailing)
            .fixedSize(horizontal: true, vertical: false)
            .anchorPreference(key: DashboardGuideAnchorKey.self, value: .bounds) { [.modeAndPreview: $0] }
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
            .animation(AppleMotion.control, value: selectedPort)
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
                    .anchorPreference(key: DashboardGuideAnchorKey.self, value: .bounds) { [.entity3D: $0] }
                    .zIndex(0)
                details
                    .anchorPreference(key: DashboardGuideAnchorKey.self, value: .bounds) { [.portInspector: $0] }
                    .scaleEffect(1 - 0.14 * expansion, anchor: .trailing)
                    .opacity(Double(monitor)).allowsHitTesting(monitoring).accessibilityHidden(!monitoring)
                    .zIndex(1)
                chartSection(compact: false, active: monitor > 0 && model.monitorVisible)
                    .anchorPreference(key: DashboardGuideAnchorKey.self, value: .bounds) { [.trendChart: $0] }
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
        ConnectionBannerView(model: model, discovery: discovery, compact: compact, paired: paired)
    }

    @ViewBuilder
    private func captureBanner(compact: Bool) -> some View {
        if compact, let capture = model.captureHeadline {
            HStack(spacing: 12) {
                Label(capture, systemImage: "waveform.path.ecg").foregroundStyle(Theme.ok)
                Spacer(minLength: 8)
            }
            .font(Theme.small)
            .padding(10)
            .glassInsetCard(cornerRadius: 12)
        }
    }

    private var compactActions: some View {
        let pinAnim = AppleMotion.celebration
        return GlassEffectContainer(spacing: 8) {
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
                Button {
                    withAnimation(pinAnim) { model.togglePin() }
                } label: {
                    Image(systemName: model.pinned ? "pin.fill" : "pin")
                        .foregroundStyle(model.pinned ? Color.accentColor : .primary)
                        .rotationEffect(.degrees(model.pinned ? -18 : 0))
                        .scaleEffect(model.pinned ? 1.06 : 1.0)
                }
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

private struct ConnectionBannerView: View {
    @ObservedObject var model: PanelModel
    @ObservedObject var discovery: WizardModel
    let compact: Bool
    let paired: Bool
    @ViewState private var isSpinning = false
    @ViewState private var radarExpanded = false
    @ViewState private var manualBurst = 0.0
    private var snap: DeviceSnapshot { model.snapshot }
    private var isConnecting: Bool {
        !snap.connected && (
            snap.status.contains("连接") ||
            snap.status.contains("认证") ||
            snap.status.contains("重连") ||
            snap.status.contains("扫描")
        )
    }

    var body: some View {
        let message = snap.error ?? (paired ? snap.status : discovery.scanError ?? (discovery.scanning
            ? "正在发现附近设备…"
            : discovery.nearby.contains(where: \.isCuktechCharger)
                ? "已发现充电器，使用米家完成配对。"
                : "首次配对后，即可读取实时端口与功率数据。"))

        HStack(spacing: 12) {
            ZStack {
                if isConnecting {
                    Circle()
                        .stroke(Color.accentColor.opacity(radarExpanded ? 0 : 0.55), lineWidth: 1.5)
                        .frame(width: 18, height: 18)
                        .scaleEffect(radarExpanded ? 1.8 : 0.95)
                }
                if isConnecting {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: compact ? 13 : 14, weight: .semibold))
                        .foregroundStyle(Color.accentColor)
                        .rotationEffect(.degrees((isSpinning ? 360 : 0) + manualBurst))
                } else {
                    Image(systemName: "info.circle.fill")
                        .foregroundStyle(.orange)
                }
            }
            .frame(width: 20, height: 20)

            Text(message)
                .font(compact ? Theme.small : Theme.medium)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .animation(AppleMotion.surface, value: message)

            Spacer(minLength: 4)

            if model.device?.profile.enabled == false {
                Button("启用设备") { model.onToggleDevice?() }
                    .buttonStyle(.glass)
            } else {
                Button {
                    withAnimation(AppleMotion.celebration) {
                        manualBurst += 360
                    }
                    if paired { model.reconnect() } else { model.onPair?() }
                } label: {
                    HStack(spacing: 5) {
                        if paired {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 11, weight: .semibold))
                                .rotationEffect(.degrees((isSpinning ? 360 : 0) + manualBurst))
                        }
                        Text(paired ? (isConnecting ? "正在重连" : "重新连接") : (compact ? "开始配对" : "配对充电器"))
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(compact ? .small : .regular)
            }
        }
        .padding(compact ? 0 : 16)
        .modifier(OptionalInsetGlassModifier(enabled: !compact))
        .onAppear { syncAnimations(active: isConnecting) }
        .onChange(of: isConnecting) { _, next in syncAnimations(active: next) }
    }

    private func syncAnimations(active: Bool) {
        if active {
            isSpinning = false
            radarExpanded = false
            DispatchQueue.main.async {
                withAnimation(.linear(duration: 1.05).repeatForever(autoreverses: false)) {
                    isSpinning = true
                }
                withAnimation(.easeOut(duration: 1.25).repeatForever(autoreverses: false)) {
                    radarExpanded = true
                }
            }
        } else {
            withAnimation(AppleMotion.surface) {
                isSpinning = false
                radarExpanded = false
            }
        }
    }
}

private struct OptionalInsetGlassModifier: ViewModifier {
    let enabled: Bool

    @ViewBuilder
    func body(content: Content) -> some View {
        if enabled {
            content.glassInsetCard(cornerRadius: 14)
        } else {
            content
        }
    }
}

private struct CompactPanelBody<Banner: View, Trend: View, Capture: View, Actions: View>: View {
    @ObservedObject var model: PanelModel
    @ObservedObject var discovery: WizardModel
    @Binding var expandedPort: Int?
    @Binding var showTrend: Bool
    @ViewBuilder let connectionBanner: () -> Banner
    @ViewBuilder let trendContent: () -> Trend
    @ViewBuilder let captureBanner: () -> Capture
    @ViewBuilder let actionsBar: () -> Actions
    @ViewState private var connectHighlight = false
    @ViewState private var highlightTask: Task<Void, Never>?
    @ViewState private var trendHovered = false
    var body: some View {
        let snap = model.snapshot
        let updateAnim = AppleMotion.surface
        let trendHeaderAnim = AppleMotion.surface
        let total = snap.measuredTotalWatts
        let activePorts = snap.ports.filter { $0.enabled && $0.hasData && !$0.idle && $0.watts > 0.05 && !snap.isMergedPassenger($0) }
        let activePortSet = Set(activePorts.map(\.index))
        let trendSummary = model.outputSummary(seconds: model.chartSeconds)
        let isConnecting = !snap.connected && (
            snap.status.contains("连接") ||
            snap.status.contains("认证") ||
            snap.status.contains("重连") ||
            snap.status.contains("扫描")
        )

        return VStack(alignment: .leading, spacing: 11) {
            // Hero Card
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .center, spacing: 10) {
                    ChargerThumbnailView(activePorts: activePortSet, width: 34, height: 46)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 6) {
                            DeviceSelectionMenu(model: model, showIcon: false).font(Theme.medium.weight(.semibold))
                            Spacer(minLength: 4)
                            ConnectionBadge(connected: snap.connected, connecting: isConnecting)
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
                SmoothCollapsible(isExpanded: !snap.connected, drift: 4) {
                    VStack(spacing: 10) {
                        Divider()
                        connectionBanner()
                    }
                }
            }
            .padding(13)
            .glassInsetCard(cornerRadius: 14, highlightColor: connectHighlight ? Theme.ok : nil)
            .onChange(of: model.connectedPulseID) { _, next in
                guard next != nil else { return }
                highlightTask?.cancel()
                withAnimation(AppleMotion.celebration) {
                    connectHighlight = true
                }
                highlightTask = Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(900))
                    guard !Task.isCancelled else { return }
                    withAnimation(AppleMotion.surface) {
                        connectHighlight = false
                    }
                }
            }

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
                .buttonStyle(TactilePressButtonStyle())
                .transition(.move(edge: .top).combined(with: .opacity))
            }

            // Unified 4-Port Hardware Bay Card
            VStack(spacing: 0) {
                ForEach(snap.ports, id: \.index) { port in
                    PortMonitorRow(model: model, port: port, expanded: expandedPort == port.index, compact: true) {
                        expandedPort = expandedPort == port.index ? nil : port.index
                    }
                    if port.index != 4 {
                        Divider().padding(.horizontal, 10)
                    }
                }
            }
            .padding(.vertical, 2)
            .glassInsetCard(cornerRadius: 14)
            .clipped()

            if snap.pairMerged {
                Text("C3 与 A 共用读数，合计计入一次。")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 4)
            }

            // Collapsible Trend Drawer + Footer
            VStack(alignment: .leading, spacing: 0) {
                Button {
                    showTrend.toggle()
                } label: {
                    HStack(spacing: 8) {
                        Label("输出趋势", systemImage: "chart.xyaxis.line")
                            .font(Theme.small.weight(.medium))
                        Spacer(minLength: 4)
                        if !showTrend, let peak = trendSummary.peakPower {
                            Text("峰值 \(WattStyle.text(peak))")
                                .font(.system(size: 11).monospacedDigit())
                                .foregroundStyle(.secondary)
                                .transition(.opacity.combined(with: .scale(scale: 0.94)))
                        }
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(showTrend ? Color.accentColor : .secondary)
                            .rotationEffect(.degrees(showTrend ? 90 : 0))
                    }
                    .padding(.horizontal, 13)
                    .padding(.vertical, 10)
                    .background(trendHovered ? Color.primary.opacity(0.04) : Color.clear)
                    .contentShape(Rectangle())
                    .animation(trendHeaderAnim, value: showTrend)
                }
                .buttonStyle(TactilePressButtonStyle(scale: 0.985))
                .onHover { hovering in
                    withAnimation(AppleMotion.hover) {
                        trendHovered = hovering
                    }
                }

                SmoothCollapsible(isExpanded: showTrend, drift: 6) {
                    VStack(alignment: .leading, spacing: 0) {
                        Divider()
                        trendContent()
                            .padding(12)
                    }
                }
            }
            .glassInsetCard(cornerRadius: 14)
            .clipped()

            captureBanner()
            if let feedback = model.portFeedback {
                Text(feedback)
                    .foregroundStyle(.secondary)
            }
            if let error = model.error {
                Text(error)
                    .font(Theme.small)
                    .foregroundStyle(.red)
            }
            actionsBar()
        }
        .padding(15)
        .animation(updateAnim, value: model.availableUpdate != nil)
        .task(id: "\(model.deviceAddress)|\(model.popoverVisible)|\(snap.connected)|\(snap.missingActiveNegotiationMask)") {
            guard model.popoverVisible, snap.connected, snap.missingActiveNegotiationMask != 0 else { return }
            await model.device?.session?.readActiveNegotiations()
        }
    }
}

private final class MenuBarPanelMotion: ObservableObject {
    enum Phase {
        case opening
        case open
        case closing
        case closed
    }

    @Published private(set) var isAnimating = false

    private var phase: Phase = .closed
    private var progress: Double = 0
    private var fromProgress: Double = 0
    private var startTime: CFTimeInterval = 0
    private var duration: Double = 0.38
    private var onCloseComplete: (() -> Void)?

    var isClosing: Bool { phase == .closing }

    func open(duration: Double = 0.38) {
        fromProgress = progress
        self.duration = max(0.05, duration)
        startTime = CACurrentMediaTime()
        phase = .opening
        onCloseComplete = nil
        if !isAnimating {
            isAnimating = true
        }
    }

    func close(duration: Double = 0.26, completion: @escaping () -> Void) {
        fromProgress = progress
        self.duration = max(0.05, duration)
        startTime = CACurrentMediaTime()
        phase = .closing
        onCloseComplete = completion
        if !isAnimating {
            isAnimating = true
        }
    }

    func sample(at now: CFTimeInterval) -> (scale: CGFloat, offsetY: CGFloat, opacity: Double) {
        switch phase {
        case .opening:
            let elapsed = max(0, now - startTime)
            if elapsed >= duration {
                progress = 1.0
                phase = .open
                DispatchQueue.main.async { [weak self] in
                    guard let self, self.phase == .open else { return }
                    self.isAnimating = false
                }
                return (1.0, 0.0, 1.0)
            }
            let zeta = 0.84
            let omega = 15.0
            let omegaD = omega * sqrt(1.0 - zeta * zeta)
            let ratio = zeta * omega / omegaD
            let rawSpring = 1.0 - exp(-zeta * omega * elapsed) * (cos(omegaD * elapsed) + ratio * sin(omegaD * elapsed))
            let endSpring = 1.0 - exp(-zeta * omega * duration) * (cos(omegaD * duration) + ratio * sin(omegaD * duration))
            let springValue = endSpring > 0.001 ? min(1.04, max(0.0, rawSpring / endSpring)) : (elapsed / duration)
            let p = max(0.0, min(1.04, fromProgress + (1.0 - fromProgress) * springValue))
            progress = min(1.0, p)
            let scale = CGFloat(0.05 + 0.95 * p)
            let offsetY = CGFloat(-10.0 * (1.0 - p))
            let opacity = min(1.0, max(0.0, p / 0.28))
            return (scale, offsetY, opacity)

        case .closing:
            let elapsed = max(0, now - startTime)
            let u = min(1.0, elapsed / duration)
            if u >= 1.0 {
                progress = 0.0
                phase = .closed
                let completion = onCloseComplete
                onCloseComplete = nil
                DispatchQueue.main.async { [weak self] in
                    if let self, self.phase == .closed {
                        self.isAnimating = false
                    }
                    completion?()
                }
                return (0.05, -10.0, 0.0)
            }
            let eased = 1.0 - pow(1.0 - u, 2.6)
            let p = max(0.0, min(1.0, fromProgress * (1.0 - eased)))
            progress = p
            let scale = CGFloat(0.05 + 0.95 * p)
            let offsetY = CGFloat(-10.0 * (1.0 - p))
            let opacity = min(1.0, pow(max(0.0, p), 0.55))
            return (scale, offsetY, opacity)

        case .open:
            return (1.0, 0.0, 1.0)

        case .closed:
            return (0.05, -10.0, 0.0)
        }
    }
}

private struct PanelOriginZoom<Content: View>: View {
    @ObservedObject var motion: MenuBarPanelMotion
    let anchorUnitX: CGFloat
    let content: Content

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !motion.isAnimating)) { _ in
            let frame = motion.sample(at: CACurrentMediaTime())
            content
                .scaleEffect(frame.scale, anchor: UnitPoint(x: anchorUnitX, y: 0))
                .offset(y: frame.offsetY)
                .opacity(frame.opacity)
        }
    }
}

private struct MenuBarPanelShell: View {
    @ObservedObject var model: PanelModel
    @ObservedObject var discovery: WizardModel
    @ObservedObject var motion: MenuBarPanelMotion
    let anchorUnitX: CGFloat
    let onCardSizeChanged: (CGSize) -> Void

    static let cardWidth: CGFloat = 384
    static let horizontalPadding: CGFloat = 24
    static let topPadding: CGFloat = 12
    static let bottomPadding: CGFloat = 28

    var body: some View {
        PanelOriginZoom(
            motion: motion,
            anchorUnitX: anchorUnitX,
            content: PanelView(model: model, discovery: discovery)
                .frame(width: Self.cardWidth)
                .glassFloatingShell(cornerRadius: 20)
                .focusEffectDisabled(true)
                .onGeometryChange(for: CGSize.self) { $0.size } action: { onCardSizeChanged($0) }
        )
        .padding(.horizontal, Self.horizontalPadding)
        .padding(.top, Self.topPadding)
        .padding(.bottom, Self.bottomPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

private final class MenuBarFloatingPanel: NSPanel {
    var onEscape: (() -> Void)?

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func cancelOperation(_ sender: Any?) {
        onEscape?()
    }
}

private final class PanelRootView: NSView {
    var cardHeight: CGFloat = 0
    var cardWidth: CGFloat = MenuBarPanelShell.cardWidth
    var horizontalPadding: CGFloat = MenuBarPanelShell.horizontalPadding
    var topPadding: CGFloat = MenuBarPanelShell.topPadding

    var cardBoundsRect: NSRect {
        let h = cardHeight > 0 ? cardHeight : max(bounds.height - topPadding, 0)
        return NSRect(
            x: horizontalPadding,
            y: max(0, bounds.height - topPadding - h - 16),
            width: cardWidth,
            height: min(bounds.height, h + 16)
        )
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }

    override func hitTest(_ point: NSPoint) -> NSView? {
        let localPoint = convert(point, from: superview)
        if cardHeight > 0 && !cardBoundsRect.contains(localPoint) {
            return nil
        }
        return super.hitTest(point)
    }
}

final class PanelController: NSObject {
    let model = PanelModel()
    private var panel: MenuBarFloatingPanel?
    private var rootView: PanelRootView?
    private var hosting: FirstMouseHostingView<MenuBarPanelShell>?
    private var motion: MenuBarPanelMotion?
    private weak var button: NSStatusBarButton?
    private var cardSize: CGSize = .zero
    private var lastClosedAt: CFTimeInterval = 0
    private var globalMonitor: Any?
    private var localMonitor: Any?

    override init() {
        super.init()
        model.onPinChanged = { [weak self] _ in
            self?.applyWindowLevel()
        }
    }

    func toggle(relativeTo button: NSStatusBarButton?) {
        if panel != nil {
            if motion?.isClosing == true {
                return
            }
            close()
        } else {
            if CACurrentMediaTime() - lastClosedAt < 0.15 {
                return
            }
            show(relativeTo: button)
        }
    }

    func show(relativeTo button: NSStatusBarButton?) {
        guard let button, let buttonWindow = button.window else { return }
        teardownPanel()
        model.refreshSnapshot()
        self.button = button

        let buttonScreenRect = buttonWindow.convertToScreen(button.convert(button.bounds, to: nil))
        let screen = buttonWindow.screen ?? NSScreen.screens.first { $0.frame.intersects(buttonScreenRect) } ?? NSScreen.main
        let visibleFrame = screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1280, height: 800)

        let cardWidth = MenuBarPanelShell.cardWidth
        let horizontalPadding = MenuBarPanelShell.horizontalPadding
        let topPadding = MenuBarPanelShell.topPadding
        let bottomPadding = MenuBarPanelShell.bottomPadding
        let windowWidth = cardWidth + horizontalPadding * 2
        let windowHeight = min(visibleFrame.height, max(560, min(860, visibleFrame.height)))
        let desiredCardLeft = buttonScreenRect.midX - cardWidth / 2
        let clampedCardLeft = min(max(desiredCardLeft, visibleFrame.minX + 8), visibleFrame.maxX - cardWidth - 8)
        let anchorUnitX = min(max((buttonScreenRect.midX - clampedCardLeft) / cardWidth, 0.06), 0.94)
        let windowX = clampedCardLeft - horizontalPadding
        let cardTopY = min(buttonScreenRect.minY - 6, visibleFrame.maxY - 6)
        let windowY = cardTopY + topPadding - windowHeight
        let frame = NSRect(x: windowX, y: windowY, width: windowWidth, height: windowHeight)

        let floating = MenuBarFloatingPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        floating.isOpaque = false
        floating.backgroundColor = .clear
        floating.hasShadow = false
        floating.isFloatingPanel = true
        floating.becomesKeyOnlyIfNeeded = false
        floating.hidesOnDeactivate = false
        floating.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        floating.isReleasedWhenClosed = false
        floating.onEscape = { [weak self] in self?.close() }

        let panelMotion = MenuBarPanelMotion()
        panelMotion.open()

        let root = PanelRootView(frame: NSRect(origin: .zero, size: frame.size))
        root.wantsLayer = true
        root.layer?.backgroundColor = NSColor.clear.cgColor

        let shell = MenuBarPanelShell(
            model: model,
            discovery: WizardController.shared.model,
            motion: panelMotion,
            anchorUnitX: anchorUnitX
        ) { [weak self] size in
            guard let self else { return }
            self.cardSize = size
            self.rootView?.cardHeight = size.height
        }
        let host = FirstMouseHostingView(rootView: shell)
        host.sizingOptions = []
        host.frame = root.bounds
        host.autoresizingMask = [.width, .height]
        host.wantsLayer = true
        host.layer?.backgroundColor = NSColor.clear.cgColor
        root.addSubview(host)
        floating.contentView = root

        panel = floating
        rootView = root
        hosting = host
        motion = panelMotion
        applyWindowLevel()
        floating.setFrame(frame, display: true)
        floating.orderFrontRegardless()
        floating.makeKey()
        floating.layoutIfNeeded()
        root.cardHeight = max(host.fittingSize.height - topPadding - bottomPadding, 420)

        DispatchQueue.main.async { [weak self] in
            self?.button?.highlight(true)
        }
        model.popoverVisible = true
        installMonitors()
    }

    func close(animated: Bool = true) {
        removeMonitors()
        button?.highlight(false)

        guard panel != nil else {
            teardownPanel()
            return
        }
        guard animated, let motion else {
            teardownPanel()
            return
        }
        guard !motion.isClosing else { return }
        lastClosedAt = CACurrentMediaTime()
        motion.close { [weak self] in
            self?.teardownPanel()
        }
    }

    private func teardownPanel() {
        removeMonitors()
        button?.highlight(false)

        panel?.onEscape = nil
        panel?.orderOut(nil)
        panel?.contentView = nil
        panel = nil
        rootView = nil
        hosting = nil
        motion = nil
        button = nil
        cardSize = .zero
        model.popoverVisible = false
        model.clearChartProjection()
    }

    private func applyWindowLevel() {
        guard let panel else { return }
        panel.level = (!model.pinned || model.alwaysOnTop) ? .floating : .normal
    }

    private func isClickOnStatusButton() -> Bool {
        guard let button, let buttonWindow = button.window else { return false }
        let buttonRect = buttonWindow.convertToScreen(button.convert(button.bounds, to: nil)).insetBy(dx: -2, dy: -2)
        return buttonRect.contains(NSEvent.mouseLocation)
    }

    private func isClickInsidePanelCard() -> Bool {
        guard let panel, let root = rootView else { return false }
        let screenRect = panel.convertToScreen(root.convert(root.cardBoundsRect, to: nil))
        return screenRect.contains(NSEvent.mouseLocation)
    }

    private func installMonitors() {
        removeMonitors()
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            guard let self, !self.model.pinned else { return }
            guard !self.isClickOnStatusButton(), !self.isClickInsidePanelCard() else { return }
            self.close()
        }
        localMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .keyDown]) { [weak self] event in
            guard let self else { return event }
            if event.type == .keyDown {
                if event.keyCode == 53, self.panel != nil {
                    self.close()
                    return nil
                }
                return event
            }
            guard !self.model.pinned, let panel = self.panel else { return event }
            if self.isClickOnStatusButton() {
                return event
            }
            if let eventWindow = event.window, eventWindow !== panel,
               eventWindow.parent === panel || eventWindow.level.rawValue >= NSWindow.Level.popUpMenu.rawValue {
                return event
            }
            if !self.isClickInsidePanelCard() {
                self.close()
            }
            return event
        }
    }

    private func removeMonitors() {
        if let globalMonitor {
            NSEvent.removeMonitor(globalMonitor)
            self.globalMonitor = nil
        }
        if let localMonitor {
            NSEvent.removeMonitor(localMonitor)
            self.localMonitor = nil
        }
    }

    func setAlwaysOnTop(_ value: Bool) {
        model.alwaysOnTop = value
        applyWindowLevel()
    }
}
#endif
