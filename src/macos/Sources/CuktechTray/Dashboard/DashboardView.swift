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
    @ViewState private var archiveDevice = ""
    @ViewState private var undoableDeletion: UndoableArchiveDeletion?
    @ViewState private var archiveSummaries: [CaptureArchiveSummary] = []
    @ViewState private var sortedArchiveEntries: [CaptureArchiveEntry] = []
    @ViewState private var reportRecords: [CaptureResult] = []
    @ViewState private var reportRequestID = UUID()
    @ViewState private var archiveOrder: [String] = []
    @ViewState private var captureStart: Date?
    @ViewState private var capturing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private func rebuildArchiveEntries(summaries: [CaptureArchiveSummary], order: [String]) {
        let groups = Dictionary(grouping: summaries, by: \.archiveGroupID)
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
            (!onlyCurrentDevice || entry.summary.deviceAddress == archiveDevice) &&
            (archivePortFilter == 0 || entry.records.contains { $0.portIndex == archivePortFilter })
        }
    }

    private var archiveAnimation: Animation? {
        reduceMotion ? nil : .easeInOut(duration: 0.18)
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
                    .background(WindowBackdrop(material: .sidebar, blendingMode: .withinWindow,
                                                clearsWindowBackground: false).ignoresSafeArea(edges: .top))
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
                    } else {
                        CaptureArchiveView(model: model, selection: selection, records: records,
                                           reportRecords: reportRecords, portFilter: archivePortFilter, compact: compact)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background(WindowBackdrop(material: .windowBackground, blendingMode: .withinWindow,
                                       clearsWindowBackground: false).ignoresSafeArea(edges: .top))
            .overlay(alignment: .leading) {
                if previewingSidebar {
                    dashboardSidebar(records: records)
                        .frame(width: Self.sidebarWidth)
                        .background(.regularMaterial)
                        .overlay(alignment: .trailing) { Divider() }
                        .contentShape(Rectangle())
                        .transition(.move(edge: .leading))
                }
            }
        }
        .frame(minHeight: 0)
        .font(Theme.small)
        .toolbar {
            ToolbarItem(placement: .navigation) {
                Button {
                    previewingSidebar = false
                    sidebarPinned.toggle()
                } label: {
                    Image(systemName: "sidebar.left")
                        .frame(width: 28, height: 26)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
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
            DashboardToolbar(model: model)
        }
        .onAppear {
            model.loadCaptureSummaries()
            archiveSummaries = model.archiveSummaries
            archiveOrder = model.captureReportOrder
            rebuildArchiveEntries(summaries: model.archiveSummaries, order: model.captureReportOrder)
            archiveDevice = model.deviceAddress
            undoableDeletion = model.undoableDeletion
        }
        .onDisappear {
            model.commitPendingArchiveDeletion()
            reportRequestID = UUID()
            reportRecords.removeAll(keepingCapacity: false)
            archiveSummaries.removeAll(keepingCapacity: false)
            sortedArchiveEntries.removeAll(keepingCapacity: false)
            model.logHistorySamplingSummary()
            model.clearChartProjection()
        }
        .onReceive(model.$archiveSummaries) { summaries in
            archiveSummaries = summaries
            rebuildArchiveEntries(summaries: summaries, order: archiveOrder)
            if selection == "live", let captureStart,
               let saved = summaries.first(where: {
                   $0.deviceAddress == archiveDevice && $0.startedAt == captureStart && $0.reason != .automatic
               }) {
                selection = saved.archiveGroupID
            } else {
                keepVisibleReport()
            }
        }
        .onReceive(model.$captureReportOrder) {
            archiveOrder = $0
            rebuildArchiveEntries(summaries: archiveSummaries, order: $0)
        }
        .onReceive(model.$deviceAddress) { address in
            guard archiveDevice != address else { return }
            archiveDevice = address
            if selection == "live" { selection = "monitor" }
            if address.isEmpty { onlyCurrentDevice = false }
            if onlyCurrentDevice { keepVisibleReport() }
        }
        .onReceive(model.$capturePort) { port in
            capturing = port != nil
            if capturing {
                captureStart = model.captureStartedAt
                selection = "live"
            }
        }
        .onReceive(model.$undoableDeletion) { deletion in
            withAnimation(archiveAnimation) {
                undoableDeletion = deletion
            }
        }
        .onChange(of: archivePortFilter) { _, _ in keepVisibleReport() }
        .onChange(of: onlyCurrentDevice) { _, _ in keepVisibleReport() }
        .onChange(of: selection) { _, value in loadReport(value) }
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

    private func quickDelete(_ entry: CaptureArchiveEntry) {
        withAnimation(archiveAnimation) {
            model.quickDeleteCapture(entry)
        }
    }

    private func archiveRow(_ entry: CaptureArchiveEntry) -> some View {
        ArchiveSidebarRow(
            model: model,
            entry: entry,
            isSelected: selection == entry.id,
            showDate: !archiveOrder.isEmpty
        ) {
            quickDelete(entry)
        }
        .tag(entry.id)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                quickDelete(entry)
            } label: {
                Label("删除", systemImage: "trash")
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
                Section("采集与分析") {
                    if capturing {
                        HStack(spacing: 8) {
                            SidebarLiveDot()
                            Text("正在采集")
                                .foregroundStyle(.red)
                                .fontWeight(.medium)
                        }
                        .tag("live")
                    } else if selection == "live" {
                        Label("采集已结束", systemImage: "stop.circle").tag("live")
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
                        CaptureArchiveMenu(model: model, portFilter: $archivePortFilter, onlyCurrentDevice: $onlyCurrentDevice,
                                           hasSelectedDevice: !archiveDevice.isEmpty, sortedByDate: archiveOrder.isEmpty) { byDate in
                            model.setCaptureReportOrder(byDate ? [] : sortedArchiveEntries.map(\.id))
                        }
                        .frame(width: 28, height: 22)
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
            .onDeleteCommand {
                if let id = selection, let entry = records.first(where: { $0.id == id }) {
                    quickDelete(entry)
                }
            }
            .contextMenu(forSelectionType: String.self) { ids in
                if let entry = records.first(where: { ids.contains($0.id) }) {
                    Button(role: .destructive) {
                        quickDelete(entry)
                    } label: {
                        Label("删除本次报告", systemImage: "trash")
                    }
                }
            } primaryAction: { ids in
                if let entry = records.first(where: { ids.contains($0.id) }) {
                    showReport(entry)
                }
            }
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
            if let deletion = undoableDeletion {
                SidebarUndoBanner(
                    deletion: deletion,
                    onUndo: {
                        if let restored = model.undoQuickDeleteCapture() {
                            withAnimation(archiveAnimation) { selection = restored }
                        }
                    },
                    onDismiss: {
                        withAnimation(archiveAnimation) { model.commitPendingArchiveDeletion() }
                    }
                )
                .padding(.horizontal, 10)
                .padding(.bottom, 8)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
            DashboardSidebarStatus(model: model)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

}

private struct ArchiveSidebarRow: View {
    @ObservedObject var model: PanelModel
    let entry: CaptureArchiveEntry
    let isSelected: Bool
    let showDate: Bool
    let onDelete: () -> Void
    @ViewState private var isHovered = false
    @ViewState private var deleteHovered = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 4) {
                Text(entry.timeRange)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                Spacer(minLength: 4)
                Button(action: onDelete) {
                    Image(systemName: "trash")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(deleteButtonForeground)
                        .frame(width: 22, height: 22)
                        .background(deleteButtonBackground, in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .opacity(isHovered ? 1 : 0)
                .scaleEffect(isHovered ? 1 : 0.85)
                .allowsHitTesting(isHovered)
                .onHover { deleteHovered = $0 }
                .help("快速删除本次报告")
                .accessibilityLabel("删除 \(entry.periodText)")
            }
            HStack(spacing: 5) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(isSelected ? Color.white.opacity(0.9) : Color.orange)
                Text(entry.energyText)
                    .fontWeight(.medium)
                    .foregroundStyle(isSelected ? Color.white.opacity(0.92) : .secondary)
                if entry.summary.reason == .automatic {
                    Label("自动", systemImage: "sparkles")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(isSelected ? Color.white : .secondary)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1.5)
                        .background(isSelected ? Color.white.opacity(0.20) : Theme.cardOn, in: Capsule())
                }
                if showDate {
                    Text(entry.title)
                        .font(.system(size: 11))
                        .foregroundStyle(isSelected ? Color.white.opacity(0.8) : .secondary)
                        .lineLimit(1)
                }
            }
            HStack(spacing: 7) {
                ForEach(entry.records) { record in
                    let color = Theme.portColors[max(0, min(3, record.portIndex - 1))]
                    let active = record.energyWh > 0
                    HStack(spacing: 3) {
                        Circle()
                            .fill(color.opacity(active ? 1.0 : 0.45))
                            .frame(width: 5, height: 5)
                            .overlay {
                                if isSelected {
                                    Circle().stroke(Color.white.opacity(0.55), lineWidth: 0.6)
                                }
                            }
                        Text(model.archivePortName(record.portIndex, address: record.deviceAddress, fallback: record.portName))
                            .font(.system(size: 11))
                            .foregroundStyle(isSelected ? Color.white.opacity(active ? 0.92 : 0.7) : Color.secondary.opacity(active ? 1.0 : 0.65))
                            .lineLimit(1)
                    }
                }
            }
        }
        .font(Theme.small.monospacedDigit())
        .padding(.vertical, 3)
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.14)) {
                isHovered = hovering
                if !hovering { deleteHovered = false }
            }
        }
        .help("\(entry.summary.deviceLabel)\n\(entry.periodText)\n已保存 \(entry.records.count) 个端口 · \(entry.energyText)")
        .accessibilityLabel("\(entry.summary.deviceLabel)，\(entry.periodText)，\(entry.energyText)")
    }

    private var deleteButtonForeground: Color {
        if isSelected {
            return Color.white.opacity(deleteHovered ? 1.0 : 0.88)
        }
        return deleteHovered ? Theme.bad : .secondary
    }

    private var deleteButtonBackground: Color {
        if isSelected {
            return Color.white.opacity(deleteHovered ? 0.28 : 0.16)
        }
        return deleteHovered ? Theme.bad.opacity(0.14) : Color.primary.opacity(0.06)
    }
}

private struct SidebarLiveDot: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var pulsing = false

    var body: some View {
        ZStack {
            if !reduceMotion && NSApp.isActive {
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
            guard !reduceMotion else { return }
            withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) {
                pulsing = true
            }
        }
    }
}

private struct SidebarUndoBanner: View {
    let deletion: UndoableArchiveDeletion
    let onUndo: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "trash")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            Text("已删除 \(deletion.label)")
                .font(.system(size: 11).monospacedDigit())
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
            Spacer(minLength: 4)
            Button("撤销", action: onUndo)
                .buttonStyle(.borderless)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.accentColor)
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .frame(width: 16, height: 16)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("关闭删除提示")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 9))
        .overlay(RoundedRectangle(cornerRadius: 9).stroke(Theme.border, lineWidth: 1))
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
                } else if item.action == #selector(sortByDate(_:)) {
                    item.state = parent.sortedByDate ? .on : .off
                } else if item.action == #selector(customOrder(_:)) {
                    item.state = parent.sortedByDate ? .off : .on
                }
            }
        }

        @objc func selectPort(_ sender: NSMenuItem) { parent.portFilter = sender.tag }
        @objc func toggleDeviceFilter(_ sender: NSMenuItem) { parent.onlyCurrentDevice.toggle() }
        @objc func sortByDate(_ sender: NSMenuItem) { parent.onSort(true) }
        @objc func customOrder(_ sender: NSMenuItem) { parent.onSort(false) }
    }
}

private struct DashboardToolbar: ToolbarContent {
    @ObservedObject var model: PanelModel

    var body: some ToolbarContent {
        ToolbarSpacer(.flexible, placement: .primaryAction)
        ToolbarItemGroup(placement: .primaryAction) {
            if model.capturePort != nil {
                Button { model.stopCapture() } label: {
                    Label("结束采集", systemImage: "stop.circle.fill")
                }
                .tint(.red)
            } else {
                Menu {
                    Section("开始四口采集并查看") {
                        ForEach(1...4, id: \.self) { port in
                            Button(model.displayPortName(port)) { model.startCapture(port: port) }
                        }
                    }
                } label: {
                    Label("开始四口采集", systemImage: "record.circle")
                } primaryAction: {
                    model.startCapture()
                }
                .help("开始四口采集并查看 \(model.displayPortName(model.detailPort))，展开菜单可选其他端口")
                .disabled(!model.snapshot.connected)
            }
            Button { model.reconnect() } label: {
                Label("重新连接", systemImage: "arrow.clockwise")
            }
            .disabled(model.device?.profile.enabled != true)
            .help("重新连接充电器 · ⌘R")
            .keyboardShortcut("r", modifiers: .command)
        }
    }
}

private struct DashboardSidebarStatus: View {
    @ObservedObject var model: PanelModel
    @ViewState private var settingsHovered = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            DeviceSelectionMenu(model: model)
            HStack(spacing: 8) {
                Circle().fill(model.snapshot.connected ? Theme.ok : Color.secondary).frame(width: 8, height: 8)
                Text(model.snapshot.connected ? "蓝牙已连接" : model.snapshot.status)
                    .foregroundStyle(.secondary).lineLimit(1)
            }
            Button { model.onShowSettings?() } label: {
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
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Divider() }
    }
}
