import AppKit
import SwiftUI
import CuktechCore

struct DashboardView: View {
    private static let sidebarWidth: CGFloat = 210
    let model: PanelModel
    @ObservedObject var discovery: WizardModel
    @ViewState private var selection: String? = "monitor"
    @ViewState private var sidebarPinned = false
    @ViewState private var previewingSidebar = false
    @ViewState private var archivePortFilter = 0
    @ViewState private var onlyCurrentDevice = false
    @ViewState private var showEmptyFragments = false
    @ViewState private var archiveDevice = ""
    @ViewState private var isManagingArchives = false
    @ViewState private var armedDeleteID: String?
    @ViewState private var deletingIDs: Set<String> = []
    @ViewState private var archiveSummaries: [CaptureArchiveSummary] = []
    @ViewState private var sortedArchiveEntries: [CaptureArchiveEntry] = []
    @ViewState private var reportRecords: [CaptureResult] = []
    @ViewState private var reportRequestID = UUID()
    @ViewState private var archiveOrder: [String] = []
    @ViewState private var activeSessionInfo: (title: String, energyText: String)?
    @ViewState private var resumableInfo: ResumableSessionInfo?
    @ViewState private var guideStep: DashboardGuideStep = .totalPower
    @ViewState private var guideRevealingSidebar = false
    private func rebuildArchiveEntries(summaries: [CaptureArchiveSummary], order: [String]) {
        let active = summaries.filter { !deletingIDs.contains($0.archiveGroupID) }
        let groups = Dictionary(grouping: active, by: \.archiveGroupID)
        var entries = groups.values.map { CaptureArchiveEntry(summaries: $0.sorted { $0.portIndex < $1.portIndex }) }
        let order = Dictionary(uniqueKeysWithValues: order.enumerated().map { ($1, $0) })
        entries.sort {
            let left = order[$0.id] ?? -1, right = order[$1.id] ?? -1
            if left != right { return left < right }
            return $0.summary.startedAt > $1.summary.startedAt
        }
        sortedArchiveEntries = entries
    }

    private func filteredArchiveRecords(_ entries: [CaptureArchiveEntry]) -> [CaptureArchiveEntry] {
        entries.filter { entry in
            (showEmptyFragments || !entry.isEmptyNoise) &&
            (!onlyCurrentDevice || entry.summary.deviceAddress == archiveDevice) &&
            (archivePortFilter == 0 || entry.records.contains { $0.portIndex == archivePortFilter })
        }
    }

    private var archiveAnimation: Animation? {
        AppleMotion.surface
    }

    private func moveReports(from source: IndexSet, to destination: Int) {
        let entries = sortedArchiveEntries
        var reordered = filteredArchiveRecords(entries)
        reordered.move(fromOffsets: source, toOffset: destination)
        var ids = reordered.map(\.id).makeIterator()
        let visible = Set(reordered.map(\.id))
        model.setCaptureReportOrder(entries.map { visible.contains($0.id) ? ids.next()! : $0.id })
    }

    var body: some View {
        let entries = sortedArchiveEntries
        let records = filteredArchiveRecords(entries)
        HSplitView {
            if sidebarPinned {
                dashboardSidebar(records: records)
                    .frame(minWidth: Self.sidebarWidth, maxWidth: 260)
                    .background(WindowBackdrop(material: .sidebar, blendingMode: .behindWindow,
                                               clearsWindowBackground: true).ignoresSafeArea(edges: .top))
                    .anchorPreference(key: DashboardGuideAnchorKey.self, value: .bounds) { [.sidebar: $0] }
            }
            VStack(spacing: 0) {
                if let resumable = resumableInfo {
                    RestartResumeBanner(model: model, info: resumable)
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
                GeometryReader { geometry in
                    let compact = geometry.size.width < DashboardLayoutMetrics.compactWindowBreakpoint
                    let horizontalInset = compact
                        ? DashboardLayoutMetrics.compactDashboardInset
                        : DashboardLayoutMetrics.regularDashboardInset
                    let verticalInset = compact
                        ? DashboardLayoutMetrics.compactVerticalInset
                        : DashboardLayoutMetrics.regularVerticalInset
                    Group {
                        if selection == "monitor" {
                            PanelView(model: model, discovery: discovery, compact: compact, fixedCompactWidth: false,
                                      availableWidth: geometry.size.width - horizontalInset * 2,
                                      availableHeight: max(0, geometry.size.height - verticalInset * 2
                                          - DashboardLayoutMetrics.dashboardHeaderHeight
                                          - DashboardLayoutMetrics.dashboardSectionSpacing))
                                .frame(maxWidth: .infinity)
                                .padding(.horizontal, horizontalInset)
                                .padding(.vertical, verticalInset)
                                .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
                        } else {
                            CaptureArchiveView(model: model, selection: selection, records: records,
                                               reportRecords: reportRecords, portFilter: archivePortFilter, compact: compact)
                                .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
                        }
                    }
                    .animation(AppleMotion.navigation, value: selection == "monitor")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .animation(archiveAnimation, value: resumableInfo?.id)
            .background(WindowBackdrop(material: .underWindowBackground, blendingMode: .behindWindow,
                                       clearsWindowBackground: true).ignoresSafeArea(edges: .top))
            .overlay(alignment: .leading) {
                if previewingSidebar || (model.showingGuide && guideRevealingSidebar && !sidebarPinned) {
                    dashboardSidebar(records: records)
                        .frame(width: Self.sidebarWidth)
                        .background(.ultraThinMaterial)
                        .materialActiveAppearance(.active)
                        .overlay(alignment: .trailing) { Divider() }
                        .contentShape(Rectangle())
                        .transition(.move(edge: .leading))
                        .anchorPreference(key: DashboardGuideAnchorKey.self, value: .bounds) { [.sidebar: $0] }
                }
            }
        }
        .overlayPreferenceValue(DashboardGuideAnchorKey.self) { anchors in
            if model.showingGuide {
                DashboardGuideOverlay(model: model, step: $guideStep, anchors: anchors) {
                    finishGuide()
                }
            }
        }
        .frame(minHeight: 0)
        .font(Theme.small)
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button {
                    previewingSidebar = false
                    withAnimation(archiveAnimation) {
                        sidebarPinned.toggle()
                    }
                } label: {
                    Image(systemName: "sidebar.left")
                        .frame(width: 28, height: 26)
                        .contentShape(Rectangle())
                }
                .buttonStyle(TactilePressButtonStyle(scale: 0.92))
                .background {
                    SidebarHoverRegion(width: Self.sidebarWidth) {
                        guard previewingSidebar else { return }
                        withAnimation(archiveAnimation) { previewingSidebar = false }
                    }
                    .allowsHitTesting(false)
                }
                .onHover { inside in
                    guard inside, !sidebarPinned else { return }
                    withAnimation(archiveAnimation) { previewingSidebar = true }
                }
                .help(sidebarPinned ? "收起侧栏" : "悬停预览，点击固定侧栏")
                .accessibilityLabel(sidebarPinned ? "收起侧栏" : "展开侧栏")
            }
            DashboardToolbar(model: model) {
                withAnimation(archiveAnimation) {
                    selection = "live"
                }
            }
        }
        .onAppear(perform: handleAppear)
        .onDisappear(perform: handleDisappear)
        .onReceive(model.$archiveSummaries, perform: handleArchiveSummaries)
        .onReceive(model.$captureReportOrder, perform: handleCaptureOrder)
        .onReceive(model.$deviceAddress, perform: handleDeviceAddress)
        .onReceive(model.$activeSession, perform: handleActiveSession)
        .onReceive(model.$resumableSession) { resumableInfo = $0 }
        .onReceive(model.$guideRequestToken) { _ in
            guard model.showingGuide else { return }
            selection = "monitor"
            guideStep = .totalPower
            withAnimation(archiveAnimation) {
                guideRevealingSidebar = false
            }
        }
        .onChange(of: guideStep) { _, next in
            guard model.showingGuide else { return }
            withAnimation(archiveAnimation) {
                guideRevealingSidebar = (next == .sidebarAndSettings)
            }
        }
        .onChange(of: archivePortFilter) { _, _ in keepVisibleReport() }
        .onChange(of: onlyCurrentDevice) { _, _ in keepVisibleReport() }
        .onChange(of: showEmptyFragments) { _, _ in keepVisibleReport() }
        .onChange(of: selection) { _, value in loadReport(value) }
    }

    private func handleAppear() {
        model.loadCaptureSummaries()
        archiveSummaries = model.archiveSummaries
        archiveOrder = model.captureReportOrder
        rebuildArchiveEntries(summaries: model.archiveSummaries, order: model.captureReportOrder)
        archiveDevice = model.deviceAddress
        handleActiveSession(model.activeSession)
        resumableInfo = model.resumableSession
    }

    private func handleDisappear() {
        if model.showingGuide {
            finishGuide()
        }
        reportRequestID = UUID()
        reportRecords.removeAll(keepingCapacity: false)
        archiveSummaries.removeAll(keepingCapacity: false)
        sortedArchiveEntries.removeAll(keepingCapacity: false)
        model.logHistorySamplingSummary()
        model.clearChartProjection()
    }

    private func finishGuide() {
        withAnimation(archiveAnimation) {
            guideRevealingSidebar = false
            model.showingGuide = false
        }
        model.onGuideCompleted?()
    }

    private func handleArchiveSummaries(_ summaries: [CaptureArchiveSummary]) {
        archiveSummaries = summaries
        withAnimation(archiveAnimation) {
            rebuildArchiveEntries(summaries: summaries, order: archiveOrder)
        }
        if selection == "live", model.activeSession == nil,
           let saved = filteredArchiveRecords(sortedArchiveEntries).first {
            selection = saved.id
        } else {
            keepVisibleReport()
        }
    }

    private func handleCaptureOrder(_ order: [String]) {
        archiveOrder = order
        withAnimation(archiveAnimation) {
            rebuildArchiveEntries(summaries: archiveSummaries, order: order)
        }
    }

    private func handleDeviceAddress(_ address: String) {
        guard archiveDevice != address else { return }
        archiveDevice = address
        if selection == "live" { selection = "monitor" }
        if address.isEmpty { onlyCurrentDevice = false }
        if onlyCurrentDevice { keepVisibleReport() }
    }

    private func handleActiveSession(_ session: LiveSessionSnapshot?) {
        if let session {
            let title = (session.customTitle?.isEmpty == false) ? session.customTitle! : "当前充电段"
            let energy = captureEnergyText(session.energyWh)
            activeSessionInfo = (title, energy)
        } else {
            activeSessionInfo = nil
        }
    }

    private func renameEntry(_ entry: CaptureArchiveEntry) {
        let alert = NSAlert()
        alert.messageText = "重命名历史分段"
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        field.stringValue = entry.customTitle ?? ""
        field.placeholderString = "例如：MacBook 快充（留空恢复时间段）"
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        alert.addButton(withTitle: "保存")
        alert.addButton(withTitle: "取消")
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        model.renameCapture(groupID: entry.id, title: field.stringValue)
    }

    private func mergeWithOlder(newer: CaptureArchiveEntry, older: CaptureArchiveEntry) {
        model.mergeCaptures(newerID: newer.id, olderID: older.id) { targetID in
            guard let targetID else { return }
            withAnimation(archiveAnimation) {
                selection = targetID
            }
            loadReport(targetID)
        }
    }

    private func keepVisibleReport() {
        let records = filteredArchiveRecords(sortedArchiveEntries)
        if selection != "monitor", selection != "live", !records.contains(where: { $0.id == selection }) {
            selection = records.first?.id
        }
    }

    private func loadReport(_ id: String?) {
        reportRequestID = UUID()
        let request = reportRequestID
        reportRecords = []
        guard let id, id != "monitor", id != "live", sortedArchiveEntries.contains(where: { $0.id == id }) else { return }
        model.loadCaptureGroup(id) { result in
            guard reportRequestID == request, selection == id else { return }
            switch result {
            case .success(let records): reportRecords = records
            case .failure(let error): model.archiveError = "读取采集报告失败：\(error.localizedDescription)"
            }
        }
    }

    private func showReport(_ entry: CaptureArchiveEntry) {
        if let selected = entry.preferredReport(in: reportRecords, port: archivePortFilter) {
            CaptureResultController.shared.show(selected, records: reportRecords, model: model)
            return
        }
        model.loadCaptureGroup(entry.id) { result in
            switch result {
            case .success(let records):
                if let selected = entry.preferredReport(in: records, port: archivePortFilter) {
                    CaptureResultController.shared.show(selected, records: records, model: model)
                }
            case .failure(let error):
                model.archiveError = "读取采集报告失败：\(error.localizedDescription)"
            }
        }
    }

    private func deleteEntry(_ entry: CaptureArchiveEntry) {
        guard !deletingIDs.contains(entry.id) else { return }
        armedDeleteID = nil
        withAnimation(AppleMotion.hover) {
            _ = deletingIDs.insert(entry.id)
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(190))
            withAnimation(archiveAnimation) {
                sortedArchiveEntries.removeAll { $0.id == entry.id }
                deletingIDs.remove(entry.id)
                keepVisibleReport()
                if sortedArchiveEntries.isEmpty { isManagingArchives = false }
            }
            model.deleteCapture(entry.records)
        }
    }

    private func archiveRow(_ entry: CaptureArchiveEntry) -> some View {
        let deleting = deletingIDs.contains(entry.id)
        return ArchiveSidebarRow(
            entry: entry,
            isSelected: selection == entry.id,
            showDate: !archiveOrder.isEmpty,
            isManaging: isManagingArchives,
            isArmedForDelete: armedDeleteID == entry.id,
            isDeleting: deleting,
            onArmDelete: {
                withAnimation(archiveAnimation) {
                    armedDeleteID = armedDeleteID == entry.id ? nil : entry.id
                }
            },
            onConfirmDelete: {
                deleteEntry(entry)
            }
        )
        .tag(entry.id)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            if !isManagingArchives {
                Button(role: .destructive) {
                    deleteEntry(entry)
                } label: {
                    Label("删除", systemImage: "trash")
                }
            }
        }
    }

    private func dashboardSidebar(records: [CaptureArchiveEntry]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            List(selection: $selection.animation(archiveAnimation)) {
                Section("设备") {
                    Label("设备控制台", systemImage: "powerplug.portrait")
                        .tag("monitor")
                        .padding(.vertical, 5)
                }
                Section("记录与分析") {
                    if let activeSessionInfo {
                        HStack(spacing: 8) {
                            SidebarLiveDot()
                            Text(activeSessionInfo.title)
                                .fontWeight(.medium)
                                .lineLimit(1)
                            Spacer(minLength: 4)
                            Text(activeSessionInfo.energyText)
                                .font(.system(size: 11, weight: .semibold).monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        .tag("live")
                    }
                    HStack(spacing: 6) {
                        Label("历史记录", systemImage: "clock.arrow.circlepath")
                        Text("\(records.count)")
                            .font(.system(size: 11, weight: .medium).monospacedDigit())
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1)
                            .background(Theme.cardOn, in: Capsule())
                        Spacer(minLength: 0)
                        if !records.isEmpty {
                            Button {
                                withAnimation(archiveAnimation) {
                                    isManagingArchives.toggle()
                                    armedDeleteID = nil
                                }
                            } label: {
                                if isManagingArchives {
                                    Text("完成")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(Color.accentColor)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.accentColor.opacity(0.12), in: Capsule())
                                } else {
                                    Image(systemName: "trash")
                                        .font(.system(size: 11.5))
                                        .foregroundStyle(.secondary)
                                        .frame(width: 22, height: 22)
                                        .contentShape(Rectangle())
                                }
                            }
                            .buttonStyle(.plain)
                            .help(isManagingArchives ? "完成历史管理" : "管理或删除历史记录")
                            .accessibilityLabel(isManagingArchives ? "完成历史管理" : "管理或删除历史记录")
                        }
                        CaptureArchiveMenu(
                            model: model,
                            portFilter: $archivePortFilter,
                            onlyCurrentDevice: $onlyCurrentDevice,
                            showEmptyFragments: $showEmptyFragments,
                            hasSelectedDevice: !archiveDevice.isEmpty,
                            sortedByDate: archiveOrder.isEmpty
                        ) { byDate in
                            model.setCaptureReportOrder(byDate ? [] : sortedArchiveEntries.map(\.id))
                        }
                        .frame(width: 24, height: 22)
                    }
                    .selectionDisabled()
                    if records.isEmpty {
                        Text("暂无记录").foregroundStyle(.secondary).selectionDisabled()
                    } else if !archiveOrder.isEmpty {
                        ForEach(records, content: archiveRow).onMove(perform: moveReports)
                    }
                }
                if archiveOrder.isEmpty {
                    let days = Dictionary(grouping: records) { Calendar.current.startOfDay(for: $0.summary.startedAt) }
                    ForEach(days.keys.sorted(by: >), id: \.self) { day in
                        Section(day.formatted(.dateTime.year().month().day())) {
                            ForEach(days[day] ?? [], content: archiveRow)
                        }
                    }
                }
            }
            .contextMenu(forSelectionType: String.self) { ids in
                if let targetID = ids.first,
                   let idx = records.firstIndex(where: { $0.id == targetID }) {
                    let entry = records[idx]
                    Button {
                        showReport(entry)
                    } label: {
                        Label("独立窗口打开", systemImage: "macwindow")
                    }
                    Button {
                        renameEntry(entry)
                    } label: {
                        Label("重命名 / 备注…", systemImage: "pencil")
                    }
                    if idx + 1 < records.count,
                       records[idx + 1].summary.deviceAddress == entry.summary.deviceAddress {
                        let older = records[idx + 1]
                        Button {
                            mergeWithOlder(newer: entry, older: older)
                        } label: {
                            Label("向下合并相邻段", systemImage: "arrow.triangle.merge")
                        }
                    }
                    Divider()
                    Button(role: .destructive) {
                        deleteEntry(entry)
                    } label: {
                        Label("删除分段", systemImage: "trash")
                    }
                }
            } primaryAction: { ids in
                if let entry = records.first(where: { ids.contains($0.id) }) {
                    showReport(entry)
                }
            }
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
            DashboardSidebarStatus(model: model)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

}

private struct ArchiveSidebarRow: View {
    let entry: CaptureArchiveEntry
    let isSelected: Bool
    let showDate: Bool
    let isManaging: Bool
    let isArmedForDelete: Bool
    let isDeleting: Bool
    let onArmDelete: () -> Void
    let onConfirmDelete: () -> Void

    var body: some View {
        let portItems = entry.records.map { (portIndex: $0.portIndex, active: $0.energyWh > 0) }
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                if showDate {
                    HStack(spacing: 5) {
                        Text(entry.title)
                            .font(.system(size: 10.5).monospacedDigit())
                            .foregroundStyle(isSelected ? Color.white.opacity(0.78) : .secondary)
                            .fixedSize(horizontal: true, vertical: false)
                        if let tag = entryTagText {
                            segmentTag(tag)
                        }
                        Spacer(minLength: 0)
                    }
                }
                Text(entry.displayTitle)
                    .font(.system(size: 12.5, weight: .semibold).monospacedDigit())
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                HStack(alignment: .center, spacing: 5) {
                    Text(entry.energyText)
                        .font(.system(size: 12, weight: .medium).monospacedDigit())
                        .foregroundStyle(isSelected ? Color.white.opacity(0.94) : .secondary)
                        .fixedSize(horizontal: true, vertical: false)
                    if !showDate, let tag = entryTagText {
                        segmentTag(tag)
                    }
                    Spacer(minLength: 4)
                    if !isManaging {
                        MiniPortBayIndicator(ports: portItems, isSelected: isSelected)
                            .transition(.opacity)
                    }
                }
            }

            if isManaging {
                Group {
                    if isArmedForDelete {
                        Button(action: onConfirmDelete) {
                            Text("删除")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Theme.bad, in: Capsule())
                        }
                        .buttonStyle(TactilePressButtonStyle(scale: 0.92))
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                    } else {
                        Button(action: onArmDelete) {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 15))
                                .foregroundStyle(isSelected ? Color.white : Theme.bad)
                                .frame(width: 22, height: 22)
                                .contentShape(Circle())
                        }
                        .buttonStyle(TactilePressButtonStyle(scale: 0.92))
                        .help("移除此条记录")
                        .accessibilityLabel("删除 \(entry.periodText)")
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                    }
                }
                .fixedSize()
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .padding(.vertical, 3)
        .contentShape(Rectangle())
        .opacity(isDeleting ? 0 : 1)
        .scaleEffect(isDeleting ? 0.95 : 1.0, anchor: .leading)
        .offset(x: isDeleting ? -18 : 0)
        .allowsHitTesting(!isDeleting)
        .help("\(entry.summary.deviceLabel)\n\(entry.periodText)\n已保存 \(entry.records.count) 个端口 · \(entry.energyText)")
        .accessibilityLabel("\(entry.summary.deviceLabel)，\(entry.periodText)，\(entry.energyText)")
    }

    private var entryTagText: String? {
        if entry.isResumed { return "已续接" }
        if entry.summary.reason == .stopped { return "手动切段" }
        return nil
    }

    private func segmentTag(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .medium))
            .foregroundStyle(isSelected ? Color.white : .secondary)
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(isSelected ? Color.white.opacity(0.20) : Theme.cardOn, in: Capsule())
    }
}

private struct SidebarLiveDot: View {
    @ViewState private var pulsing = false

    var body: some View {
        ZStack {
            if NSApp.isActive {
                Circle()
                    .stroke(Color.red.opacity(pulsing ? 0 : 0.55), lineWidth: 1.5)
                    .frame(width: 8, height: 8)
                    .scaleEffect(pulsing ? 2.0 : 1.0)
            }
            Circle()
                .fill(Color.red)
                .frame(width: 7, height: 7)
        }
        .frame(width: 14, height: 14)
        .onAppear {
            withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) {
                pulsing = true
            }
        }
    }
}

private struct SidebarHoverRegion: NSViewRepresentable {
    let width: CGFloat
    let onExit: () -> Void

    func makeNSView(context: Context) -> TrackingView {
        let view = TrackingView()
        view.width = width
        return view
    }

    func updateNSView(_ view: TrackingView, context: Context) {
        view.onExit = onExit
    }

    static func dismantleNSView(_ view: TrackingView, coordinator: ()) {
        view.resetSidebarTracking(in: nil)
    }

    final class TrackingView: NSView {
        var width: CGFloat = 0
        var onExit: (() -> Void)?
        private weak var trackedView: NSView?
        private var areas: [NSTrackingArea] = []
        private var dismissal: Task<Void, Never>?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            updateSidebarTrackingAreas()
        }

        override func updateTrackingAreas() {
            super.updateTrackingAreas()
            updateSidebarTrackingAreas()
        }

        func updateSidebarTrackingAreas() {
            guard let window, var root = window.contentView else {
                resetSidebarTracking(in: nil)
                return
            }
            while let parent = root.superview { root = parent }
            var sidebar = window.contentLayoutRect
            sidebar.size.width = min(width, sidebar.width)
            let rects = [convert(bounds, to: root), root.convert(sidebar, from: nil)]
            guard trackedView !== root || areas.map(\.rect) != rects else { return }
            resetSidebarTracking(in: root)
            for rect in rects {
                let area = NSTrackingArea(rect: rect, options: [.mouseEnteredAndExited, .activeAlways],
                                          owner: self, userInfo: nil)
                areas.append(area)
                root.addTrackingArea(area)
            }
        }

        func resetSidebarTracking(in root: NSView?) {
            if root !== trackedView { dismissal?.cancel() }
            for area in areas { trackedView?.removeTrackingArea(area) }
            areas.removeAll()
            trackedView = root
        }

        override func mouseEntered(with event: NSEvent) {
            dismissal?.cancel()
        }

        override func mouseExited(with event: NSEvent) {
            guard let window, let exited = event.trackingArea, areas.contains(exited) else { return }
            dismissal?.cancel()
            let content = window.contentLayoutRect
            let titleBar = NSRect(x: content.minX, y: content.maxY, width: width,
                                  height: window.frame.height - content.maxY)
            guard titleBar.contains(event.locationInWindow) else { dismissIfOutside(); return }
            // 斜向移入列表时，允许指针短暂经过按钮旁的标题栏。
            dismissal = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .milliseconds(220))
                if !Task.isCancelled { self?.dismissIfOutside() }
            }
        }

        private func dismissIfOutside() {
            guard let window, let root = trackedView else { return }
            let point = root.convert(window.mouseLocationOutsideOfEventStream, from: nil)
            if areas.contains(where: { NSMouseInRect(point, $0.rect, root.isFlipped) }) { return }
            onExit?()
        }
    }
}

private struct CaptureArchiveMenu: NSViewRepresentable {
    let model: PanelModel
    @Binding var portFilter: Int
    @Binding var onlyCurrentDevice: Bool
    @Binding var showEmptyFragments: Bool
    let hasSelectedDevice: Bool
    let sortedByDate: Bool
    let onSort: (Bool) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> NSPopUpButton {
        let button = NSPopUpButton(frame: .zero, pullsDown: true)
        button.isBordered = false
        button.imagePosition = .imageOnly
        button.controlSize = .small
        button.font = .systemFont(ofSize: 13)
        button.setAccessibilityLabel("按设备、端口筛选及排序")
        button.toolTip = "按设备、端口筛选及排序"

        let menu = NSMenu()
        menu.autoenablesItems = false
        menu.font = .systemFont(ofSize: 13)
        menu.delegate = context.coordinator
        let trigger = NSMenuItem(title: "", action: nil, keyEquivalent: "")
        trigger.image = NSImage(systemSymbolName: "line.3.horizontal.decrease", accessibilityDescription: nil)
        menu.addItem(trigger)

        let ports = NSMenu(title: "端口")
        ports.autoenablesItems = false
        ports.font = menu.font
        ports.delegate = context.coordinator
        for port in 0...4 {
            let item = NSMenuItem(title: port == 0 ? "全部端口" : PortData.portName(port),
                                  action: #selector(Coordinator.selectPort(_:)), keyEquivalent: "")
            item.tag = port
            item.target = context.coordinator
            ports.addItem(item)
        }
        let portItem = NSMenuItem(title: "端口", action: nil, keyEquivalent: "")
        portItem.submenu = ports
        menu.addItem(portItem)
        let device = NSMenuItem(title: "仅显示当前设备", action: #selector(Coordinator.toggleDeviceFilter(_:)),
                                keyEquivalent: "")
        device.target = context.coordinator
        menu.addItem(device)
        let fragments = NSMenuItem(title: "显示空载片段", action: #selector(Coordinator.toggleEmptyFragments(_:)),
                                   keyEquivalent: "")
        fragments.target = context.coordinator
        menu.addItem(fragments)
        menu.addItem(.separator())
        let sort = NSMenuItem(title: "按日期从新到旧", action: #selector(Coordinator.sortByDate(_:)), keyEquivalent: "")
        sort.target = context.coordinator
        menu.addItem(sort)
        let custom = NSMenuItem(title: "自定义顺序（拖放）", action: #selector(Coordinator.customOrder(_:)), keyEquivalent: "")
        custom.target = context.coordinator
        menu.addItem(custom)
        button.menu = menu
        return button
    }

    func updateNSView(_ view: NSPopUpButton, context: Context) {
        context.coordinator.parent = self
    }

    final class Coordinator: NSObject, NSMenuDelegate {
        var parent: CaptureArchiveMenu
        init(_ parent: CaptureArchiveMenu) { self.parent = parent }

        func menuNeedsUpdate(_ menu: NSMenu) {
            for item in menu.items {
                if item.action == #selector(selectPort(_:)) {
                    if item.tag > 0 { item.title = parent.model.displayPortName(item.tag) }
                    item.state = parent.portFilter == item.tag ? .on : .off
                } else if item.action == #selector(toggleDeviceFilter(_:)) {
                    item.isEnabled = parent.hasSelectedDevice
                    item.state = parent.onlyCurrentDevice ? .on : .off
                } else if item.action == #selector(toggleEmptyFragments(_:)) {
                    item.state = parent.showEmptyFragments ? .on : .off
                } else if item.action == #selector(sortByDate(_:)) {
                    item.state = parent.sortedByDate ? .on : .off
                } else if item.action == #selector(customOrder(_:)) {
                    item.state = parent.sortedByDate ? .off : .on
                }
            }
        }

        @objc func selectPort(_ sender: NSMenuItem) { parent.portFilter = sender.tag }
        @objc func toggleDeviceFilter(_ sender: NSMenuItem) { parent.onlyCurrentDevice.toggle() }
        @objc func toggleEmptyFragments(_ sender: NSMenuItem) { parent.showEmptyFragments.toggle() }
        @objc func sortByDate(_ sender: NSMenuItem) { parent.onSort(true) }
        @objc func customOrder(_ sender: NSMenuItem) { parent.onSort(false) }
    }
}

private struct RestartResumeBanner: View {
    let model: PanelModel
    let info: ResumableSessionInfo

    var body: some View {
        let gapMinutes = max(1, Int(Date().timeIntervalSince(info.endedAt) / 60))
        let name = info.customTitle ?? info.endedAt.formatted(.dateTime.hour().minute())
        HStack(spacing: 10) {
            Image(systemName: "clock.arrow.2.circlepath")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Color.accentColor)
            Text("上次记录「\(name)」中断于 \(info.endedAt.formatted(.dateTime.hour().minute()))（距今约 \(gapMinutes) 分钟 · \(captureEnergyText(info.energyWh))）")
                .font(.system(size: 12, weight: .medium).monospacedDigit())
                .lineLimit(1)
            Spacer(minLength: 8)
            Button("开启新一段") {
                model.resolveResumableSession(resume: false)
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            Button("继续上一段") {
                model.resolveResumableSession(resume: true)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .background(.ultraThinMaterial)
        .overlay(alignment: .bottom) { Divider() }
    }
}

private struct DashboardToolbar: ToolbarContent {
    @ObservedObject var model: PanelModel
    let onOpenLiveSession: () -> Void
    @ViewState private var showRecordingMenu = false

    var body: some ToolbarContent {
        ToolbarSpacer(.flexible, placement: .primaryAction)
        ToolbarItemGroup(placement: .primaryAction) {
            autoRecordingCapsule
            Button { model.reconnect() } label: {
                Label("重新连接", systemImage: "arrow.clockwise")
            }
            .disabled(model.device?.profile.enabled != true)
            .help("重新连接充电器 · ⌘R")
            .keyboardShortcut("r", modifiers: .command)
            Button { model.startGuide() } label: {
                Label("新手引导", systemImage: "questionmark.circle")
            }
            .help("新手引导")
        }
    }

    private var autoRecordingCapsule: some View {
        let dotColor: Color
        let labelText: String
        switch model.recordingStatus {
        case .disconnected:
            dotColor = .secondary.opacity(0.55)
            labelText = "未连接"
        case .paused:
            dotColor = .orange
            labelText = "记录已暂停"
        case .waitingForLoad:
            dotColor = .secondary
            labelText = "待机分段"
        case .recording(_, let wh, _, let idleLeft, let customTitle):
            dotColor = idleLeft != nil ? .orange : Theme.ok
            if let idleLeft {
                labelText = "空载 \(idleLeft)s 后切段"
            } else if let customTitle, !customTitle.isEmpty {
                labelText = "\(customTitle) · \(captureEnergyText(wh))"
            } else {
                labelText = "自动记录 · \(captureEnergyText(wh))"
            }
        }

        let isPaused = model.recordingStatus == .paused
        let hasActive = model.activeSession != nil

        return OptionPopoverButton(isPresented: $showRecordingMenu, popoverWidth: 196) {
            HStack(spacing: 6) {
                Circle()
                    .fill(dotColor)
                    .frame(width: 7, height: 7)
                Text(labelText)
                    .font(.system(size: 12, weight: .medium).monospacedDigit())
                    .lineLimit(1)
            }
        } popoverContent: {
            VStack(alignment: .leading, spacing: 4) {
                Text("自动分段记录")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.bottom, 2)
                if hasActive {
                    popoverMenuRow("查看当前充电段", icon: "waveform.path.ecg") {
                        showRecordingMenu = false
                        onOpenLiveSession()
                    }
                    popoverMenuRow("备注本段名称…", icon: "pencil") {
                        showRecordingMenu = false
                        model.renameActiveSession()
                    }
                    popoverMenuRow("立即切分新段", icon: "scissors") {
                        showRecordingMenu = false
                        model.splitSession()
                    }
                    Divider().padding(.vertical, 2)
                }
                popoverMenuRow(isPaused ? "恢复自动记录" : "暂停自动记录",
                               icon: isPaused ? "play.circle" : "pause.circle") {
                    showRecordingMenu = false
                    model.toggleRecordingPaused()
                }
            }
            .padding(10)
        }
        .fixedSize()
        .disabled(model.recordingStatus == .disconnected)
        .help("自动分段状态与分段操作")
    }

    private func popoverMenuRow(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .font(.system(size: 12))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct DashboardSidebarStatus: View {
    @ObservedObject var model: PanelModel
    @ViewState private var deviceMenuExpanded = false
    @ViewState private var deviceHovered = false
    @ViewState private var settingsHovered = false
    @ViewState private var hoveredAction: String?
    private var springAnim: Animation? {
        AppleMotion.surface
    }

    var body: some View {
        let title = model.devices.count > 1
            ? (model.device?.profile.shortLabel ?? "选择设备")
            : (model.device?.profile.displayName ?? "未配对设备")

        VStack(alignment: .leading, spacing: 6) {
            if deviceMenuExpanded {
                deviceDrawer
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .bottom)).combined(with: .scale(scale: 0.97, anchor: .bottom)),
                        removal: .opacity.combined(with: .move(edge: .bottom))
                    ))
            }

            Button {
                withAnimation(springAnim) {
                    deviceMenuExpanded.toggle()
                }
            } label: {
                HStack(spacing: 9) {
                    ChargerThumbnailView(width: 24, height: 32)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Text(title)
                                .fontWeight(.medium)
                                .lineLimit(1)
                                .truncationMode(.middle)
                            Spacer(minLength: 2)
                            Image(systemName: "chevron.up")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(.secondary)
                                .rotationEffect(.degrees(deviceMenuExpanded ? 180 : 0))
                                .animation(springAnim, value: deviceMenuExpanded)
                        }
                        HStack(spacing: 5) {
                            ConnectionStatusDot(connected: model.snapshot.connected)
                            Text(model.snapshot.connected ? "蓝牙已连接" : model.snapshot.status)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    (deviceMenuExpanded || deviceHovered) ? Theme.cardOn : Color.clear,
                    in: RoundedRectangle(cornerRadius: 9)
                )
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, -8)
            .onHover { inside in
                withAnimation(AppleMotion.hover) {
                    deviceHovered = inside
                }
            }
            .accessibilityLabel("设备菜单：\(title)")

            Button {
                if deviceMenuExpanded {
                    withAnimation(springAnim) { deviceMenuExpanded = false }
                }
                model.onShowSettings?()
            } label: {
                Label("设备设置", systemImage: "gearshape")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(settingsHovered ? Theme.cardOn : Color.clear, in: RoundedRectangle(cornerRadius: 7))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, -8)
            .onHover { settingsHovered = $0 }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
        .animation(springAnim, value: deviceMenuExpanded)
        .overlay(alignment: .top) { Divider() }
    }

    private var deviceDrawer: some View {
        VStack(alignment: .leading, spacing: 2) {
            if !model.devices.isEmpty {
                ForEach(model.devices) { choice in
                    let selected = choice.id == model.deviceAddress
                    let id = "device-\(choice.id)"
                    Button {
                        withAnimation(springAnim) { deviceMenuExpanded = false }
                        model.onSelectDevice?(choice.id)
                    } label: {
                        HStack(spacing: 7) {
                            Circle()
                                .fill(choice.connected ? Theme.ok : Color.secondary.opacity(0.6))
                                .frame(width: 6, height: 6)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(choice.profile.displayName)
                                    .font(.system(size: 12, weight: selected ? .semibold : .regular))
                                    .lineLimit(1)
                                if model.devices.count > 1 {
                                    Text("\(choice.profile.mac.suffix(5)) · \(choice.status)")
                                        .font(.system(size: 10))
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                            Spacer(minLength: 4)
                            if selected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10.5, weight: .semibold))
                                    .foregroundStyle(Color.accentColor)
                            }
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(hoveredAction == id ? Theme.cardOn : Color.clear, in: RoundedRectangle(cornerRadius: 7))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .onHover { hoveredAction = $0 ? id : (hoveredAction == id ? nil : hoveredAction) }
                }
                Divider().padding(.vertical, 3)
            }

            if let device = model.device {
                drawerAction("改名", icon: "pencil", id: "rename") {
                    model.onRenameDevice?()
                }
                drawerAction("重新配对", icon: "arrow.triangle.2.circlepath", id: "pair") {
                    model.onPair?()
                }
                drawerAction(device.profile.enabled ? "停用设备" : "启用设备",
                             icon: device.profile.enabled ? "pause.circle" : "play.circle", id: "toggle") {
                    model.onToggleDevice?()
                }
                drawerAction("添加设备", icon: "plus.circle", id: "add") {
                    model.onAddDevice?()
                }
                drawerAction("忘记设备", icon: "trash", tint: Theme.bad, id: "forget") {
                    model.onForgetDevice?()
                }
            } else {
                drawerAction("添加设备", icon: "plus.circle", id: "add") {
                    model.onAddDevice?()
                }
            }
        }
        .padding(6)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 11))
        .overlay(RoundedRectangle(cornerRadius: 11).stroke(Theme.border, lineWidth: 1))
    }

    private func drawerAction(_ title: String, icon: String, tint: Color = .primary, id: String,
                              action: @escaping () -> Void) -> some View {
        Button {
            withAnimation(springAnim) { deviceMenuExpanded = false }
            action()
        } label: {
            Label(title, systemImage: icon)
                .font(.system(size: 12))
                .foregroundStyle(tint)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(hoveredAction == id ? (tint == Theme.bad ? Theme.bad.opacity(0.10) : Theme.cardOn) : Color.clear,
                            in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hoveredAction = $0 ? id : (hoveredAction == id ? nil : hoveredAction) }
    }
}
