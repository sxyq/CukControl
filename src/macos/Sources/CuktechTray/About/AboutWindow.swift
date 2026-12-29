#if os(macOS)
import AppKit
import Combine
import SwiftUI
import CuktechCore

// MARK: - 更新检查

/// CukControl 的 macOS 版本以发布包文件名为准。
enum UpdateChecker {
    struct Release: Sendable, Equatable, Identifiable {
        var id: String { version }
        var version: String      // 从资产名里抠出来的 mac 版本号
        var title: String?
        var notes: String?
        var pageURL: URL?        // release 页面
        var assetURL: URL?       // 直接下 zip 的地址
        var publishedAt: String?
        var digest: String?
    }

    private static let repo = "sxyq/CukControl"
    static let projectURL = URL(string: "https://github.com/\(repo)")!
    static let releasesURL = URL(string: "https://github.com/\(repo)/releases")!
    static let issuesURL = URL(string: "https://github.com/\(repo)/issues")!
    private static let releasesAPI = URL(string: "https://api.github.com/repos/\(repo)/releases?per_page=20")!

    /// 用自定义枚举而不是 `Result<_, String>`：Result 的失败类型必须实现 Error。
    enum Outcome: Sendable {
        case found(Release)
        case failed(String)
    }

    private actor Request {
        private var pending: Task<Outcome, Never>?

        func latest() async -> Outcome {
            if let pending { return await pending.value }
            let task = Task { await UpdateChecker.fetchLatestMacRelease() }
            pending = task
            let outcome = await task.value
            pending = nil
            return outcome
        }
    }

    private static let request = Request()

    static func latestMacRelease() async -> Outcome {
        await request.latest()
    }

    private static func fetchLatestMacRelease() async -> Outcome {
        var req = URLRequest(url: releasesAPI)
        req.timeoutInterval = 15
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        req.setValue("CukControl-src/macos/\(BuildInfo.version)", forHTTPHeaderField: "User-Agent")

        let data: Data
        let resp: URLResponse
        do {
            (data, resp) = try await URLSession.shared.data(for: req)
        } catch {
            return .failed("连不上 GitHub（\(error.localizedDescription)）")
        }
        guard let http = resp as? HTTPURLResponse else { return .failed("GitHub 返回了看不懂的东西") }
        if http.statusCode == 403 {
            // 未登录的 API 每小时 60 次，按 IP 算；把恢复时间直接告诉用户，别让人干等
            if let raw = http.value(forHTTPHeaderField: "x-ratelimit-reset"),
               let epoch = Double(raw), epoch > 0 {
                let f = DateFormatter()
                f.dateFormat = "HH:mm"
                let at = f.string(from: Date(timeIntervalSince1970: epoch))
                return .failed("GitHub 限流了（未登录每小时 60 次），\(at) 之后能再查")
            }
            return .failed("GitHub 限流了（每小时 60 次），过一会儿再试")
        }
        guard http.statusCode == 200 else { return .failed("GitHub 返回 \(http.statusCode)") }
        guard let list = (try? JSONSerialization.jsonObject(with: data)) as? [[String: Any]] else {
            return .failed("解析 release 列表失败")
        }

        var latest: Release?
        for rel in list {
            if (rel["draft"] as? Bool) == true || (rel["prerelease"] as? Bool) == true { continue }
            guard let assets = rel["assets"] as? [[String: Any]] else { continue }
            for a in assets {
                guard let name = a["name"] as? String, let ver = macVersion(inAssetName: name),
                      let raw = a["browser_download_url"] as? String, let download = URL(string: raw),
                      download.scheme == "https", download.host == "github.com",
                      download.path.hasPrefix("/\(repo)/releases/download/"), download.lastPathComponent == name,
                      let digest = a["digest"] as? String, digest.hasPrefix("sha256:"), digest.count == 71,
                      digest.dropFirst(7).allSatisfy(\.isHexDigit) else { continue }
                if let latest, !isNewer(ver, than: latest.version) { continue }
                latest = Release(
                    version: ver,
                    title: rel["name"] as? String,
                    notes: rel["body"] as? String,
                    pageURL: (rel["html_url"] as? String).flatMap(URL.init(string:)),
                    assetURL: download,
                    publishedAt: rel["published_at"] as? String,
                    digest: digest
                )
            }
        }
        return latest.map(Outcome.found) ?? .failed("CukControl 仓库暂无 macOS 发布包")
    }

    static func macVersion(inAssetName name: String) -> String? {
        let prefix = "CukControl-", suffix = "-mac.zip"
        guard name.hasPrefix(prefix), name.hasSuffix(suffix) else { return nil }
        let version = String(name.dropFirst(prefix.count).dropLast(suffix.count))
        let parts = version.split(separator: ".", omittingEmptySubsequences: false)
        return parts.count == 3 && parts.allSatisfy { Int($0) != nil && $0.allSatisfy(\.isNumber) } ? version : nil
    }

    /// `remote` 是否比 `local` 新。
    static func isNewer(_ remote: String, than local: String) -> Bool {
        let a = parts(remote), b = parts(local)
        for i in 0..<max(a.count, b.count) {
            let x = i < a.count ? a[i] : 0
            let y = i < b.count ? b[i] : 0
            if x != y { return x > y }
        }
        return false
    }

    private static func parts(_ v: String) -> [Int] {
        v.split(separator: ".").map { Int($0.prefix(while: \.isNumber)) ?? 0 }
    }
}

// MARK: - 更新中心

@MainActor
final class UpdateCenter: ObservableObject {
    static let shared = UpdateCenter()

    enum State: Equatable {
        case idle
        case checking
        case upToDate(UpdateChecker.Release)
        case newer(UpdateChecker.Release)
        case failed(String)
    }

    @Published var state: State = .idle
    @Published var latestRelease: UpdateChecker.Release?
    @Published var lastCheckedAt: Date?
    @Published var installing = false
    @Published var installError: String?

    var onCheckCompleted: ((UpdateChecker.Outcome, Bool) -> Void)?

    var availableRelease: UpdateChecker.Release? {
        if case .newer(let rel) = state { return rel }
        return nil
    }

    var isChecking: Bool {
        if case .checking = state { return true }
        return false
    }

    func check(automatically: Bool = false) {
        guard !isChecking else { return }
        state = .checking
        installError = nil
        Task { @MainActor in
            let outcome = await UpdateChecker.latestMacRelease()
            self.lastCheckedAt = Date()
            switch outcome {
            case .found(let rel):
                self.latestRelease = rel
                if UpdateChecker.isNewer(rel.version, than: BuildInfo.version) {
                    self.state = .newer(rel)
                } else {
                    self.state = .upToDate(rel)
                }
            case .failed(let msg):
                self.state = .failed(msg)
            }
            self.onCheckCompleted?(outcome, automatically)
        }
    }

    func install(_ release: UpdateChecker.Release) {
        guard !installing else { return }
        installing = true
        installError = nil
        Task { @MainActor in
            do {
                try await CukControlUpdater.downloadAndInstall(release)
            } catch {
                self.installing = false
                self.installError = error.localizedDescription
            }
        }
    }

    func formattedPublishDate(_ iso: String?) -> String? {
        guard let iso, !iso.isEmpty else { return nil }
        let parser = ISO8601DateFormatter()
        parser.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let date = parser.date(from: iso) ?? ISO8601DateFormatter().date(from: iso)
        guard let date else { return nil }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        return formatter.string(from: date)
    }
}

// MARK: - 更新通知页面

private enum ReleaseNoteBlock: Identifiable {
    case heading(Int, String)
    case bullet(Int, String)
    case paragraph(Int, String)

    var id: Int {
        switch self {
        case .heading(let i, _): return i
        case .bullet(let i, _): return i
        case .paragraph(let i, _): return i
        }
    }
}

struct UpdateNoticeView: View {
    @ObservedObject var center: UpdateCenter
    var onClose: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss

    private func closeNotice() {
        onClose?()
        dismiss()
    }

    var body: some View {
        let release = center.availableRelease ?? center.latestRelease
        let hasNewer = center.availableRelease != nil

        VStack(alignment: .leading, spacing: 0) {
            if let release {
                updateHeader(release: release, hasNewer: hasNewer)
                Divider().opacity(0.6)

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        releaseNotesCard(release: release)

                        if center.installing {
                            HStack(spacing: 8) {
                                ProgressView().controlSize(.small)
                                Text("正在从 GitHub Release 下载并校验安装包…")
                                    .font(Theme.small)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal, 4)
                        }

                        if let error = center.installError {
                            Label(error, systemImage: "exclamationmark.triangle.fill")
                                .font(Theme.small)
                                .foregroundStyle(Theme.bad)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Theme.bad.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.bad.opacity(0.22), lineWidth: 1))
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 16)
                }

                Divider().opacity(0.6)
                updateFooter(release: release, hasNewer: hasNewer)
            } else {
                VStack(spacing: 16) {
                    ContentUnavailableView(
                        "暂无发布信息",
                        systemImage: "arrow.down.circle",
                        description: Text("请先检查 GitHub Release 获取最新版本信息。")
                    )
                    HStack {
                        Spacer()
                        Button("关闭") { closeNotice() }
                            .buttonStyle(.bordered)
                            .keyboardShortcut(.cancelAction)
                    }
                }
                .padding(24)
            }
        }
        .frame(width: 480, height: 460)
        .background(WindowBackdrop().ignoresSafeArea())
        .materialActiveAppearance(.active)
        .tint(.blue)
        .font(Theme.small)
    }

    private func updateHeader(release: UpdateChecker.Release, hasNewer: Bool) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Image(nsImage: NSApp.applicationIconImage ?? NSImage())
                .resizable()
                .interpolation(.high)
                .frame(width: 50, height: 50)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: hasNewer ? "arrow.down.circle.fill" : "checkmark.circle.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(hasNewer ? Color.accentColor : Theme.ok)
                        .background(Circle().fill(Color(nsColor: .windowBackgroundColor)).padding(1.5))
                        .offset(x: 4, y: 4)
                }

            VStack(alignment: .leading, spacing: 6) {
                Text(hasNewer ? "发现新版本 \(release.version)" : "CukControl \(release.version) 发行说明")
                    .font(Theme.large.weight(.semibold))

                HStack(spacing: 7) {
                    Text(hasNewer ? "\(BuildInfo.version) → \(release.version)" : "当前 \(BuildInfo.version)")
                        .font(.system(size: 11, weight: .semibold).monospacedDigit())
                        .foregroundStyle(hasNewer ? Color.accentColor : .secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2.5)
                        .background(hasNewer ? Color.accentColor.opacity(0.12) : Theme.cardOn, in: Capsule())

                    if let dateText = center.formattedPublishDate(release.publishedAt) {
                        Text("发布于 \(dateText)")
                            .font(.system(size: 11).monospacedDigit())
                            .foregroundStyle(.secondary)
                    }

                    Text("GitHub Release")
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Theme.cardOn, in: Capsule())
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .padding(.top, 30)
        .padding(.bottom, 14)
    }

    private func releaseNotesCard(release: UpdateChecker.Release) -> some View {
        let blocks = parsedReleaseBlocks(release: release)
        return VStack(alignment: .leading, spacing: 9) {
            if blocks.isEmpty {
                Text("本次发布暂无详细更新说明，可前往 GitHub 查看完整变更日志。")
                    .font(Theme.small)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ForEach(blocks) { block in
                    switch block {
                    case .heading(_, let text):
                        Text(text)
                            .font(Theme.medium.weight(.semibold))
                            .foregroundStyle(.primary)
                            .padding(.top, 2)
                    case .bullet(_, let text):
                        HStack(alignment: .top, spacing: 8) {
                            Circle()
                                .fill(Color.accentColor)
                                .frame(width: 5, height: 5)
                                .padding(.top, 5.5)
                            Text(text)
                                .font(.system(size: 12.5))
                                .foregroundStyle(.secondary)
                                .lineSpacing(2.5)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    case .paragraph(_, let text):
                        Text(text)
                            .font(.system(size: 12.5))
                            .foregroundStyle(.secondary)
                            .lineSpacing(2.5)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .textSelection(.enabled)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.border, lineWidth: 1))
    }

    private func parsedReleaseBlocks(release: UpdateChecker.Release) -> [ReleaseNoteBlock] {
        var result: [ReleaseNoteBlock] = []
        var nextID = 0
        if let title = release.title?.trimmingCharacters(in: .whitespacesAndNewlines),
           !title.isEmpty, title != release.version, title != "v\(release.version)" {
            result.append(.heading(nextID, title.replacingOccurrences(of: "`", with: "")))
            nextID += 1
        }
        let rawLines = (release.notes ?? "")
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }

        for line in rawLines {
            let cleaned = line.replacingOccurrences(of: "`", with: "")
            if cleaned.hasPrefix("#") {
                let title = cleaned.drop(while: { $0 == "#" || $0 == " " }).trimmingCharacters(in: .whitespaces)
                if !title.isEmpty {
                    result.append(.heading(nextID, String(title)))
                    nextID += 1
                }
            } else if cleaned.hasPrefix("- ") || cleaned.hasPrefix("* ") || cleaned.hasPrefix("• ") {
                let item = String(cleaned.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                if !item.isEmpty {
                    result.append(.bullet(nextID, item))
                    nextID += 1
                }
            } else {
                result.append(.paragraph(nextID, cleaned))
                nextID += 1
            }
        }
        return result
    }

    private func updateFooter(release: UpdateChecker.Release, hasNewer: Bool) -> some View {
        HStack(spacing: 10) {
            Button {
                NSWorkspace.shared.open(release.pageURL ?? UpdateChecker.releasesURL)
            } label: {
                Label("在 GitHub 查看", systemImage: "arrow.up.right.square")
            }
            .buttonStyle(.bordered)
            .controlSize(.regular)

            Spacer(minLength: 0)

            Button(hasNewer ? "稍后提醒" : "关闭") {
                closeNotice()
            }
            .buttonStyle(.bordered)
            .keyboardShortcut(.cancelAction)

            if hasNewer {
                Button {
                    center.install(release)
                } label: {
                    HStack(spacing: 6) {
                        if center.installing {
                            ProgressView().controlSize(.mini)
                        }
                        Text(center.installing ? "正在安装…" : "下载并安装")
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(center.installing)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 14)
    }
}

// MARK: - 独立更新弹窗控制器

final class UpdateNoticeController: NSObject, NSWindowDelegate {
    static let shared = UpdateNoticeController()

    private var window: NSWindow?
    private var hosting: FirstMouseHostingView<UpdateNoticeView>?
    private var isClosingWindow = false

    @MainActor
    func show() {
        if let win = window, !isClosingWindow {
            win.center()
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

        let view = UpdateNoticeView(center: .shared) { [weak self] in
            self?.window?.performClose(nil)
        }
        let host = FirstMouseHostingView(rootView: view)
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 460),
            styleMask: [.titled, .closable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        win.title = "\(BuildInfo.appName) · 软件更新"
        win.titleVisibility = .hidden
        win.titlebarAppearsTransparent = true
        win.isReleasedWhenClosed = false
        win.isMovableByWindowBackground = true
        win.level = .normal
        win.collectionBehavior = [.moveToActiveSpace]
        win.delegate = self
        win.contentView = host
        window = win
        hosting = host
        isClosingWindow = false
        win.center()
        AnimatedWindowTransition.present(win)
    }

    @MainActor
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

    @MainActor
    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow, window === closing else { return }
        finishTeardown(closing)
    }

    @MainActor
    private func finishTeardown(_ closing: NSWindow) {
        UpdateCenter.shared.installError = nil
        closing.delegate = nil
        closing.contentView = nil
        hosting = nil
        window = nil
        isClosingWindow = false
    }
}

// MARK: - 界面

struct AboutView: View {
    @ObservedObject var center: UpdateCenter
    private var version: String { BuildInfo.version }

    /// 检查之前窗口只放标题和按钮；结果出来后才把状态行撑出来（窗口随之长高）。
    private var showsStatus: Bool {
        if case .idle = center.state { return false }
        return true
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                Image(nsImage: NSApp.applicationIconImage ?? NSImage())
                    .resizable()
                    .frame(width: 52, height: 52)
                VStack(alignment: .leading, spacing: 3) {
                    Text("瓦团 \(BuildInfo.appName)")
                        .font(Theme.medium.weight(.semibold))
                        .foregroundColor(Theme.fg)
                    Text("mac 版 \(version)")
                        .font(Theme.small.monospacedDigit())
                        .foregroundColor(Theme.dim)
                    Text(BuildInfo.appSubtitle)
                        .font(Theme.small)
                        .foregroundColor(Theme.dim)
                }
                Spacer(minLength: 0)
            }

            Divider().opacity(0.25).padding(.vertical, 12)

            if showsStatus {
                statusRow
                    .padding(.bottom, 12)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }

            HStack(spacing: 8) {
                pill("GitHub 仓库", prominent: false) {
                    NSWorkspace.shared.open(UpdateChecker.projectURL)
                }
                pill(center.isChecking ? "检查中…" : "检查更新", prominent: false) {
                    center.check(automatically: false)
                }
                .disabled(center.isChecking)
                if center.latestRelease != nil {
                    pill("查看发行说明", prominent: false) {
                        UpdateNoticeController.shared.show()
                    }
                }
                Spacer()
            }
        }
        // 不给固定高度：高度由内容决定，AboutController 会跟着窗口内容大小重设 frame。
        .padding(18)
        .frame(width: 380)
        .background(WindowBackdrop().ignoresSafeArea())
        .materialActiveAppearance(.active)
        .tint(.teal)
        .font(Theme.small)
        .animation(AppleMotion.surface, value: showsStatus)
    }

    @ViewBuilder
    private var statusRow: some View {
        switch center.state {
        case .idle, .checking:
            HStack(spacing: 6) {
                ProgressView().controlSize(.mini)
                Text("正在同步 GitHub Release…")
                    .font(Theme.small)
                    .foregroundColor(Theme.dim)
            }
        case .upToDate(let rel):
            if rel.version == version {
                label("已是最新（\(rel.version)）", color: Theme.ok)
            } else {
                label("线上最新 mac 版是 \(rel.version)，你这份 \(version) 是开发版", color: Theme.ok)
            }
        case .newer(let rel):
            HStack(spacing: 8) {
                label("有新版本 \(rel.version)", color: Theme.ok)
                pill(center.installing ? "正在安装…" : "下载并安装", prominent: true) {
                    center.install(rel)
                }
                .disabled(center.installing)
                if let error = center.installError {
                    Text(error).font(.system(size: 11)).foregroundStyle(Theme.bad).lineLimit(1)
                }
                Spacer()
            }
        case .failed(let msg):
            label(msg, color: Theme.bad)
        }
    }

    private func label(_ text: String, color: Color) -> some View {
        Text(text)
            .font(Theme.small)
            .foregroundColor(color)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func pill(_ title: String, prominent: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.small.weight(prominent ? .semibold : .regular))
                .foregroundColor(prominent ? Theme.fg : Theme.dim)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 7)
                        .fill(prominent ? Theme.cardOn : Theme.card)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 窗口

/// 菜单栏 App 的窗口：窗口弹出来时 App 可能还没激活（用户正忙着别的 App），
/// 默认「第一次点击只激活窗口」会让按钮像点了没反应，所以放行首次点击。
final class FirstMouseHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

final class AboutController: NSObject, NSWindowDelegate {
    static let shared = AboutController()

    private var window: NSWindow?
    private var hosting: NSHostingView<AboutView>?
    private var stateObserver: AnyCancellable?

    @MainActor
    func show() {
        let firstTime = window == nil
        let win = window ?? makeWindow()
        window = win
        if firstTime { win.center() }
        win.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        fitWindow(animated: false)
    }

    @MainActor
    private func makeWindow() -> NSWindow {
        let center = UpdateCenter.shared
        let host = FirstMouseHostingView(rootView: AboutView(center: center))
        hosting = host

        host.layoutSubtreeIfNeeded()
        let fit = host.fittingSize
        let size = NSSize(width: max(fit.width, 380), height: max(fit.height, 1))

        let win = NSWindow(contentRect: NSRect(origin: .zero, size: size),
                           styleMask: [.titled, .closable, .fullSizeContentView],
                           backing: .buffered,
                           defer: false)
        win.title = "关于 \(BuildInfo.appName)"
        win.titleVisibility = .hidden
        win.titlebarAppearsTransparent = true
        win.isReleasedWhenClosed = false
        win.isMovableByWindowBackground = true
        win.level = .floating
        win.collectionBehavior = [.moveToActiveSpace]
        win.delegate = self
        win.contentView = host

        stateObserver = center.$state
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                DispatchQueue.main.async { self?.fitWindow(animated: true) }
            }

        return win
    }

    /// 让窗口高度贴合内容，且**顶边不动**（向上长高，而不是往下坠）。
    ///
    /// 用绝对高度而不是增量：`fullSizeContentView` 下 frame 高度就是内容高度，
    /// 直接对齐 `fittingSize` 不会有累积误差；再手动把左上角放回原处。
    private func fitWindow(animated: Bool) {
        guard let win = window, let host = hosting else { return }
        host.layoutSubtreeIfNeeded()
        let needed = host.fittingSize.height
        guard needed > 1 else { return }
        guard abs(needed - win.frame.height) > 0.5 else { return }

        let anchor = NSPoint(x: win.frame.minX, y: win.frame.maxY)
        win.setFrame(NSRect(x: anchor.x, y: anchor.y - needed, width: 380, height: needed),
                     display: true, animate: animated)
    }

    func windowWillClose(_ notification: Notification) {
        guard let closing = notification.object as? NSWindow, window === closing else { return }
        stateObserver?.cancel()
        stateObserver = nil
        closing.delegate = nil
        closing.contentView = nil
        hosting = nil
        window = nil
    }
}
#endif
