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
    private var chargers: [BleFoundDevice] { model.nearby.filter(\.isCuktechCharger) }

    private var currentStageIndex: Int {
        switch model.step {
        case .welcome: return 0
        case .login: return 1
        case .pick: return 2
        case .done: return 3
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            wizardHeader
            Divider().opacity(0.6)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Group {
                        switch model.step {
                        case .welcome: welcome
                        case .login: login
                        case .pick: devices
                        case .done: done
                        }
                    }
                    .id(model.step)
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .offset(y: 10)),
                        removal: .opacity
                    ))

                    if let error = model.error {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .font(Theme.small)
                            .foregroundStyle(Theme.bad)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 9)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Theme.bad.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.bad.opacity(0.22), lineWidth: 1))
                            .textSelection(.enabled)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .animation(AppleMotion.navigation, value: model.step)
            }

            Divider().opacity(0.6)
            wizardFooter
        }
        .frame(width: 480, height: 600)
        .background(WindowBackdrop().ignoresSafeArea())
        .materialActiveAppearance(.active)
        .tint(.blue)
        .font(Theme.small)
        .sheet(isPresented: $manual) {
            manualSheet
        }
    }

    private var wizardHeader: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: 44, height: 44)
                    .accessibilityLabel("\(BuildInfo.appName) 应用图标")
                VStack(alignment: .leading, spacing: 3) {
                    Text(model.target == nil ? "添加充电器" : "重新配对")
                        .font(Theme.large.weight(.semibold))
                    Text(model.target?.label ?? "首次扫码配对取得凭据，随后蓝牙直连。")
                        .font(Theme.small)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }

            HStack(spacing: 6) {
                let stages = ["发现设备", "扫码登录", "选择设备", "完成"]
                ForEach(Array(stages.enumerated()), id: \.offset) { index, title in
                    let active = index == currentStageIndex
                    let completed = index < currentStageIndex
                    HStack(spacing: 5) {
                        ZStack {
                            Circle()
                                .fill(active ? Color.accentColor : (completed ? Theme.ok.opacity(0.18) : Color.primary.opacity(0.08)))
                                .frame(width: 18, height: 18)
                            if completed {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(Theme.ok)
                            } else {
                                Text("\(index + 1)")
                                    .font(.system(size: 10, weight: .semibold).monospacedDigit())
                                    .foregroundStyle(active ? .white : .secondary)
                            }
                        }
                        Text(title)
                            .font(.system(size: 11, weight: active ? .semibold : .medium))
                            .foregroundStyle(active ? .primary : .secondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border, lineWidth: 1))
        }
        .padding(.horizontal, 24)
        .padding(.top, 32)
        .padding(.bottom, 14)
    }

    private var wizardFooter: some View {
        HStack(spacing: 10) {
            Button("手动输入凭据") {
                model.cancelLogin()
                manual.toggle()
            }
            .buttonStyle(.plain)
            .font(Theme.small)
            .foregroundStyle(.secondary)
            .contentShape(Rectangle())

            Spacer(minLength: 8)

            if model.step == .done {
                Button("完成并查看监测") { model.close() }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.regular)
            } else {
                Button("稍后配对") { model.close() }
                    .buttonStyle(.bordered)
                    .controlSize(.regular)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
    }

    private var manualSheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("手动输入设备凭据")
                    .font(Theme.large.weight(.semibold))
                Text("可直接使用已有配置中的蓝牙 MAC 地址与 24 位密钥。")
                    .font(Theme.small)
                    .foregroundStyle(.secondary)
            }

            Divider()

            VStack(alignment: .leading, spacing: 6) {
                Text("蓝牙 MAC 地址")
                    .font(Theme.small.weight(.medium))
                TextField("AA:BB:CC:DD:EE:FF", text: $model.manualMac)
                    .textFieldStyle(.roundedBorder)
                    .disabled(model.target != nil)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("设备密钥（24 位十六进制）")
                    .font(Theme.small.weight(.medium))
                SecureField("请输入 24 位十六进制设备密钥", text: $model.manualToken)
                    .textFieldStyle(.roundedBorder)
            }

            if let error = model.error {
                Text(error)
                    .font(.system(size: 11.5))
                    .foregroundStyle(Theme.bad)
            }

            Divider()

            HStack {
                Spacer(minLength: 0)
                Button("取消") { manual = false }
                    .buttonStyle(.bordered)
                Button("保存并连接") {
                    model.submitManual()
                    if model.step == .done { manual = false }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(24)
        .frame(width: 420)
    }

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 16) {
            nearby

            VStack(alignment: .leading, spacing: 8) {
                Text("配对步骤")
                    .font(Theme.medium.weight(.semibold))
                    .padding(.leading, 4)

                VStack(alignment: .leading, spacing: 10) {
                    stepRow("1", "确认充电器已绑定米家", detail: "请使用已绑定这台充电器的小米账号扫码。")
                    Divider()
                    stepRow("2", "手机端确认获取凭据", detail: "扫码登录后从账号列表选出对应充电器。")
                    Divider()
                    stepRow("3", "自动建立本地蓝牙监测", detail: "认证完成后即可实时读取四路功率、电压、电流与协议。")
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
            }

            Button {
                model.beginLogin()
            } label: {
                Label("使用米家扫码配对", systemImage: "qrcode.viewfinder")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 2)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(model.busy)
            .accessibilityLabel("使用米家扫码配对")
        }
    }

    private var nearby: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text("附近蓝牙设备")
                    .font(Theme.medium.weight(.semibold))
                Spacer(minLength: 4)
                if model.scanning {
                    ProgressView().controlSize(.small)
                }
                Button {
                    model.rescan()
                } label: {
                    Label(model.scanning ? "扫描中" : "刷新", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .fixedSize()
                .help("重新扫描附近蓝牙设备")
                .disabled(model.scanning)
            }
            .padding(.leading, 4)

            VStack(alignment: .leading, spacing: 10) {
                if chargers.isEmpty {
                    HStack(spacing: 10) {
                        Image(systemName: "dot.radiowaves.left.and.right")
                            .font(.system(size: 16))
                            .foregroundStyle(.secondary)
                            .frame(width: 28, height: 28)
                        Text(model.scanError ?? (model.scanning ? "正在扫描附近蓝牙广播…" : "暂未发现 CUKTECH 10 Ultra。请保持充电器通电并靠近 Mac。"))
                            .font(Theme.small)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    ForEach(Array(chargers.enumerated()), id: \.element.id) { index, device in
                        HStack(spacing: 12) {
                            ChargerThumbnailView(width: 28, height: 38)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(device.name.isEmpty ? "CUKTECH 10 Ultra" : device.name)
                                    .font(Theme.medium.weight(.medium))
                                Text(device.macString)
                                    .font(.system(size: 11).monospacedDigit())
                                    .foregroundStyle(.secondary)
                                    .textSelection(.enabled)
                            }
                            Spacer(minLength: 6)
                            Label("\(device.rssi) dBm", systemImage: "antenna.radiowaves.left.and.right")
                                .font(.system(size: 11).monospacedDigit())
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Theme.cardOn, in: Capsule())
                        }
                        if index != chargers.count - 1 {
                            Divider()
                        }
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
        }
    }

    private var login: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let expired = model.qrExpiresAt.map { $0 <= context.date } ?? false
            VStack(spacing: 14) {
                if let image = model.qrImage, !expired {
                    Image(nsImage: image)
                        .resizable()
                        .interpolation(.none)
                        .frame(width: 180, height: 180)
                        .padding(14)
                        .background(.white, in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
                        .accessibilityLabel("米家登录二维码，请用手机米家 App 扫描")
                } else if expired || model.error != nil {
                    VStack(spacing: 10) {
                        Image(systemName: "qrcode")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 44, height: 44)
                        Text(expired ? "二维码已过期" : "请重新生成二维码")
                            .font(Theme.medium)
                    }
                    .foregroundStyle(.secondary)
                    .frame(width: 208, height: 208)
                    .background(.background.opacity(0.45), in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
                } else {
                    ProgressView()
                        .frame(width: 208, height: 208)
                }

                VStack(spacing: 4) {
                    Text("用手机米家 App 扫码登录")
                        .font(Theme.medium.weight(.semibold))
                    if let expiry = model.qrExpiresAt, !expired {
                        Text("\(max(0, Int(expiry.timeIntervalSince(context.date)))) 秒内有效")
                            .font(Theme.small.monospacedDigit())
                            .foregroundStyle(.secondary)
                    } else {
                        Text(model.status)
                            .font(Theme.small)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }

                Button("重新生成二维码") { model.beginLogin() }
                    .buttonStyle(.borderedProminent)
                    .disabled(model.busy)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
        }
    }

    private var devices: some View {
        let cuktechDevices = model.devices.filter(\.isCuktech)
        return VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("账号中的酷态科设备")
                    .font(Theme.medium.weight(.semibold))
                    .padding(.leading, 4)

                VStack(alignment: .leading, spacing: 10) {
                    if cuktechDevices.isEmpty {
                        HStack(spacing: 10) {
                            Text("此账号中未找到酷态科充电器，请确认米家绑定账号。")
                                .font(Theme.small)
                                .foregroundStyle(.secondary)
                            Spacer(minLength: 4)
                            Button("更换账号扫码") { model.beginLogin() }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                                .fixedSize()
                        }
                    } else {
                        ForEach(Array(cuktechDevices.enumerated()), id: \.element.did) { index, device in
                            Button { model.pick(device) } label: {
                                HStack(spacing: 12) {
                                    ChargerThumbnailView(width: 26, height: 36)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(device.name)
                                            .font(Theme.medium.weight(.semibold))
                                        Text(device.mac.isEmpty ? device.model : device.mac)
                                            .font(.system(size: 11).monospacedDigit())
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.vertical, 4)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .disabled(!device.hasToken)
                            if index != cuktechDevices.count - 1 {
                                Divider()
                            }
                        }
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
            }

            nearby
        }
    }

    private var done: some View {
        PairingSuccessHero(deviceLabel: model.pairedDeviceLabel)
    }

    private func stepRow(_ number: String, _ title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.system(size: 12, weight: .semibold).monospacedDigit())
                .foregroundStyle(Color.accentColor)
                .frame(width: 24, height: 24)
                .background(Color.accentColor.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(Theme.medium.weight(.semibold))
                Text(detail)
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

final class WizardController: NSObject, NSWindowDelegate {
    static let shared = WizardController()

    private var window: NSWindow?
    private var hosting: FirstMouseHostingView<WizardView>?
    private var isClosingWindow = false
    let model = WizardModel()

    /// 打开向导。已经有窗口就顶到前面，不重复开。
    static func show(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void) {
        shared.present(target: target, onDone: onDone)
    }

    static func closeAll() {
        shared.closeImmediately()
    }

    private func closeImmediately() {
        model.cleanup()
        if let win = window {
            win.delegate = nil
            win.orderOut(nil)
            win.contentView = nil
        }
        hosting = nil
        window = nil
        isClosingWindow = false
    }

    private func present(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void) {
        if let win = window, win.isVisible, !isClosingWindow {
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
        if let existing = window {
            existing.delegate = nil
            existing.orderOut(nil)
            existing.contentView = nil
            window = nil
            hosting = nil
            isClosingWindow = false
        }

        let m = model
        m.prepare(target: target, onDone: onDone)
        m.startScan()
        m.onClose = { [weak self] in self?.window?.performClose(nil) }

        let win = makeWindow()
        window = win
        let host = FirstMouseHostingView(rootView: WizardView(model: m))
        hosting = host
        win.contentView = host
        win.center()
        isClosingWindow = false
        AnimatedWindowTransition.present(win)
    }

    private func makeWindow() -> NSWindow {
        let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 600),
                           styleMask: [.titled, .closable, .fullSizeContentView],
                           backing: .buffered,
                           defer: false)
        win.title = "\(BuildInfo.appName) · 连接充电器"
        win.titleVisibility = .hidden
        win.delegate = self
        win.titlebarAppearsTransparent = true
        win.isReleasedWhenClosed = false
        win.isMovableByWindowBackground = true
        win.level = .normal
        win.collectionBehavior = [.moveToActiveSpace]
        return win
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        guard window === sender else { return true }
        guard !isClosingWindow else { return false }
        isClosingWindow = true
        AnimatedWindowTransition.close(sender) { [weak self] in
            guard let self, self.window === sender else { return }
            self.finishTeardown(sender)
        }
        return false
    }

    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow, window === closing else { return }
        finishTeardown(closing)
    }

    private func finishTeardown(_ closing: NSWindow) {
        model.cleanup()
        closing.delegate = nil
        closing.contentView = nil
        hosting = nil
        window = nil
        isClosingWindow = false
    }
}
#endif
