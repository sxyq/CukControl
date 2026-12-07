import Foundation

public enum CaptureArchiveReader {
    public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int) {
        let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" || $0.lastPathComponent.hasSuffix(".json.gz") }
            .sorted { $0.pathExtension == "gz" && $1.pathExtension != "gz" }
        var results: [String: CaptureResult] = [:]
        var unreadable = 0
        for file in files {
            do {
                let data: Data
                if file.pathExtension == "gz" {
                    let gzip = Process(), output = Pipe()
                    gzip.executableURL = URL(fileURLWithPath: "/usr/bin/gzip")
                    gzip.arguments = ["-dc", file.path]
                    gzip.standardOutput = output
                    try gzip.run()
                    data = output.fileHandleForReading.readDataToEndOfFile()
                    gzip.waitUntilExit()
                    guard gzip.terminationStatus == 0 else { throw CocoaError(.fileReadCorruptFile) }
                } else { data = try Data(contentsOf: file) }
                let records: [CaptureResult]
                if let batch = try? JSONDecoder().decode([CaptureResult].self, from: data) {
                    guard batch.count == 4, Set(batch.map(\.portIndex)) == Set([1, 2, 3, 4]),
                          let first = batch.first,
                          batch.allSatisfy({ $0.startedAt == first.startedAt &&
                              $0.endedAt == first.endedAt && $0.deviceAddress == first.deviceAddress }) else {
                        throw CocoaError(.fileReadCorruptFile)
                    }
                    records = batch
                } else {
                    records = [try JSONDecoder().decode(CaptureResult.self, from: data)]
                }
                guard records.allSatisfy({ (1...4).contains($0.portIndex) && $0.startedAt <= $0.endedAt }) else {
                    throw CocoaError(.fileReadCorruptFile)
                }
                for result in records { results[result.id] = result }
            } catch {
                unreadable += 1
            }
        }
        return (results.values.sorted { $0.startedAt > $1.startedAt }, unreadable)
    }
}
