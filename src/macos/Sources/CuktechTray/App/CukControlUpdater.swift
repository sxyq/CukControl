#if os(macOS)
import AppKit
import CryptoKit
import Foundation
import Security
import Darwin

private actor UpdateGate {
    static let shared = UpdateGate()
    private var active = false

    func acquire() -> Bool {
        guard !active else { return false }
        active = true
        return true
    }

    func release() { active = false }
}

enum CukControlInstaller {
    static let destination = URL(fileURLWithPath: "/Applications/CukControl.app")

    static func copyCurrentApp() throws {
        let source = Bundle.main.bundleURL.standardizedFileURL
        guard source != destination else { return }
        let staged = destination.deletingLastPathComponent()
            .appendingPathComponent(".CukControl-\(UUID().uuidString).app")
        defer { try? FileManager.default.removeItem(at: staged) }
        try FileManager.default.copyItem(at: source, to: staged)
        if FileManager.default.fileExists(atPath: destination.path) {
            _ = try FileManager.default.replaceItemAt(destination, withItemAt: staged,
                                                       backupItemName: nil, options: [])
        } else {
            try FileManager.default.moveItem(at: staged, to: destination)
        }
    }
}

enum CukControlUpdater {
    static func downloadAndInstall(_ release: UpdateChecker.Release) async throws {
        guard await UpdateGate.shared.acquire() else { throw failure("已有更新正在运行") }
        do {
            try await stageAndLaunch(release)
        } catch {
            await UpdateGate.shared.release()
            throw error
        }
    }

    private static func stageAndLaunch(_ release: UpdateChecker.Release) async throws {
        guard let asset = release.assetURL else { throw failure("发布包没有下载地址") }
        guard let digest = release.digest, digest.hasPrefix("sha256:"), digest.count == 71,
              digest.dropFirst(7).allSatisfy(\.isHexDigit) else {
            throw failure("发布包没有可用的 SHA-256 摘要")
        }

        let manager = FileManager.default
        let current = Bundle.main.bundleURL.standardizedFileURL
        let work = current.deletingLastPathComponent()
            .appendingPathComponent(".CukControl-update-\(UUID().uuidString)", isDirectory: true)
        try manager.createDirectory(at: work, withIntermediateDirectories: false)
        var handedOff = false
        defer { if !handedOff { try? manager.removeItem(at: work) } }

        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 60
        configuration.timeoutIntervalForResource = 180
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        var request = URLRequest(url: asset, timeoutInterval: 60)
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        let (zip, response) = try await session.download(for: request)
        defer { try? manager.removeItem(at: zip) }
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw failure("下载发布包失败") }
        let expected = String(digest.dropFirst("sha256:".count)).lowercased()
        guard try sha256(of: zip) == expected else { throw failure("发布包完整性验证失败") }

        let unzip = Process()
        unzip.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        unzip.arguments = ["-x", "-k", zip.path, work.path]
        try run(unzip, timeout: 60, operation: "解压发布包")
        let staged = work.appendingPathComponent("CukControl.app", isDirectory: true)
        guard let bundle = Bundle(url: staged),
              bundle.infoDictionary?["CFBundleShortVersionString"] as? String == release.version,
              bundle.bundleIdentifier == Bundle.main.bundleIdentifier else {
            throw failure("下载内容不是有效的 CukControl 应用")
        }
        try verifyPublisher(staged)

        guard let executable = Bundle.main.executableURL else { throw failure("当前应用缺少可执行文件") }
        let helper = Process()
        helper.executableURL = executable
        helper.arguments = ["--apply-update", staged.path,
                            current.deletingLastPathComponent().appendingPathComponent("CukControl.app").path,
                            current.path, String(ProcessInfo.processInfo.processIdentifier), work.path]
        try helper.run()
        handedOff = true
        await MainActor.run { NSApp.terminate(nil) }
    }

    static func applyStagedUpdate(_ args: [String]) throws -> String? {
        guard args.count == 5, let pid = Int32(args[3]), pid > 0,
              let bundleID = Bundle.main.bundleIdentifier,
              Bundle.main.bundleURL.standardizedFileURL.path == args[2] else {
            throw failure("更新参数无效")
        }
        let staged = URL(fileURLWithPath: args[0]).standardizedFileURL
        let target = URL(fileURLWithPath: args[1]).standardizedFileURL
        let current = URL(fileURLWithPath: args[2]).standardizedFileURL
        let work = URL(fileURLWithPath: args[4]).standardizedFileURL
        let parent = current.deletingLastPathComponent()
        guard staged == work.appendingPathComponent("CukControl.app"),
              work.deletingLastPathComponent() == parent,
              work.lastPathComponent.hasPrefix(".CukControl-update-"),
              target == parent.appendingPathComponent("CukControl.app") else {
            throw failure("更新应用身份不匹配")
        }
        let manager = FileManager.default
        defer { try? manager.removeItem(at: work) }
        guard Bundle(url: staged)?.bundleIdentifier == bundleID else {
            throw failure("更新应用身份不匹配")
        }
        try verifyPublisher(staged)
        try waitForExit(pid, timeout: 45)

        let backup = parent.appendingPathComponent(".CukControl-rollback-\(UUID().uuidString).app")
        let hadTarget = manager.fileExists(atPath: target.path)
        do {
            if hadTarget { try manager.moveItem(at: target, to: backup) }
            try manager.moveItem(at: staged, to: target)
            let open = Process()
            open.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            open.arguments = ["-n", "-a", target.path]
            try run(open, timeout: 30, operation: "启动更新后的应用")
            try waitForLaunch(target, bundleID: bundleID,
                              excluding: ProcessInfo.processInfo.processIdentifier, timeout: 20)
        } catch {
            do {
                if manager.fileExists(atPath: backup.path) {
                    let failed = work.appendingPathComponent("CukControl-failed.app")
                    if manager.fileExists(atPath: target.path) { try manager.moveItem(at: target, to: failed) }
                    try manager.moveItem(at: backup, to: target)
                    if manager.fileExists(atPath: failed.path) { try manager.removeItem(at: failed) }
                } else if !hadTarget, manager.fileExists(atPath: target.path) {
                    try manager.removeItem(at: target)
                }
            } catch {
                throw failure("更新失败且旧应用恢复失败：\(error.localizedDescription)；旧版位置：\(backup.path)")
            }
            throw error
        }
        guard hadTarget else { return nil }
        do {
            try manager.removeItem(at: backup)
            return nil
        } catch {
            return "新版已启动，旧版回退包仍在 \(backup.path)：\(error.localizedDescription)"
        }
    }

    private static func sha256(of url: URL) throws -> String {
        let file = try FileHandle(forReadingFrom: url)
        defer { try? file.close() }
        var hash = SHA256()
        while let chunk = try file.read(upToCount: 1 << 20), !chunk.isEmpty { hash.update(data: chunk) }
        return hash.finalize().map { String(format: "%02x", $0) }.joined()
    }

    private static func verifyPublisher(_ staged: URL) throws {
        guard let bundleID = Bundle.main.bundleIdentifier else { throw failure("当前应用身份缺失") }
        let installed = try signingInfo(Bundle.main.bundleURL)
        let candidate = try signingInfo(staged)
        guard installed.identifier == bundleID, candidate.identifier == bundleID else {
            throw failure("应用签名标识不匹配")
        }
        // GitHub CI packages are ad-hoc signed; their pinned repository asset digest is verified before this.
        guard candidate.team == installed.team else {
            throw failure("更新发布者与当前应用不一致")
        }
    }

    private static func signingInfo(_ url: URL) throws -> (identifier: String, team: String?) {
        var code: SecStaticCode?
        var status = SecStaticCodeCreateWithPath(url as CFURL, [], &code)
        guard status == errSecSuccess, let code else { throw failure("读取应用签名失败（\(status)）") }
        status = SecStaticCodeCheckValidity(code, [], nil)
        guard status == errSecSuccess else { throw failure("应用签名无效（\(status)）") }
        var raw: CFDictionary?
        status = SecCodeCopySigningInformation(code, SecCSFlags(rawValue: kSecCSSigningInformation), &raw)
        guard status == errSecSuccess, let info = raw as? [String: Any],
              let identifier = info[kSecCodeInfoIdentifier as String] as? String else {
            throw failure("读取签名发布者失败（\(status)）")
        }
        return (identifier, info[kSecCodeInfoTeamIdentifier as String] as? String)
    }

    private static func waitForExit(_ pid: pid_t, timeout: TimeInterval) throws {
        let deadline = ProcessInfo.processInfo.systemUptime + timeout
        while ProcessInfo.processInfo.systemUptime < deadline {
            guard let app = NSRunningApplication(processIdentifier: pid),
                  app.bundleIdentifier == Bundle.main.bundleIdentifier else { return }
            Thread.sleep(forTimeInterval: 0.1)
        }
        throw failure("旧应用未在 \(Int(timeout)) 秒内退出")
    }

    private static func waitForLaunch(_ target: URL, bundleID: String,
                                      excluding pid: pid_t, timeout: TimeInterval) throws {
        let deadline = ProcessInfo.processInfo.systemUptime + timeout
        while ProcessInfo.processInfo.systemUptime < deadline {
            if NSRunningApplication.runningApplications(withBundleIdentifier: bundleID)
                .contains(where: {
                    $0.processIdentifier != pid && $0.bundleURL?.standardizedFileURL == target
                }) { return }
            Thread.sleep(forTimeInterval: 0.1)
        }
        throw failure("更新后的应用未在 \(Int(timeout)) 秒内启动")
    }

    private static func run(_ process: Process, timeout: TimeInterval, operation: String) throws {
        try process.run()
        let deadline = ProcessInfo.processInfo.systemUptime + timeout
        while process.isRunning && ProcessInfo.processInfo.systemUptime < deadline {
            Thread.sleep(forTimeInterval: 0.1)
        }
        if process.isRunning {
            process.terminate()
            let stopDeadline = ProcessInfo.processInfo.systemUptime + 1
            while process.isRunning && ProcessInfo.processInfo.systemUptime < stopDeadline {
                Thread.sleep(forTimeInterval: 0.05)
            }
            if process.isRunning { _ = kill(process.processIdentifier, SIGKILL) }
            process.waitUntilExit()
            throw failure("\(operation)超时")
        }
        guard process.terminationStatus == 0 else { throw failure("\(operation)失败（\(process.terminationStatus)）") }
    }

    private static func failure(_ message: String) -> NSError {
        NSError(domain: "CukControlUpdater", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
#endif
