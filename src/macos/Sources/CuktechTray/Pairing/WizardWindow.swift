#if os(macOS)
import AppKit
import SwiftUI
import CuktechCore
import CuktechBle

/// 配对向导的数据源。四屏：认路 -> 扫码登录小米账号 -> 挑设备 -> 完成。
/// 与 PanelModel 同一风格：不标 @MainActor，靠所有入口都在主线程（按钮回调、Task { @MainActor }）。
final class WizardModel: ObservableObject {
    enum Step: Equatable { case welcome, login, pick, done }

    @Published var step: Step = .welcome
    @Published var status = "第一次用，先认一下这台充电器"
    @Published var error: String?
    @Published var qrImage: NSImage?
    @Published var qrExpiresAt: Date?
    @Published var devices: [MiDevice] = []
    @Published var nearby: [BleFoundDevice] = []
    @Published var scanning = false
    @Published var scanError: String?
    @Published var busy = false
    @Published var manualMac = ""
    @Published var manualToken = ""
    @Published var doneText = ""
    @Published var pairedDeviceLabel = ""

    var target: DeviceProfile?
    var onDone: ((DeviceProfile) throws -> Void)?
    var onClose: (() -> Void)?

    private let log = LogFile(url: AppSettings.logURL)
    private var client: XiaomiClient?
    private var scanner: BleScanner?
    private var loginTask: Task<Void, Never>?
    private var scanTask: Task<Void, Never>?

    func prepare(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void) {
        self.target = target
        self.onDone = onDone
        step = .welcome
        status = target == nil ? "添加一台充电器" : "重新配对这台充电器"
        error = nil
        doneText = ""
        devices = []
        manualMac = target?.mac ?? ""
        manualToken = ""
        pairedDeviceLabel = ""
    }

    // MARK: - 动作

    func beginLogin() {
        guard !busy else { return }
        cancelLogin()
        busy = true
        error = nil
        qrImage = nil
        step = .login
        status = "正在向小米要一张二维码…"

        let log = self.log
        let c = XiaomiClient(logger: { line in log.write(line) })
        client = c

        loginTask = Task { @MainActor in
            do {
                let ticket = try await c.requestQr()
                let png = try await c.downloadQrImage(ticket)
                try Task.checkCancellation()
                guard let image = NSImage(data: png) else {
                    throw XiaomiError.badResponse("二维码图片无法解码")
                }
                self.qrImage = image
                self.qrExpiresAt = Date().addingTimeInterval(ticket.ttl)
                self.status = "等你扫码（这个码 \(Int(ticket.ttl.rounded())) 秒内有效）"
                self.busy = false

                let result = try await c.waitForScan(ticket)
                try Task.checkCancellation()
                log.write("[wizard] 登录成功 region=\(result.region ?? "-")")

                self.status = "登录成功，正在列你账号里的设备…"
                self.busy = true
                let list = try await c.devices()
                try Task.checkCancellation()
                self.devices = list
                self.busy = false

                self.step = .pick
                self.status = "从下面挑出你这台充电器"
                self.startScan()
            } catch {
                guard !Task.isCancelled else { return }
                self.qrImage = nil
                self.qrExpiresAt = nil
                self.error = "\(error)"
                self.busy = false
                self.status = "扫码没走通，可以重新生成一张码"
            }
        }
    }

    /// 附近扫描仅展示广播；账号列表里的凭据必须带有自己的地址。
    func startScan() {
        guard !scanning else { return }
        nearby = []
        scanning = true
        scanError = nil
        let scanner = BleScanner()
        self.scanner = scanner
        scanTask = Task { @MainActor in
            do {
                let found = try await scanner.scan(timeout: 6) { list in
                    Task { @MainActor in
                        if self.scanner === scanner { self.nearby = list }
                    }
                }
                guard self.scanner === scanner else { return }
                self.nearby = found
                self.log.write("[wizard] 附近扫到 \(found.count) 台 FE95 设备")
            } catch {
                guard self.scanner === scanner else { return }
                self.scanError = String(describing: error)
                self.log.write("[wizard] 蓝牙扫描失败：\(error)")
            }
            self.scanner = nil
            self.scanTask = nil
            self.scanning = false
        }
    }

    func rescan() {
        startScan()
    }

    func pick(_ device: MiDevice) {
        guard let token = device.tokenHex, token.count == 24 else {
            error = "这台设备没拿到 12 字节 token（\(device.tokenSource.isEmpty ? "云端无" : device.tokenSource)），换一台试，或者退回手动填。"
            return
        }

        guard let address = DeviceProfile.normalizedMac(device.mac) else {
            error = "米家没有返回所选设备的蓝牙地址。请手动填写同一台充电器的地址和密钥。"
            return
        }
        finish(DeviceProfile(mac: address, tokenHex: token, name: device.name))
    }

    func submitManual() {
        guard let mac = DeviceProfile.normalizedMac(manualMac) else {
            error = "MAC 要 6 段十六进制，例如 3C:CD:73:27:61:A0"
            return
        }
        let token = manualToken.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        finish(DeviceProfile(mac: mac, tokenHex: token))
    }

    func close() {
        cleanup()
        onClose?()
    }

    func cleanup() {
        cancelLogin()
        stopScan()
        client = nil
        devices = []
        nearby = []
        scanError = nil
        qrImage = nil
        qrExpiresAt = nil
        manualMac = ""
        manualToken = ""
        error = nil
        doneText = ""
        pairedDeviceLabel = ""
        target = nil
        onDone = nil
    }

    func cancelLogin() {
        loginTask?.cancel()
        loginTask = nil
        client = nil
        busy = false
        qrImage = nil
        qrExpiresAt = nil
        error = nil
        if step == .login { step = .welcome }
    }

    private func stopScan() {
        scanTask?.cancel()
        scanTask = nil
        scanner?.stop()
        scanner = nil
        scanning = false
    }

    private func finish(_ profile: DeviceProfile) {
        guard profile.tokenBytes != nil else {
            error = "设备密钥须为 24 位十六进制（12 字节）。"
            return
        }
        if let target, profile.mac != target.mac {
            error = "重新配对的目标是 \(target.mac)。要连接另一台充电器，请使用「添加设备」。"
            return
        }
        do {
            try onDone?(profile)
        } catch {
            self.error = "\(error)"
            return
        }
        cancelLogin()
        stopScan()
        client = nil
        devices = []
        manualToken = ""
        error = nil
        doneText = "配置存到 \(AppSettings.fileURL.path)"
        pairedDeviceLabel = profile.label
        step = .done
        status = "配好了，剩下的交给菜单栏"
        log.write("[wizard] 配对完成")
    }
}

// MARK: - 界面

struct WizardView: View {
    @ObservedObject var model: WizardModel
    @ViewState private var manual = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private var chargers: [BleFoundDevice] { model.nearby.filter(\.isCuktechCharger) }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable().frame(width: 42, height: 42)
                    .accessibilityLabel("\(BuildInfo.appName) 应用图标")
                VStack(alignment: .leading, spacing: 4) {
                    Text(model.target == nil ? "添加充电器" : "重新配对").font(Theme.large.weight(.semibold))
                    Text(model.target?.label ?? "首次扫码配对，随后蓝牙直连。")
                        .font(Theme.medium).foregroundStyle(.secondary)
                }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Group {
                        switch model.step {
                        case .welcome: welcome
                        case .login: login
                        case .pick: devices
                        case .done: done
                        }
                    }
                    .id(model.step)
                    .transition(reduceMotion ? .opacity : .asymmetric(
                        insertion: .opacity.combined(with: .offset(y: 10)),
                        removal: .opacity
                    ))
                    if let error = model.error {
                        Label(error, systemImage: "exclamationmark.circle")
                            .font(Theme.medium).foregroundStyle(.red).textSelection(.enabled)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .animation(reduceMotion ? nil : .smooth(duration: 0.30, extraBounce: 0), value: model.step)
            }
            Divider()
            HStack {
                Button("手动输入凭据") { model.cancelLogin(); manual.toggle() }.buttonStyle(.plain).foregroundStyle(.secondary)
                Spacer()
                if model.step == .done {
                    Button("返回监测") { model.close() }.buttonStyle(.glassProminent)
                } else {
                    Button("稍后配对") { model.close() }.buttonStyle(.glass)
                }
            }.font(Theme.medium)
            Text("扫码只向小米云取得这台设备的配对凭据；日常读数在 Mac 与充电器之间传输。")
                .font(Theme.small).foregroundStyle(.secondary)
        }
        .padding(24).padding(.top, 16)
        .frame(width: 440, height: 570)
        .background(WindowBackdrop().ignoresSafeArea())
        .materialActiveAppearance(.active)
        .tint(.teal)
        .font(Theme.small)
        .sheet(isPresented: $manual) {
            VStack(alignment: .leading, spacing: 18) {
                Text("已有设备凭据").font(Theme.large.weight(.bold))
                Text("可使用原项目配置中的 Mac 与 TokenHex。").font(Theme.medium).foregroundStyle(.secondary)
                TextField("蓝牙地址 AA:BB:CC:DD:EE:FF", text: $model.manualMac)
                    .disabled(model.target != nil)
                SecureField("24 位十六进制设备密钥", text: $model.manualToken)
                if let error = model.error { Text(error).font(Theme.small).foregroundStyle(.red) }
                HStack {
                    Button("取消") { manual = false }
                    Spacer()
                    Button("保存并连接") {
                        model.submitManual()
                        if model.step == .done { manual = false }
                    }.buttonStyle(.glassProminent)
                }
            }.textFieldStyle(.roundedBorder).padding(28).frame(width: 430)
        }
    }

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 20) {
            nearby
            VStack(alignment: .leading, spacing: 16) {
                step("1", "充电器已绑定米家", detail: "使用绑定这台充电器的米家账号扫码。")
                step("2", "取得配对凭据", detail: "在手机上确认登录，再选择你的充电器。")
                step("3", "开始本地监测", detail: "完成认证后读取四路功率、电压与电流。")
            }.padding(.vertical, 4)
            Button { model.beginLogin() } label: {
                Label("使用米家扫码配对", systemImage: "qrcode.viewfinder").frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent).controlSize(.large).disabled(model.busy)
            .accessibilityLabel("使用米家扫码配对")
        }
    }

    private var nearby: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Text("附近设备").font(Theme.medium.weight(.semibold))
                Spacer()
                if model.scanning { ProgressView().controlSize(.small) }
                Button { model.rescan() } label: { Image(systemName: "arrow.clockwise") }
                    .buttonStyle(.borderless).help("重新扫描蓝牙").disabled(model.scanning)
            }
            if chargers.isEmpty {
                Text(model.scanError ?? (model.scanning ? "正在扫描附近的蓝牙广播…" : "暂未发现 Ultra。请保持充电器通电并靠近 Mac。"))
                    .font(Theme.medium).foregroundStyle(.secondary)
            } else {
                ForEach(chargers) { device in
                    HStack(spacing: 12) {
                        Image(systemName: "powerplug.portrait.fill").font(Theme.large).foregroundStyle(.teal)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(device.name.isEmpty ? "CUKTECH 10 Ultra" : device.name).font(Theme.medium.weight(.medium))
                            Text(device.macString).font(Theme.small.monospacedDigit()).foregroundStyle(.secondary).textSelection(.enabled)
                        }
                        Spacer()
                        Label("\(device.rssi) dBm", systemImage: "antenna.radiowaves.left.and.right")
                            .font(Theme.small).foregroundStyle(.secondary)
                    }
                }
            }
        }.padding(18).background(Theme.card, in: RoundedRectangle(cornerRadius: 16))
    }

    private var login: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let expired = model.qrExpiresAt.map { $0 <= context.date } ?? false
            VStack(spacing: 14) {
                if let image = model.qrImage, !expired {
                    Image(nsImage: image).resizable().interpolation(.none)
                        .frame(width: 180, height: 180).padding(14)
                        .background(.white, in: RoundedRectangle(cornerRadius: 12))
                        .accessibilityLabel("米家登录二维码，请用手机米家 App 扫描")
                } else if expired || model.error != nil {
                    VStack(spacing: 12) {
                        Image(systemName: "qrcode").resizable().scaledToFit().frame(width: 44, height: 44)
                        Text(expired ? "二维码已过期" : "请重新生成二维码").font(Theme.medium)
                    }.foregroundStyle(.secondary).frame(width: 208, height: 208)
                } else {
                    ProgressView().frame(width: 208, height: 208)
                }
                Text("用米家 App 扫码").font(Theme.medium.weight(.semibold))
                if let expiry = model.qrExpiresAt, !expired {
                    Text("\(max(0, Int(expiry.timeIntervalSince(context.date)))) 秒内有效")
                        .font(Theme.medium.monospacedDigit()).foregroundStyle(.secondary)
                } else {
                    Text(model.status).font(Theme.medium).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
                Button("重新生成二维码") { model.beginLogin() }
                    .buttonStyle(.glassProminent).disabled(model.busy)
            }
        }.frame(maxWidth: .infinity).padding(.vertical, 14)
    }

    private var devices: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("选择你的充电器").font(Theme.medium.weight(.semibold))
            ForEach(model.devices.filter(\.isCuktech), id: \.did) { device in
                Button { model.pick(device) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "powerplug.portrait").font(Theme.large).foregroundStyle(.teal)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(device.name).font(Theme.medium.weight(.semibold))
                            Text(device.mac.isEmpty ? device.model : device.mac).font(Theme.small).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }.padding(18).contentShape(Rectangle())
                }.buttonStyle(.plain).background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
                    .disabled(!device.hasToken)
            }
            if model.devices.filter(\.isCuktech).isEmpty {
                Text("此账号中没有酷态科充电器，请确认米家绑定账号。").font(Theme.medium).foregroundStyle(.secondary)
                Button("更换账号扫码") { model.beginLogin() }.buttonStyle(.glass)
            }
            nearby
        }
    }

    private var done: some View {
        PairingSuccessHero(deviceLabel: model.pairedDeviceLabel)
    }

    private func step(_ number: String, _ title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number).font(Theme.medium.weight(.semibold)).foregroundStyle(.teal)
                .frame(width: 28, height: 28).glassEffect(.regular, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(Theme.medium.weight(.semibold))
                Text(detail).font(Theme.small).foregroundStyle(.secondary)
            }
        }
    }
}

final class WizardController: NSObject, NSWindowDelegate {
    static let shared = WizardController()

    private var window: NSWindow?
    private var hosting: NSHostingView<WizardView>?
    let model = WizardModel()

    /// 打开向导。已经有窗口就顶到前面，不重复开。
    static func show(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void) {
        shared.present(target: target, onDone: onDone)
    }

    static func closeAll() {
        shared.model.close()
    }

    private func present(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void) {
        if let win = window, win.isVisible {
            if model.target?.id != target?.id {
                model.cleanup()
                model.prepare(target: target, onDone: onDone)
                model.startScan()
            } else {
                model.onDone = onDone
            }
            win.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let m = model
        m.prepare(target: target, onDone: onDone)
        m.startScan()
        m.onClose = { [weak self] in self?.window?.performClose(nil) }

        let win = window ?? makeWindow()
        window = win
        let host = NSHostingView(rootView: WizardView(model: m))
        hosting = host
        win.contentView = host
        win.center()
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func makeWindow() -> NSWindow {
        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 580),
                           styleMask: [.titled, .closable, .fullSizeContentView],
                           backing: .buffered,
                           defer: false)
        win.title = "\(BuildInfo.appName) · 连接充电器"
        win.delegate = self
        win.titlebarAppearsTransparent = true
        win.isReleasedWhenClosed = false
        win.isMovableByWindowBackground = true
        win.level = .normal
        win.collectionBehavior = [.moveToActiveSpace]
        return win
    }

    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow, window === closing else { return }
        model.cleanup()
        closing.contentView = nil
        hosting = nil
        window = nil
    }
}
#endif
