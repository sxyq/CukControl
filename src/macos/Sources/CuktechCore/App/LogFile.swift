import Foundation

public final class LogFile: @unchecked Sendable {
    private struct RetryState {
        var failures = 0
        var nextAttempt = Date.distantPast
    }

    private let url: URL
    private static let queue = DispatchQueue(label: "io.ultratree.log-file", qos: .utility)
    private static let timestampFormatter = ISO8601DateFormatter()
    private static let maximumFileBytes = 1_048_576
    private static var retryStates: [String: RetryState] = [:]
    private static var reportedCapacityPaths = Set<String>()

    public init(url: URL) {
        self.url = url
    }

    public func write(_ line: String) {
        let at = Date()
        Self.queue.async { self.append(Data("[\(Self.timestampFormatter.string(from: at))] \(line)\n".utf8)) }
    }

    public func flush() { Self.queue.sync {} }

    private func append(_ data: Data) {
        let old = url.appendingPathExtension("1")
        let archive = old.appendingPathExtension("gz")
        if FileManager.default.fileExists(atPath: old.path), !compress(old, to: archive) {
            writeWithinLimit(data)
            return
        }

        guard let size = fileSize(url) else { return }
        if size + data.count > Self.maximumFileBytes {
            guard !FileManager.default.fileExists(atPath: old.path),
                  (try? FileManager.default.moveItem(at: url, to: old)) != nil else {
                writeWithinLimit(data)
                return
            }
            _ = compress(old, to: archive)
        }
        writeWithinLimit(data)
    }

    private func writeWithinLimit(_ data: Data) {
        guard let size = fileSize(url), size + data.count <= Self.maximumFileBytes else {
            let key = url.standardizedFileURL.path
            if Self.reportedCapacityPaths.insert(key).inserted {
                FileHandle.standardError.write(Data("CukControl local log capacity reached; new lines are withheld until rotation recovers\n".utf8))
            }
            return
        }
        if FileManager.default.fileExists(atPath: url.path) {
            guard let handle = try? FileHandle(forWritingTo: url) else { return }
            handle.seekToEndOfFile()
            handle.write(data)
            try? handle.close()
        } else {
            try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                     withIntermediateDirectories: true)
            try? data.write(to: url, options: .atomic)
        }
    }

    private func fileSize(_ file: URL) -> Int? {
        guard FileManager.default.fileExists(atPath: file.path) else { return 0 }
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: file.path),
              let size = attributes[.size] as? NSNumber else { return nil }
        return size.intValue
    }

    private func compress(_ source: URL, to archive: URL) -> Bool {
        let key = source.standardizedFileURL.path
        let now = Date()
        if let state = Self.retryStates[key], state.nextAttempt > now { return false }
        let temporary = archive.deletingLastPathComponent()
            .appendingPathComponent(".\(archive.lastPathComponent).\(UUID().uuidString).tmp")
        guard FileManager.default.createFile(atPath: temporary.path, contents: nil),
              let output = try? FileHandle(forWritingTo: temporary) else {
            recordCompressionFailure(for: key, at: now)
            return false
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/gzip")
        process.arguments = ["-c", source.path]
        process.standardOutput = output
        process.standardError = FileHandle.nullDevice
        let finished = DispatchSemaphore(value: 0)
        process.terminationHandler = { _ in finished.signal() }
        do {
            try process.run()
        } catch {
            try? output.close()
            try? FileManager.default.removeItem(at: temporary)
            recordCompressionFailure(for: key, at: now)
            return false
        }

        if finished.wait(timeout: .now() + 2) == .timedOut {
            process.terminate()
            DispatchQueue.global(qos: .utility).async {
                process.waitUntilExit()
                try? output.close()
                try? FileManager.default.removeItem(at: temporary)
            }
            recordCompressionFailure(for: key, at: now)
            return false
        }
        try? output.close()
        guard process.terminationStatus == 0 else {
            try? FileManager.default.removeItem(at: temporary)
            recordCompressionFailure(for: key, at: now)
            return false
        }

        do {
            if FileManager.default.fileExists(atPath: archive.path) {
                _ = try FileManager.default.replaceItemAt(archive, withItemAt: temporary)
            } else {
                try FileManager.default.moveItem(at: temporary, to: archive)
            }
            try FileManager.default.removeItem(at: source)
            Self.retryStates.removeValue(forKey: key)
            Self.reportedCapacityPaths.remove(url.standardizedFileURL.path)
            return true
        } catch {
            try? FileManager.default.removeItem(at: temporary)
            recordCompressionFailure(for: key, at: now)
            return false
        }
    }

    private func recordCompressionFailure(for key: String, at now: Date) {
        var state = Self.retryStates[key] ?? RetryState()
        state.failures = min(3, state.failures + 1)
        state.nextAttempt = now.addingTimeInterval(state.failures == 3 ? 60 : 1)
        Self.retryStates[key] = state
    }
}
