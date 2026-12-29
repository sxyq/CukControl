import Foundation

public struct CaptureArchiveSummary: Sendable, Equatable, Identifiable, Decodable {
    public let sessionID: String?
    public let portIndex: Int
    public let portName: String
    public let startedAt: Date
    public let endedAt: Date
    public let energyWh: Double
    public let sampleCount: Int
    public let reason: CaptureEndReason?
    public let deviceAddress: String?
    public let deviceName: String?
    public let sceneMode: Int?
    public let cableLabel: String?
    public let customTitle: String?
    public let peakPower: Double?
    public let isResumed: Bool?

    public var id: String {
        if let sessionID { return "\(sessionID)-\(portIndex)" }
        let suffix = "\(startedAt.timeIntervalSince1970)-\(portIndex)"
        return deviceAddress.map { "\($0.filter(\.isHexDigit))-\(suffix)" } ?? suffix
    }
    public var archiveGroupID: String {
        if let sessionID { return sessionID }
        let period = "\(startedAt.timeIntervalSince1970)-\(endedAt.timeIntervalSince1970)"
        return deviceAddress.map { "\($0)-\(period)" } ?? period
    }
    public var deviceLabel: String {
        guard let deviceAddress else { return "旧记录 · 设备未记录" }
        if let deviceName, !deviceName.isEmpty { return "\(deviceName) · \(deviceAddress)" }
        return deviceAddress
    }

    public init(
        sessionID: String? = nil,
        portIndex: Int,
        portName: String,
        startedAt: Date,
        endedAt: Date,
        energyWh: Double,
        sampleCount: Int,
        reason: CaptureEndReason?,
        deviceAddress: String?,
        deviceName: String?,
        sceneMode: Int?,
        cableLabel: String?,
        customTitle: String? = nil,
        peakPower: Double? = nil,
        isResumed: Bool? = nil
    ) {
        self.sessionID = sessionID
        self.portIndex = portIndex
        self.portName = portName
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.energyWh = energyWh
        self.sampleCount = sampleCount
        self.reason = reason
        self.deviceAddress = deviceAddress
        self.deviceName = deviceName
        self.sceneMode = sceneMode
        self.cableLabel = cableLabel
        self.customTitle = customTitle
        self.peakPower = peakPower
        self.isResumed = isResumed
    }

    public init(_ record: CaptureResult) {
        sessionID = nil
        portIndex = record.portIndex
        portName = record.portName
        startedAt = record.startedAt
        endedAt = record.endedAt
        energyWh = record.stats.energyWh
        sampleCount = record.stats.sampleCount
        reason = record.reason
        deviceAddress = record.deviceAddress
        deviceName = record.deviceName
        sceneMode = record.sceneMode
        cableLabel = record.cableLabel
        customTitle = record.customTitle
        peakPower = record.stats.peakPower
        isResumed = nil
    }

    private enum CodingKeys: String, CodingKey {
        case portIndex, portName, startedAt, endedAt, stats, deviceAddress, deviceName, reason
        case sceneMode, cableLabel, customTitle
    }
    private struct Stats: Decodable {
        let energyWh: Double
        let sampleCount: Int
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let stats = try container.decode(Stats.self, forKey: .stats)
        sessionID = nil
        portIndex = try container.decode(Int.self, forKey: .portIndex)
        portName = try container.decode(String.self, forKey: .portName)
        startedAt = try container.decode(Date.self, forKey: .startedAt)
        endedAt = try container.decode(Date.self, forKey: .endedAt)
        energyWh = stats.energyWh
        sampleCount = stats.sampleCount
        reason = try container.decodeIfPresent(CaptureEndReason.self, forKey: .reason)
        deviceAddress = try container.decodeIfPresent(String.self, forKey: .deviceAddress)
        deviceName = try container.decodeIfPresent(String.self, forKey: .deviceName)
        sceneMode = try container.decodeIfPresent(Int.self, forKey: .sceneMode)
        cableLabel = try container.decodeIfPresent(String.self, forKey: .cableLabel)
        customTitle = try container.decodeIfPresent(String.self, forKey: .customTitle)
        peakPower = nil
        isResumed = nil
    }
}

public enum CaptureArchiveReader {
    public static func readSummaries(in directory: URL) throws -> (summaries: [CaptureArchiveSummary], unreadable: Int) {
        var summaries: [String: CaptureArchiveSummary] = [:]
        var unreadable = 0
        for file in try files(in: directory) {
            do {
                for summary in try decodeSummaries(data(from: file)) {
                    guard (1...4).contains(summary.portIndex), summary.startedAt <= summary.endedAt else {
                        throw CocoaError(.fileReadCorruptFile)
                    }
                    summaries[summary.id] = summary
                }
            } catch {
                unreadable += 1
            }
        }
        return (summaries.values.sorted { $0.startedAt > $1.startedAt }, unreadable)
    }

    public static func readGroup(_ id: String, in directory: URL) throws -> [CaptureResult] {
        let archives = try files(in: directory)
        // 现行四口归档按组命名，直接读取所选文件。旧版逐口文件按内容归组。
        if let batch = archives.last(where: { $0.lastPathComponent == id + ".json.gz" || $0.lastPathComponent == id + ".json" }) {
            let records = try decodeRecords(data(from: batch))
            if records.count == 4, records.first?.archiveGroupID == id {
                return records.sorted { $0.portIndex < $1.portIndex }
            }
        }
        var results: [CaptureResult] = []
        for file in archives {
            do {
                let data = try data(from: file)
                guard try decodeSummaries(data).contains(where: { $0.archiveGroupID == id }) else { continue }
                results.append(contentsOf: try decodeRecords(data).filter { $0.archiveGroupID == id })
            } catch {
                continue
            }
        }
        guard !results.isEmpty else { throw CocoaError(.fileNoSuchFile) }
        return results.sorted { $0.portIndex < $1.portIndex }
    }

    public static func read(in directory: URL) throws -> (records: [CaptureResult], unreadable: Int) {
        var results: [String: CaptureResult] = [:]
        var unreadable = 0
        for file in try files(in: directory) {
            do {
                for record in try decodeRecords(data(from: file)) { results[record.id] = record }
            } catch {
                unreadable += 1
            }
        }
        return (results.values.sorted { $0.startedAt > $1.startedAt }, unreadable)
    }

    private static func files(in directory: URL) throws -> [URL] {
        try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" || $0.lastPathComponent.hasSuffix(".json.gz") }
            .sorted { $0.pathExtension == "gz" && $1.pathExtension != "gz" }
    }

    private static func data(from file: URL) throws -> Data {
        guard file.pathExtension == "gz" else { return try Data(contentsOf: file) }
        let gzip = Process(), output = Pipe()
        gzip.executableURL = URL(fileURLWithPath: "/usr/bin/gzip")
        gzip.arguments = ["-dc", file.path]
        gzip.standardOutput = output
        try gzip.run()
        let data = output.fileHandleForReading.readDataToEndOfFile()
        gzip.waitUntilExit()
        guard gzip.terminationStatus == 0 else { throw CocoaError(.fileReadCorruptFile) }
        return data
    }

    private static func decodeSummaries(_ data: Data) throws -> [CaptureArchiveSummary] {
        if let batch = try? JSONDecoder().decode([CaptureArchiveSummary].self, from: data) { return batch }
        return [try JSONDecoder().decode(CaptureArchiveSummary.self, from: data)]
    }

    private static func decodeRecords(_ data: Data) throws -> [CaptureResult] {
        let records: [CaptureResult]
        if let batch = try? JSONDecoder().decode([CaptureResult].self, from: data) {
            records = batch
        } else {
            records = [try JSONDecoder().decode(CaptureResult.self, from: data)]
        }
        guard records.allSatisfy({ (1...4).contains($0.portIndex) && $0.startedAt <= $0.endedAt }) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        if records.count > 1 {
            guard records.count == 4, Set(records.map(\.portIndex)) == Set([1, 2, 3, 4]),
                  let first = records.first,
                  records.allSatisfy({ $0.startedAt == first.startedAt && $0.endedAt == first.endedAt &&
                      $0.deviceAddress == first.deviceAddress }) else { throw CocoaError(.fileReadCorruptFile) }
        }
        return records
    }
}
