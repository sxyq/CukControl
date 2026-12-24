import AppKit
import SwiftUI
import CuktechCore

struct DashboardView: View {
    let model: PanelModel
    @ObservedObject var discovery: WizardModel
    @ViewState private var selection: String? = "monitor"
    @ViewState private var archivePortFilter = 0
    @ViewState private var onlyCurrentDevice = false
    @ViewState private var archiveDevice = ""
    @ViewState private var pendingDeletion: CaptureArchiveEntry?
    @ViewState private var archiveSummaries: [CaptureArchiveSummary] = []
    @ViewState private var sortedArchiveEntries: [CaptureArchiveEntry] = []
    @ViewState private var reportRecords: [CaptureResult] = []
    @ViewState private var reportRequestID = UUID()
    @ViewState private var archiveOrder: [String] = []
    @ViewState private var activeCapturePort: Int?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private func rebuildArchiveEntries(summaries: [CaptureArchiveSummary], order: [String]) {
        let groups = Dictionary(grouping: summaries, by: \.archiveGroupID)
        var entries = groups.values.map { CaptureArchiveEntry(summaries: $0.sorted { $0.portIndex < $1.portIndex }) }
        let order = Dictionary(uniqueKeysWithValues: order.enumerated().map { ($1, $0) })
        entries.sort {
            let left = order[$0.id] ?? Int.max, right = order[$1.id] ?? Int.max
            if left != right { return left < right }
            return $0.record.startedAt > $1.record.startedAt
        }
        sortedArchiveEntries = entries
    }

    private func filteredArchiveRecords(_ entries: [CaptureArchiveEntry]) -> [CaptureArchiveEntry] {
        entries.filter { entry in
            (!onlyCurrentDevice || entry.record.deviceAddress == archiveDevice) &&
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
        NavigationSplitView {
            dashboardSidebar(records: records)
                .background(WindowBackdrop(material: .sidebar, blendingMode: .withinWindow,
                                            clearsWindowBackground: false).ignoresSafeArea(edges: .top))
                .navigationSplitViewColumnWidth(min: 146, ideal: 210, max: 260)
        } detail: {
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
                                           reportRecords: reportRecords)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background(WindowBackdrop(material: .windowBackground, blendingMode: .withinWindow,
                                       clearsWindowBackground: false).ignoresSafeArea(edges: .top))
        }
        .frame(minHeight: 0)
        .font(Theme.small)
        .navigationSplitViewStyle(.balanced)
        .toolbar { DashboardToolbar(model: model) }
        .onAppear {
            model.loadCaptureSummaries()
            archiveSummaries = model.archiveSummaries
            archiveOrder = model.captureReportOrder
            rebuildArchiveEntries(summaries: model.archiveSummaries, order: model.captureReportOrder)
            activeCapturePort = model.capturePort
            archiveDevice = model.deviceAddress
        }
        .onDisappear {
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
            let records = filteredArchiveRecords(sortedArchiveEntries)
            if selection != "monitor", selection != "live", !records.contains(where: { $0.id == selection }) {
                selection = records.first?.id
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
            activeCapturePort = port
            if port != nil { selection = "live" }
            else if selection == "live" { selection = filteredArchiveRecords(sortedArchiveEntries).first?.id }
        }
        .alert("删除本次报告？", isPresented: Binding(
            get: { pendingDeletion != nil },
            set: { if !$0 { pendingDeletion = nil } }
        ), presenting: pendingDeletion) { entry in
            Button("取消", role: .cancel) {}
            Button("删除报告", role: .destructive) { model.deleteCapture(entry.records) }
        } message: { entry in
            Text("\(entry.record.deviceLabel)\n\(entry.periodText)\n将删除已保存的 \(entry.records.map(\.portName).joined(separator: "、")) 端口记录。此操作无法撤销。")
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
        if reportRecords.first?.archiveGroupID == entry.id {
            if let selected = reportRecords.first(where: { $0.portIndex == entry.summary.portIndex }) {
                CaptureResultController.shared.show(selected, records: reportRecords)
            }
            return
        }
        model.loadCaptureGroup(entry.id) { result in
            switch result {
            case .success(let records):
                if let selected = records.first(where: { $0.portIndex == entry.summary.portIndex }) {
                    CaptureResultController.shared.show(selected, records: records)
                }
            case .failure(let error):
                model.archiveError = "读取采集报告失败：\(error.localizedDescription)"
            }
        }
    }

    private func dashboardSidebar(records: [CaptureArchiveEntry]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 11) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 38, height: 38)
                    .accessibilityLabel("\(BuildInfo.appName) 应用图标")
                VStack(alignment: .leading, spacing: 2) {
                    Text(BuildInfo.appName).font(Theme.medium.weight(.semibold))
                    Text(BuildInfo.appSubtitle).font(Theme.small).foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 22)
            .padding(.bottom, 16)

            List(selection: $selection.animation(archiveAnimation)) {
                Section("工作区") {
                    Label("实时监测", systemImage: "waveform.path.ecg")
                        .tag("monitor")
                        .padding(.vertical, 5)
                }
                Section {
                    if activeCapturePort != nil {
                        Label("四口采集", systemImage: "record.circle")
                            .foregroundStyle(.red)
                            .tag("live")
                    }
                    ForEach(records) { entry in
                        Label {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(entry.title).fontWeight(.medium).lineLimit(1)
                                Text(entry.timeRange)
                                    .font(Theme.small.monospacedDigit())
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                        } icon: {
                            Image(systemName: "waveform.path").foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 5)
                        .help("\(entry.record.deviceLabel)\n\(entry.periodText)\n已保存 \(entry.records.count) 个端口 · \(entry.energyText) Wh")
                        .accessibilityLabel("\(entry.record.deviceLabel)，\(entry.periodText)，已保存 \(entry.records.count) 个端口")
                        .tag(entry.id)
                    }
                    .onMove(perform: moveReports)
                    if records.isEmpty {
                        Text("暂无记录").foregroundStyle(.secondary)
                    }
                } header: {
                    HStack {
                        Text("采集记录 · \(records.count)")
                        Spacer()
                        CaptureArchiveMenu(portFilter: $archivePortFilter, onlyCurrentDevice: $onlyCurrentDevice,
                                           hasSelectedDevice: !archiveDevice.isEmpty, sortedByDate: archiveOrder.isEmpty) {
                            model.setCaptureReportOrder([])
                        }
                        .frame(width: 28, height: 22)
                    }
                }
            }
            .contextMenu(forSelectionType: String.self) { ids in
                if let entry = records.first(where: { ids.contains($0.id) }) {
                    Button("删除本次报告…", role: .destructive) { pendingDeletion = entry }
                }
            } primaryAction: { ids in
                if let entry = records.first(where: { ids.contains($0.id) }) {
                    showReport(entry)
                }
            }
            .listStyle(.sidebar)
            .scrollContentBackground(.hidden)
            DeviceSelectionMenu(model: model).padding(.horizontal, 16).padding(.vertical, 6)
            DashboardSidebarStatus(model: model).padding(.horizontal, 15).padding(.bottom, 14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

}

private struct CaptureArchiveMenu: NSViewRepresentable {
    @Binding var portFilter: Int
    @Binding var onlyCurrentDevice: Bool
    let hasSelectedDevice: Bool
    let sortedByDate: Bool
    let onSort: () -> Void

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
                    item.state = parent.portFilter == item.tag ? .on : .off
                } else if item.action == #selector(toggleDeviceFilter(_:)) {
                    item.isEnabled = parent.hasSelectedDevice
                    item.state = parent.onlyCurrentDevice ? .on : .off
                } else if item.action == #selector(sortByDate(_:)) {
                    item.state = parent.sortedByDate ? .on : .off
                }
            }
        }

        @objc func selectPort(_ sender: NSMenuItem) { parent.portFilter = sender.tag }
        @objc func toggleDeviceFilter(_ sender: NSMenuItem) { parent.onlyCurrentDevice.toggle() }
        @objc func sortByDate(_ sender: NSMenuItem) { parent.onSort() }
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
                Button { model.startCapture() } label: {
                    Label("开始采集", systemImage: "record.circle")
                }
                .disabled(!model.snapshot.connected)
            }
            Button { model.reconnect() } label: {
                Label("重新连接", systemImage: "arrow.clockwise")
            }
            .disabled(model.device?.profile.enabled != true)
            .help("重新连接充电器 · ⌘R")
            .keyboardShortcut("r", modifiers: .command)
            Button { model.onShowSettings?() } label: {
                Label("设备设置", systemImage: "gearshape")
            }
        }
    }
}

private struct DashboardSidebarStatus: View {
    @ObservedObject var model: PanelModel

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                Circle()
                    .fill(model.snapshot.connected ? Theme.ok : Color.secondary)
                    .frame(width: 8, height: 8)
                Text(model.snapshot.connected ? "蓝牙已连接" : "设备未连接")
                    .font(Theme.medium.weight(.medium))
                Spacer(minLength: 0)
            }
            Text(model.snapshot.firmware.map { "固件 \($0)" }
                 ?? (model.snapshot.connected ? "正在接收实时数据" : model.snapshot.status))
                    .font(Theme.small)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Divider() }
    }
}
