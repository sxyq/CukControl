import Foundation
import CuktechCore

struct CaptureArchiveLoad {
    let summaries: [CaptureArchiveSummary]
    let unreadable: Int
}

final class CaptureArchiveStore {
    private let directory: URL
    private let queue = DispatchQueue(label: "io.cukcontrol.capture-archive", qos: .utility)

    init(directory: URL = AppSettings.directory.appendingPathComponent("Captures", isDirectory: true)) {
        self.directory = directory
    }

    func loadSummaries(_ completion: @escaping (Result<CaptureArchiveLoad, Error>) -> Void) {
        queue.async { [self] in
            do {
                try prepareDirectory()
                let loaded = try CaptureArchiveReader.readSummaries(in: directory)
                DispatchQueue.main.async {
                    completion(.success(CaptureArchiveLoad(summaries: loaded.summaries, unreadable: loaded.unreadable)))
                }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func loadGroup(_ id: String, _ completion: @escaping (Result<[CaptureResult], Error>) -> Void) {
        queue.async { [self] in
            do {
                let records = try CaptureArchiveReader.readGroup(id, in: directory)
                DispatchQueue.main.async { completion(.success(records)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func save(_ records: [CaptureResult], _ completion: @escaping (Result<[CaptureArchiveSummary], Error>) -> Void) {
        let file = directory.appendingPathComponent(CaptureArchiveSummary(records[0]).archiveGroupID + ".json")
        queue.async { [self] in
            do {
                try prepareDirectory()
                try JSONEncoder().encode(records).write(to: file, options: .atomic)
                let gzip = Process()
                gzip.executableURL = URL(fileURLWithPath: "/usr/bin/gzip")
                gzip.arguments = ["-f", file.path]
                try gzip.run()
                gzip.waitUntilExit()
                guard gzip.terminationStatus == 0 else { throw CocoaError(.fileWriteUnknown) }
                let summaries = records.map(CaptureArchiveSummary.init)
                DispatchQueue.main.async { completion(.success(summaries)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func delete(_ summaries: [CaptureArchiveSummary], _ completion: @escaping (Result<Set<String>, Error>) -> Void) {
        let ids = Set(summaries.map(\.id))
        let archiveID = summaries[0].archiveGroupID
        queue.async { [self] in
            do {
                var found = false
                for id in ids.sorted() {
                    for ext in ["json", "json.gz"] {
                        let file = directory.appendingPathComponent(id + "." + ext)
                        if FileManager.default.fileExists(atPath: file.path) {
                            try FileManager.default.removeItem(at: file)
                            found = true
                        }
                    }
                }
                for ext in ["json", "json.gz"] {
                    let file = directory.appendingPathComponent(archiveID + "." + ext)
                    if FileManager.default.fileExists(atPath: file.path) {
                        try FileManager.default.removeItem(at: file)
                        found = true
                    }
                }
                guard found else { throw CocoaError(.fileNoSuchFile) }
                DispatchQueue.main.async { completion(.success(ids)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func flush() { queue.sync {} }

    private func prepareDirectory() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true,
                                                attributes: [.posixPermissions: 0o700])
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: directory.path)
    }
}
