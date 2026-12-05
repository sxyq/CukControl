#if os(macOS)
import AppKit
import CryptoKit
import Foundation
import Darwin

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
        guard let asset = release.assetURL else { throw failure("发布包没有下载地址") }
        let (zip, response) = try await URLSession.shared.download(from: asset)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw failure("下载发布包失败") }
        if let digest = release.digest, digest.hasPrefix("sha256:") {
            let expected = String(digest.dropFirst("sha256:".count))
            let actual = SHA256.hash(data: try Data(contentsOf: zip)).map { String(format: "%02x", $0) }.joined()
            guard actual.caseInsensitiveCompare(expected) == .orderedSame else { throw failure("发布包完整性验证失败") }
        }

        let work = FileManager.default.temporaryDirectory
            .appendingPathComponent("CukControl-update-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
        let unzip = Process()
        unzip.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        unzip.arguments = ["-x", "-k", zip.path, work.path]
        do { try unzip.run() } catch {
            try? FileManager.default.removeItem(at: work)
            throw error
        }
        unzip.waitUntilExit()
        let staged = work.appendingPathComponent("CukControl.app", isDirectory: true)
        guard unzip.terminationStatus == 0,
              Bundle(url: staged)?.infoDictionary?["CFBundleShortVersionString"] as? String == release.version,
              Bundle(url: staged)?.bundleIdentifier == Bundle.main.bundleIdentifier else {
            try? FileManager.default.removeItem(at: work)
            throw failure("下载内容不是有效的 CukControl 应用")
        }

        let current = Bundle.main.bundleURL.standardizedFileURL
        let target = current.deletingLastPathComponent().appendingPathComponent("CukControl.app")
        let helper = Process()
        helper.executableURL = Bundle.main.executableURL!
        helper.arguments = ["--apply-update", staged.path, target.path, current.path,
                            String(ProcessInfo.processInfo.processIdentifier), work.path]
        do { try helper.run() } catch {
            try? FileManager.default.removeItem(at: work)
            throw error
        }
    }

    static func applyStagedUpdate(_ args: [String]) throws {
        guard args.count == 5, let pid = Int32(args[3]),
              Bundle.main.bundleURL.standardizedFileURL.path == args[2] else {
            throw failure("更新参数无效")
        }
        let staged = URL(fileURLWithPath: args[0])
        let target = URL(fileURLWithPath: args[1])
        let current = URL(fileURLWithPath: args[2])
        let work = URL(fileURLWithPath: args[4])
        guard staged == work.appendingPathComponent("CukControl.app"),
              work.deletingLastPathComponent().standardizedFileURL == FileManager.default.temporaryDirectory.standardizedFileURL,
              work.lastPathComponent.hasPrefix("CukControl-update-"),
              target == current.deletingLastPathComponent().appendingPathComponent("CukControl.app"),
              staged.lastPathComponent == "CukControl.app", target.lastPathComponent == "CukControl.app",
              Bundle(url: staged)?.bundleIdentifier == Bundle.main.bundleIdentifier else {
            throw failure("更新应用身份不匹配")
        }
        while kill(pid, 0) == 0 { usleep(100_000) }

        let manager = FileManager.default
        defer { try? manager.removeItem(at: work) }
        if manager.fileExists(atPath: target.path) {
            _ = try manager.replaceItemAt(target, withItemAt: staged, backupItemName: nil, options: [])
        } else {
            try manager.moveItem(at: staged, to: target)
        }
        if current != target, current.lastPathComponent == "Wattkin.app",
           current.deletingLastPathComponent() == target.deletingLastPathComponent() {
            try manager.removeItem(at: current)
        }
        let open = Process()
        open.executableURL = URL(fileURLWithPath: "/usr/bin/open")
        open.arguments = ["-a", target.path]
        try open.run()
    }

    private static func failure(_ message: String) -> NSError {
        NSError(domain: "CukControlUpdater", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
#endif
