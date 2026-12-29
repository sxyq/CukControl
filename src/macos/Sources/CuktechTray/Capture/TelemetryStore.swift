import Foundation
import SQLite3
import CuktechCore

private let SQLITE_TRANSIENT = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

struct PersistedLiveSample: Sendable {
    let deviceMac: String
    let portIndex: Int
    let ts: Double
    let voltage: Double
    let current: Double
    let power: Double
    let live: Bool
    let state: UInt8?
    let sharedOwner: Int?
    let isSharedPassenger: Bool
    let maximumInterval: Double?
}

struct ResumableSessionInfo: Identifiable, Equatable, Sendable {
    let id: String
    let deviceAddress: String
    let startedAt: Date
    let endedAt: Date
    let energyWh: Double
    let customTitle: String?
}

struct SessionPortSnapshot: Sendable {
    let portIndex: Int
    let portName: String
    let energyWh: Double
    let sampleCount: Int
    let peakPower: Double
    let cableLabel: String?
    let protocolLabel: String?
}

struct SessionSampleRow: Sendable {
    let portIndex: Int
    let ts: Double
    let voltage: Double
    let current: Double
    let power: Double
    let live: Bool
    let state: UInt8?
    let sharedPassenger: Bool
    let maximumInterval: Double?

    var isPureIdle: Bool {
        !live && power <= 0.05 && voltage <= 0.05 && current <= 0.05
            && !sharedPassenger && (state ?? 0) != 0x11 && maximumInterval != 0
    }

    func withMaximumInterval(_ value: Double?) -> SessionSampleRow {
        SessionSampleRow(
            portIndex: portIndex,
            ts: ts,
            voltage: voltage,
            current: current,
            power: power,
            live: live,
            state: state,
            sharedPassenger: sharedPassenger,
            maximumInterval: value
        )
    }
}

/// 无损空载样本压缩器：保留跳变边沿与 20 秒心跳锚点，保证积分电量、有效时长及曲线连续基线完全一致。
struct SessionSampleIdleCompactor {
    private var lastPersisted: [SessionSampleRow?] = Array(repeating: nil, count: 4)
    private var deferredIdle: [SessionSampleRow?] = Array(repeating: nil, count: 4)

    mutating func reset() {
        lastPersisted = Array(repeating: nil, count: 4)
        deferredIdle = Array(repeating: nil, count: 4)
    }

    mutating func push(_ row: SessionSampleRow, into output: inout [SessionSampleRow]) {
        let idx = row.portIndex - 1
        guard (0..<4).contains(idx) else {
            output.append(row)
            return
        }
        if !row.isPureIdle {
            if let deferred = deferredIdle[idx] {
                let maxInt = lastPersisted[idx].map { max(deferred.maximumInterval ?? 0, deferred.ts - $0.ts + 5.0) }
                    ?? deferred.maximumInterval
                let adjusted = deferred.withMaximumInterval(maxInt)
                output.append(adjusted)
                lastPersisted[idx] = adjusted
                deferredIdle[idx] = nil
            }
            output.append(row)
            lastPersisted[idx] = row
            return
        }

        if let last = lastPersisted[idx], last.isPureIdle {
            if row.ts - last.ts >= 20.0 {
                deferredIdle[idx] = nil
                let maxInt = max(row.maximumInterval ?? 0, row.ts - last.ts + 5.0)
                let heartbeat = row.withMaximumInterval(maxInt)
                output.append(heartbeat)
                lastPersisted[idx] = heartbeat
            } else {
                deferredIdle[idx] = row
            }
        } else {
            deferredIdle[idx] = nil
            output.append(row)
            lastPersisted[idx] = row
        }
    }

    mutating func flush(into output: inout [SessionSampleRow]) {
        for idx in 0..<4 {
            guard let deferred = deferredIdle[idx] else { continue }
            let maxInt = lastPersisted[idx].map { max(deferred.maximumInterval ?? 0, deferred.ts - $0.ts + 5.0) }
                ?? deferred.maximumInterval
            let adjusted = deferred.withMaximumInterval(maxInt)
            output.append(adjusted)
            lastPersisted[idx] = adjusted
            deferredIdle[idx] = nil
        }
    }
}

private enum TelemetryStoreError: LocalizedError {
    case sqlite(String)
    case notFound

    var errorDescription: String? {
        switch self {
        case .sqlite(let message): return message
        case .notFound: return "未找到指定的充电分段记录"
        }
    }
}

/// 统一遥测与自动分段 SQLite 存储：WAL 模式、增量空间回收与攒批写盘，存储与事务开销极低。
final class TelemetryStore {
    let databaseURL: URL
    private let legacyDirectory: URL
    private let queue = DispatchQueue(label: "io.cukcontrol.telemetry-store", qos: .utility)
    private var db: OpaquePointer?
    private var prepared = false
    private var lastPruneTime: Double = 0
    private var liveBuffer: [PersistedLiveSample] = []
    private var lastLiveFlushWall: Double = 0
    private var stmtInsertLiveSample: OpaquePointer?
    private var stmtInsertSessionSample: OpaquePointer?
    private var stmtUpsertSessionPort: OpaquePointer?
    private var stmtSessionSeqByID: OpaquePointer?

    init(
        databaseURL: URL = AppSettings.directory.appendingPathComponent("telemetry.sqlite"),
        legacyDirectory: URL = AppSettings.directory.appendingPathComponent("Captures", isDirectory: true)
    ) {
        self.databaseURL = databaseURL
        self.legacyDirectory = legacyDirectory
    }

    deinit {
        finalizeCachedStatements()
        if let db {
            sqlite3_close(db)
        }
    }

    // MARK: - 实时波形滚动历史（重启恢复 30 分钟曲线）

    func recordLiveSamples(_ rows: [PersistedLiveSample]) {
        guard !rows.isEmpty else { return }
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                liveBuffer.append(contentsOf: rows)
                let nowWall = Date().timeIntervalSince1970
                if lastLiveFlushWall <= 0 {
                    lastLiveFlushWall = nowWall
                }
                if liveBuffer.count >= 32 || (nowWall - lastLiveFlushWall >= 5.0) {
                    try flushLiveBufferSync()
                }
            } catch {
                // 实时写盘失败时不阻塞 UI
            }
        }
    }

    func flushLiveSamplesAsync() {
        queue.async { [self] in
            guard prepared, db != nil else { return }
            try? flushLiveBufferSync()
        }
    }

    private func flushLiveBufferSync() throws {
        guard !liveBuffer.isEmpty else { return }
        let rows = liveBuffer
        liveBuffer.removeAll(keepingCapacity: true)
        guard let stmt = stmtInsertLiveSample else { return }

        let nowWall = Date().timeIntervalSince1970
        lastLiveFlushWall = nowWall

        try inTransaction {
            for row in rows {
                sqlite3_reset(stmt)
                sqlite3_clear_bindings(stmt)
                bindText(stmt, 1, row.deviceMac)
                sqlite3_bind_double(stmt, 2, row.ts)
                sqlite3_bind_int(stmt, 3, Int32(row.portIndex))
                sqlite3_bind_double(stmt, 4, row.voltage)
                sqlite3_bind_double(stmt, 5, row.current)
                sqlite3_bind_double(stmt, 6, row.power)
                sqlite3_bind_int(stmt, 7, row.live ? 1 : 0)
                bindOptionalInt(stmt, 8, row.state.map(Int.init))
                bindOptionalInt(stmt, 9, row.sharedOwner)
                sqlite3_bind_int(stmt, 10, row.isSharedPassenger ? 1 : 0)
                bindOptionalDouble(stmt, 11, row.maximumInterval)
                guard sqlite3_step(stmt) == SQLITE_DONE else {
                    throw TelemetryStoreError.sqlite(lastSQLiteError())
                }
            }

            if nowWall - lastPruneTime >= 120 {
                lastPruneTime = nowWall
                let cutoff = nowWall - 2100
                let prune = try prepareStatement("DELETE FROM live_samples WHERE ts < ?;")
                defer { sqlite3_finalize(prune) }
                sqlite3_bind_double(prune, 1, cutoff)
                guard sqlite3_step(prune) == SQLITE_DONE else {
                    throw TelemetryStoreError.sqlite(lastSQLiteError())
                }
            }
        }
    }

    func loadRecentLiveSamples(deviceMac: String, since: Date, completion: @escaping ([PersistedLiveSample]) -> Void) {
        let cutoff = since.timeIntervalSince1970
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                try flushLiveBufferSync()
                let sql = """
                SELECT device_mac, port_index, ts, voltage, current, power, live, state, shared_owner, shared_passenger, max_interval
                FROM live_samples
                WHERE device_mac = ? AND ts >= ?
                ORDER BY ts ASC, port_index ASC;
                """
                let stmt = try prepareStatement(sql)
                defer { sqlite3_finalize(stmt) }
                bindText(stmt, 1, deviceMac)
                sqlite3_bind_double(stmt, 2, cutoff)
                var result: [PersistedLiveSample] = []
                while sqlite3_step(stmt) == SQLITE_ROW {
                    let row = PersistedLiveSample(
                        deviceMac: colString(stmt, 0),
                        portIndex: Int(sqlite3_column_int(stmt, 1)),
                        ts: sqlite3_column_double(stmt, 2),
                        voltage: sqlite3_column_double(stmt, 3),
                        current: sqlite3_column_double(stmt, 4),
                        power: sqlite3_column_double(stmt, 5),
                        live: sqlite3_column_int(stmt, 6) != 0,
                        state: colOptionalInt(stmt, 7).map { UInt8(clamping: $0) },
                        sharedOwner: colOptionalInt(stmt, 8),
                        isSharedPassenger: sqlite3_column_int(stmt, 9) != 0,
                        maximumInterval: colOptionalDouble(stmt, 10)
                    )
                    result.append(row)
                }
                DispatchQueue.main.async { completion(result) }
            } catch {
                DispatchQueue.main.async { completion([]) }
            }
        }
    }

    // MARK: - 自动分段生命周期与重启续接

    func findResumableSession(deviceMac: String, maxGapSeconds: Double, completion: @escaping (ResumableSessionInfo?) -> Void) {
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                let nowTs = Date().timeIntervalSince1970
                let minEndedAt = nowTs - maxGapSeconds

                // 将已超过允许续接窗口的遗留 active 段自动封存为断连结束。
                try inTransaction {
                    let closeStale = try prepareStatement("""
                    UPDATE sessions SET status = 'archived', reason = 'disconnected'
                    WHERE device_mac = ? AND status = 'active' AND ended_at < ?;
                    """)
                    defer { sqlite3_finalize(closeStale) }
                    bindText(closeStale, 1, deviceMac)
                    sqlite3_bind_double(closeStale, 2, minEndedAt)
                    guard sqlite3_step(closeStale) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }
                }

                let query = """
                SELECT s.id, s.started_at, s.ended_at, s.custom_title,
                       COALESCE((SELECT SUM(sp.energy_wh) FROM session_ports sp WHERE sp.session_id = s.id), 0)
                FROM sessions s
                WHERE s.device_mac = ? AND s.status = 'active' AND s.ended_at >= ?
                ORDER BY s.ended_at DESC
                LIMIT 1;
                """
                let stmt = try prepareStatement(query)
                defer { sqlite3_finalize(stmt) }
                bindText(stmt, 1, deviceMac)
                sqlite3_bind_double(stmt, 2, minEndedAt)
                var info: ResumableSessionInfo?
                if sqlite3_step(stmt) == SQLITE_ROW {
                    let latestID = colString(stmt, 0)
                    info = ResumableSessionInfo(
                        id: latestID,
                        deviceAddress: deviceMac,
                        startedAt: Date(timeIntervalSince1970: sqlite3_column_double(stmt, 1)),
                        endedAt: Date(timeIntervalSince1970: sqlite3_column_double(stmt, 2)),
                        energyWh: sqlite3_column_double(stmt, 4),
                        customTitle: colOptionalString(stmt, 3)
                    )
                    try inTransaction {
                        let closeOthers = try prepareStatement("""
                        UPDATE sessions SET status = 'archived', reason = 'disconnected'
                        WHERE device_mac = ? AND status = 'active' AND id != ?;
                        """)
                        defer { sqlite3_finalize(closeOthers) }
                        bindText(closeOthers, 1, deviceMac)
                        bindText(closeOthers, 2, latestID)
                        guard sqlite3_step(closeOthers) == SQLITE_DONE else {
                            throw TelemetryStoreError.sqlite(lastSQLiteError())
                        }
                    }
                }
                DispatchQueue.main.async { completion(info) }
            } catch {
                DispatchQueue.main.async { completion(nil) }
            }
        }
    }

    func createSession(
        id: String,
        deviceMac: String,
        deviceName: String?,
        startedAt: Date,
        firmware: String?,
        sceneMode: Int?,
        ports: [SessionPortSnapshot]
    ) {
        let startTs = startedAt.timeIntervalSince1970
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                try inTransaction {
                    let insertSession = try prepareStatement("""
                    INSERT INTO sessions
                    (id, device_mac, device_name, started_at, ended_at, status, reason, firmware, scene_mode, custom_title, is_resumed, group_peak_power, group_effective_seconds)
                    VALUES (?, ?, ?, ?, ?, 'active', 'automatic', ?, ?, NULL, 0, NULL, 0)
                    ON CONFLICT(id) DO UPDATE SET
                        device_mac = excluded.device_mac,
                        device_name = excluded.device_name,
                        ended_at = MAX(sessions.ended_at, excluded.ended_at),
                        status = 'active',
                        firmware = COALESCE(excluded.firmware, sessions.firmware),
                        scene_mode = COALESCE(excluded.scene_mode, sessions.scene_mode);
                    """)
                    defer { sqlite3_finalize(insertSession) }
                    bindText(insertSession, 1, id)
                    bindText(insertSession, 2, deviceMac)
                    bindOptionalText(insertSession, 3, deviceName)
                    sqlite3_bind_double(insertSession, 4, startTs)
                    sqlite3_bind_double(insertSession, 5, startTs)
                    bindOptionalText(insertSession, 6, firmware)
                    bindOptionalInt(insertSession, 7, sceneMode)
                    guard sqlite3_step(insertSession) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }
                    try upsertPorts(sessionID: id, ports: ports)
                }
            } catch {}
        }
    }

    func reopenSession(id: String, completion: @escaping (Result<[CaptureResult], Error>) -> Void) {
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                try inTransaction {
                    let stmt = try prepareStatement("""
                    UPDATE sessions SET status = 'active', is_resumed = 1 WHERE id = ?;
                    """)
                    defer { sqlite3_finalize(stmt) }
                    bindText(stmt, 1, id)
                    guard sqlite3_step(stmt) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }
                }
                let records = try readGroupSync(id)
                DispatchQueue.main.async { completion(.success(records)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func appendSessionBatch(
        id: String,
        endedAt: Date,
        sceneMode: Int?,
        firmware: String?,
        groupPeakPower: Double?,
        groupEffectiveSeconds: Double?,
        ports: [SessionPortSnapshot],
        samples: [SessionSampleRow]
    ) {
        let endTs = endedAt.timeIntervalSince1970
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                try inTransaction {
                    let update = try prepareStatement("""
                    UPDATE sessions
                    SET ended_at = MAX(ended_at, ?),
                        scene_mode = COALESCE(?, scene_mode),
                        firmware = COALESCE(?, firmware),
                        group_peak_power = ?,
                        group_effective_seconds = ?
                    WHERE id = ?;
                    """)
                    defer { sqlite3_finalize(update) }
                    sqlite3_bind_double(update, 1, endTs)
                    bindOptionalInt(update, 2, sceneMode)
                    bindOptionalText(update, 3, firmware)
                    bindOptionalDouble(update, 4, groupPeakPower)
                    bindOptionalDouble(update, 5, groupEffectiveSeconds)
                    bindText(update, 6, id)
                    guard sqlite3_step(update) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }

                    try upsertPorts(sessionID: id, ports: ports)
                    if !samples.isEmpty {
                        try insertSamples(sessionID: id, samples: samples)
                    }
                }
            } catch {}
        }
    }

    func archiveSession(
        id: String,
        endedAt: Date,
        reason: CaptureEndReason,
        groupPeakPower: Double?,
        groupEffectiveSeconds: Double?,
        ports: [SessionPortSnapshot],
        samples: [SessionSampleRow],
        dropIfEmpty: Bool,
        completion: @escaping (Result<[CaptureArchiveSummary], Error>) -> Void
    ) {
        let endTs = endedAt.timeIntervalSince1970
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                var dropped = false
                try inTransaction {
                    if !samples.isEmpty {
                        try insertSamples(sessionID: id, samples: samples)
                    }
                    try upsertPorts(sessionID: id, ports: ports)

                    let infoStmt = try prepareStatement("SELECT started_at FROM sessions WHERE id = ?;")
                    defer { sqlite3_finalize(infoStmt) }
                    bindText(infoStmt, 1, id)
                    guard sqlite3_step(infoStmt) == SQLITE_ROW else {
                        dropped = true
                        return
                    }
                    let startTs = sqlite3_column_double(infoStmt, 0)
                    let totalWh = ports.reduce(0.0) { $0 + $1.energyWh }
                    let span = max(0, endTs - startTs)

                    if dropIfEmpty && span < 30 && totalWh < 0.001 {
                        let del = try prepareStatement("DELETE FROM sessions WHERE id = ?;")
                        defer { sqlite3_finalize(del) }
                        bindText(del, 1, id)
                        guard sqlite3_step(del) == SQLITE_DONE else {
                            throw TelemetryStoreError.sqlite(lastSQLiteError())
                        }
                        dropped = true
                    } else {
                        let upd = try prepareStatement("""
                        UPDATE sessions
                        SET ended_at = MAX(ended_at, ?),
                            status = 'archived',
                            reason = ?,
                            group_peak_power = ?,
                            group_effective_seconds = ?
                        WHERE id = ?;
                        """)
                        defer { sqlite3_finalize(upd) }
                        sqlite3_bind_double(upd, 1, endTs)
                        bindText(upd, 2, reason.rawValue)
                        bindOptionalDouble(upd, 3, groupPeakPower)
                        bindOptionalDouble(upd, 4, groupEffectiveSeconds)
                        bindText(upd, 5, id)
                        guard sqlite3_step(upd) == SQLITE_DONE else {
                            throw TelemetryStoreError.sqlite(lastSQLiteError())
                        }
                    }
                }
                if dropped {
                    DispatchQueue.main.async { completion(.success([])) }
                } else {
                    let summaries = try readSummariesSync(sessionID: id)
                    DispatchQueue.main.async { completion(.success(summaries)) }
                }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    // MARK: - 历史记录查询与管理

    func loadSummaries(completion: @escaping (Result<[CaptureArchiveSummary], Error>) -> Void) {
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                let list = try readSummariesSync(sessionID: nil)
                DispatchQueue.main.async { completion(.success(list)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func loadGroup(_ id: String, completion: @escaping (Result<[CaptureResult], Error>) -> Void) {
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                let records = try readGroupSync(id)
                DispatchQueue.main.async { completion(.success(records)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func renameSession(id: String, customTitle: String?, completion: @escaping (Result<Void, Error>) -> Void) {
        let trimmed = customTitle?.trimmingCharacters(in: .whitespacesAndNewlines)
        let normalized = (trimmed?.isEmpty == true) ? nil : trimmed
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                try inTransaction {
                    let stmt = try prepareStatement("UPDATE sessions SET custom_title = ? WHERE id = ?;")
                    defer { sqlite3_finalize(stmt) }
                    bindOptionalText(stmt, 1, normalized)
                    bindText(stmt, 2, id)
                    guard sqlite3_step(stmt) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }
                }
                DispatchQueue.main.async { completion(.success(())) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func mergeSessions(newerID: String, olderID: String, completion: @escaping (Result<String, Error>) -> Void) {
        guard newerID != olderID else {
            DispatchQueue.main.async { completion(.success(olderID)) }
            return
        }
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                try inTransaction {
                    let query = try prepareStatement("""
                    SELECT seq, id, device_mac, device_name, started_at, ended_at, firmware, scene_mode, custom_title
                    FROM sessions WHERE id IN (?, ?);
                    """)
                    defer { sqlite3_finalize(query) }
                    bindText(query, 1, olderID)
                    bindText(query, 2, newerID)

                    struct Meta {
                        let seq: Int64
                        let id: String
                        let startedAt: Double
                        let endedAt: Double
                        let sceneMode: Int?
                        let customTitle: String?
                    }
                    var metas: [String: Meta] = [:]
                    while sqlite3_step(query) == SQLITE_ROW {
                        let sid = colString(query, 1)
                        metas[sid] = Meta(
                            seq: sqlite3_column_int64(query, 0),
                            id: sid,
                            startedAt: sqlite3_column_double(query, 4),
                            endedAt: sqlite3_column_double(query, 5),
                            sceneMode: colOptionalInt(query, 7),
                            customTitle: colOptionalString(query, 8)
                        )
                    }
                    guard let olderMeta = metas[olderID], let newerMeta = metas[newerID] else {
                        throw TelemetryStoreError.notFound
                    }

                    // 标记新段在每个端口的首个样本为 max_interval = 0，保持两次采样之间真实断点，绝不跨段积分。
                    for port in 1...4 {
                        let firstSample = try prepareStatement("""
                        SELECT ts FROM session_samples
                        WHERE session_seq = ? AND port_index = ?
                        ORDER BY ts ASC LIMIT 1;
                        """)
                        defer { sqlite3_finalize(firstSample) }
                        sqlite3_bind_int64(firstSample, 1, newerMeta.seq)
                        sqlite3_bind_int(firstSample, 2, Int32(port))
                        if sqlite3_step(firstSample) == SQLITE_ROW {
                            let firstTs = sqlite3_column_double(firstSample, 0)
                            let markGap = try prepareStatement("""
                            UPDATE session_samples SET max_interval = 0
                            WHERE session_seq = ? AND port_index = ? AND ts = ?;
                            """)
                            defer { sqlite3_finalize(markGap) }
                            sqlite3_bind_int64(markGap, 1, newerMeta.seq)
                            sqlite3_bind_int(markGap, 2, Int32(port))
                            sqlite3_bind_double(markGap, 3, firstTs)
                            guard sqlite3_step(markGap) == SQLITE_DONE else {
                                throw TelemetryStoreError.sqlite(lastSQLiteError())
                            }
                        }
                    }

                    let moveSamples = try prepareStatement("""
                    INSERT OR IGNORE INTO session_samples
                    (session_seq, port_index, ts, voltage, current, power, live, state, shared_passenger, max_interval)
                    SELECT ?, port_index, ts, voltage, current, power, live, state, shared_passenger, max_interval
                    FROM session_samples
                    WHERE session_seq = ?;
                    """)
                    defer { sqlite3_finalize(moveSamples) }
                    sqlite3_bind_int64(moveSamples, 1, olderMeta.seq)
                    sqlite3_bind_int64(moveSamples, 2, newerMeta.seq)
                    guard sqlite3_step(moveSamples) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }

                    let mergedStartTs = min(olderMeta.startedAt, newerMeta.startedAt)
                    let mergedEndTs = max(olderMeta.endedAt, newerMeta.endedAt)
                    let mergedStart = Date(timeIntervalSince1970: mergedStartTs)
                    let samplesByPort = try loadSamplesSync(sessionSeq: olderMeta.seq, startedAt: mergedStart)
                    let existingPorts = try loadPortsSync(sessionID: olderID)
                    let newerPorts = try loadPortsSync(sessionID: newerID)

                    var rebuiltSnapshots: [SessionPortSnapshot] = []
                    var totalEffective = 0.0
                    var groupPeak: Double?
                    for port in 1...4 {
                        let portSamples = samplesByPort[port - 1]
                        let acc = CaptureAccumulator.rebuild(startedAt: mergedStart, samples: portSamples)
                        totalEffective = max(totalEffective, acc.effectiveSeconds)
                        if acc.peakPower > 0 { groupPeak = max(groupPeak ?? acc.peakPower, acc.peakPower) }
                        let oldP = existingPorts.first { $0.portIndex == port }
                        let newP = newerPorts.first { $0.portIndex == port }
                        rebuiltSnapshots.append(SessionPortSnapshot(
                            portIndex: port,
                            portName: oldP?.portName ?? PortData.portName(port),
                            energyWh: acc.outputEnergyWh,
                            sampleCount: acc.sampleCount,
                            peakPower: acc.peakPower,
                            cableLabel: oldP?.cableLabel ?? newP?.cableLabel,
                            protocolLabel: oldP?.protocolLabel ?? newP?.protocolLabel
                        ))
                    }
                    try upsertPorts(sessionID: olderID, ports: rebuiltSnapshots)

                    let mergedTitle = olderMeta.customTitle ?? newerMeta.customTitle
                    let updateOlder = try prepareStatement("""
                    UPDATE sessions
                    SET started_at = ?,
                        ended_at = ?,
                        scene_mode = COALESCE(scene_mode, ?),
                        custom_title = ?,
                        is_resumed = 1,
                        group_peak_power = COALESCE(?, group_peak_power),
                        group_effective_seconds = MAX(COALESCE(group_effective_seconds, 0), ?)
                    WHERE id = ?;
                    """)
                    defer { sqlite3_finalize(updateOlder) }
                    sqlite3_bind_double(updateOlder, 1, mergedStartTs)
                    sqlite3_bind_double(updateOlder, 2, mergedEndTs)
                    bindOptionalInt(updateOlder, 3, newerMeta.sceneMode)
                    bindOptionalText(updateOlder, 4, mergedTitle)
                    bindOptionalDouble(updateOlder, 5, groupPeak)
                    sqlite3_bind_double(updateOlder, 6, totalEffective)
                    bindText(updateOlder, 7, olderID)
                    guard sqlite3_step(updateOlder) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }

                    let delNewer = try prepareStatement("DELETE FROM sessions WHERE id = ?;")
                    defer { sqlite3_finalize(delNewer) }
                    bindText(delNewer, 1, newerID)
                    guard sqlite3_step(delNewer) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }
                }
                try? execute("PRAGMA incremental_vacuum(100);")
                DispatchQueue.main.async { completion(.success(olderID)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func deleteSessions(ids: [String], completion: @escaping (Result<Set<String>, Error>) -> Void) {
        let unique = Array(Set(ids))
        guard !unique.isEmpty else {
            DispatchQueue.main.async { completion(.success([])) }
            return
        }
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                var deletedRows = 0
                try inTransaction {
                    let del = try prepareStatement("DELETE FROM sessions WHERE id = ?;")
                    defer { sqlite3_finalize(del) }
                    for id in unique {
                        sqlite3_reset(del)
                        sqlite3_clear_bindings(del)
                        bindText(del, 1, id)
                        guard sqlite3_step(del) == SQLITE_DONE else {
                            throw TelemetryStoreError.sqlite(lastSQLiteError())
                        }
                        deletedRows += Int(sqlite3_changes(db))
                    }
                }
                if deletedRows > 0 {
                    try? execute("PRAGMA incremental_vacuum(200);")
                    try? execute("PRAGMA wal_checkpoint(TRUNCATE);")
                }
                let deletedPortIDs = Set(unique.flatMap { sid in (1...4).map { "\(sid)-\($0)" } })
                DispatchQueue.main.async { completion(.success(deletedPortIDs)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func pruneArchivedSessions(olderThanDays days: Int, completion: @escaping (Result<Int, Error>) -> Void) {
        guard days > 0 else {
            DispatchQueue.main.async { completion(.success(0)) }
            return
        }
        let cutoff = Date().timeIntervalSince1970 - Double(days) * 86_400.0
        queue.async { [self] in
            do {
                try prepareIfNeeded()
                var deleted = 0
                try inTransaction {
                    let del = try prepareStatement("DELETE FROM sessions WHERE status = 'archived' AND ended_at < ?;")
                    defer { sqlite3_finalize(del) }
                    sqlite3_bind_double(del, 1, cutoff)
                    guard sqlite3_step(del) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }
                    deleted = Int(sqlite3_changes(db))
                }
                if deleted > 0 {
                    try? execute("PRAGMA incremental_vacuum(200);")
                    try? execute("PRAGMA wal_checkpoint(TRUNCATE);")
                }
                DispatchQueue.main.async { completion(.success(deleted)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
    }

    func flush() {
        queue.sync { [self] in
            guard prepared, db != nil else { return }
            try? flushLiveBufferSync()
            try? execute("PRAGMA incremental_vacuum(100);")
            try? execute("PRAGMA wal_checkpoint(TRUNCATE);")
        }
    }

    // MARK: - SQLite 初始化与历史迁移

    private func prepareIfNeeded() throws {
        if prepared, db != nil { return }
        let directory = databaseURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true,
                                                attributes: [.posixPermissions: 0o700])
        var handle: OpaquePointer?
        if sqlite3_open_v2(databaseURL.path, &handle, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE | SQLITE_OPEN_FULLMUTEX, nil) != SQLITE_OK {
            let msg = handle.map { String(cString: sqlite3_errmsg($0)) } ?? "无法打开数据库"
            if let handle { sqlite3_close(handle) }
            throw TelemetryStoreError.sqlite(msg)
        }
        db = handle
        try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: databaseURL.path)

        try execute("""
        PRAGMA journal_mode=WAL;
        PRAGMA synchronous=NORMAL;
        PRAGMA foreign_keys=ON;

        CREATE TABLE IF NOT EXISTS meta (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );
        """)

        let hasSessionsTable = try tableExists("sessions")
        if !hasSessionsTable {
            try execute("PRAGMA auto_vacuum=INCREMENTAL;")
            try createV2TablesAndIndexes()
            try inTransaction {
                let mark = try prepareStatement("INSERT OR REPLACE INTO meta(key, value) VALUES ('schema_version', '2');")
                defer { sqlite3_finalize(mark) }
                guard sqlite3_step(mark) == SQLITE_DONE else {
                    throw TelemetryStoreError.sqlite(lastSQLiteError())
                }
            }
        } else {
            let version = try metaValue(forKey: "schema_version")
            if version != "2" {
                let hasSeqColumn = try tableHasColumn("sessions", column: "seq")
                if !hasSeqColumn {
                    try migrateV1ToV2()
                } else {
                    try ensureIncrementalAutoVacuum()
                    try repairDanglingV2ForeignKeysIfNeeded()
                    try inTransaction {
                        let mark = try prepareStatement("INSERT OR REPLACE INTO meta(key, value) VALUES ('schema_version', '2');")
                        defer { sqlite3_finalize(mark) }
                        guard sqlite3_step(mark) == SQLITE_DONE else {
                            throw TelemetryStoreError.sqlite(lastSQLiteError())
                        }
                    }
                }
            } else {
                try repairDanglingV2ForeignKeysIfNeeded()
            }
        }

        try prepareCachedStatements()
        try migrateLegacyArchivesIfNeeded()
        prepared = true
    }

    private func createV2TablesAndIndexes() throws {
        try createV2Schema(suffix: "")
        try execute("""
        CREATE INDEX IF NOT EXISTS idx_sessions_device_status ON sessions(device_mac, status, ended_at DESC);
        CREATE INDEX IF NOT EXISTS idx_sessions_started ON sessions(started_at DESC);
        """)
    }

    private func createV2Schema(suffix: String) throws {
        try execute("""
        CREATE TABLE IF NOT EXISTS live_samples\(suffix) (
            device_mac TEXT NOT NULL,
            ts REAL NOT NULL,
            port_index INTEGER NOT NULL,
            voltage REAL NOT NULL,
            current REAL NOT NULL,
            power REAL NOT NULL,
            live INTEGER NOT NULL,
            state INTEGER,
            shared_owner INTEGER,
            shared_passenger INTEGER NOT NULL DEFAULT 0,
            max_interval REAL,
            PRIMARY KEY (device_mac, ts, port_index)
        ) WITHOUT ROWID;

        CREATE TABLE IF NOT EXISTS sessions\(suffix) (
            seq INTEGER PRIMARY KEY AUTOINCREMENT,
            id TEXT NOT NULL UNIQUE,
            device_mac TEXT,
            device_name TEXT,
            started_at REAL NOT NULL,
            ended_at REAL NOT NULL,
            status TEXT NOT NULL,
            reason TEXT NOT NULL,
            firmware TEXT,
            scene_mode INTEGER,
            custom_title TEXT,
            is_resumed INTEGER NOT NULL DEFAULT 0,
            group_peak_power REAL,
            group_effective_seconds REAL
        );

        CREATE TABLE IF NOT EXISTS session_ports\(suffix) (
            session_id TEXT NOT NULL REFERENCES sessions\(suffix)(id) ON DELETE CASCADE,
            port_index INTEGER NOT NULL,
            port_name TEXT NOT NULL,
            energy_wh REAL NOT NULL DEFAULT 0,
            sample_count INTEGER NOT NULL DEFAULT 0,
            peak_power REAL NOT NULL DEFAULT 0,
            cable_label TEXT,
            protocol_label TEXT,
            PRIMARY KEY (session_id, port_index)
        ) WITHOUT ROWID;

        CREATE TABLE IF NOT EXISTS session_samples\(suffix) (
            session_seq INTEGER NOT NULL REFERENCES sessions\(suffix)(seq) ON DELETE CASCADE,
            port_index INTEGER NOT NULL,
            ts REAL NOT NULL,
            voltage REAL NOT NULL,
            current REAL NOT NULL,
            power REAL NOT NULL,
            live INTEGER NOT NULL,
            state INTEGER,
            shared_passenger INTEGER NOT NULL DEFAULT 0,
            max_interval REAL,
            PRIMARY KEY (session_seq, port_index, ts)
        ) WITHOUT ROWID;
        """)
    }

    private func migrateV1ToV2() throws {
        finalizeCachedStatements()
        try execute("PRAGMA foreign_keys=OFF;")
        defer { try? execute("PRAGMA foreign_keys=ON;") }

        try inTransaction {
            try execute("""
            DROP INDEX IF EXISTS idx_sessions_device_status;
            DROP INDEX IF EXISTS idx_sessions_started;
            DROP INDEX IF EXISTS idx_session_samples_lookup;
            DROP INDEX IF EXISTS idx_live_samples_device_ts;

            ALTER TABLE session_samples RENAME TO session_samples_v1;
            ALTER TABLE live_samples RENAME TO live_samples_v1;
            ALTER TABLE session_ports RENAME TO session_ports_v1;
            ALTER TABLE sessions RENAME TO sessions_v1;
            """)

            try createV2TablesAndIndexes()

            try execute("""
            INSERT INTO sessions
            (id, device_mac, device_name, started_at, ended_at, status, reason, firmware, scene_mode, custom_title, is_resumed, group_peak_power, group_effective_seconds)
            SELECT id, device_mac, device_name, started_at, ended_at, status, reason, firmware, scene_mode, custom_title, is_resumed, group_peak_power, group_effective_seconds
            FROM sessions_v1
            ORDER BY started_at ASC;

            INSERT OR IGNORE INTO session_ports
            (session_id, port_index, port_name, energy_wh, sample_count, peak_power, cable_label, protocol_label)
            SELECT session_id, port_index, port_name, energy_wh, sample_count, peak_power, cable_label, protocol_label
            FROM session_ports_v1;
            """)

            var seqByID: [String: Int64] = [:]
            let mapStmt = try prepareStatement("SELECT id, seq FROM sessions;")
            defer { sqlite3_finalize(mapStmt) }
            while sqlite3_step(mapStmt) == SQLITE_ROW {
                seqByID[colString(mapStmt, 0)] = sqlite3_column_int64(mapStmt, 1)
            }

            let readOldSamples = try prepareStatement("""
            SELECT session_id, port_index, ts, voltage, current, power, live, state, shared_passenger, max_interval
            FROM session_samples_v1
            ORDER BY session_id ASC, port_index ASC, ts ASC, id ASC;
            """)
            defer { sqlite3_finalize(readOldSamples) }

            let insertNewSample = try prepareStatement("""
            INSERT OR REPLACE INTO session_samples
            (session_seq, port_index, ts, voltage, current, power, live, state, shared_passenger, max_interval)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
            """)
            defer { sqlite3_finalize(insertNewSample) }

            var compactor = SessionSampleIdleCompactor()
            var currentSessionID: String?
            var currentPortIndex: Int?
            var compactedBatch: [SessionSampleRow] = []
            compactedBatch.reserveCapacity(512)

            func writeCompactedBatch(seq: Int64) throws {
                compactor.flush(into: &compactedBatch)
                for s in compactedBatch {
                    sqlite3_reset(insertNewSample)
                    sqlite3_clear_bindings(insertNewSample)
                    sqlite3_bind_int64(insertNewSample, 1, seq)
                    sqlite3_bind_int(insertNewSample, 2, Int32(s.portIndex))
                    sqlite3_bind_double(insertNewSample, 3, s.ts)
                    sqlite3_bind_double(insertNewSample, 4, s.voltage)
                    sqlite3_bind_double(insertNewSample, 5, s.current)
                    sqlite3_bind_double(insertNewSample, 6, s.power)
                    sqlite3_bind_int(insertNewSample, 7, s.live ? 1 : 0)
                    bindOptionalInt(insertNewSample, 8, s.state.map(Int.init))
                    sqlite3_bind_int(insertNewSample, 9, s.sharedPassenger ? 1 : 0)
                    bindOptionalDouble(insertNewSample, 10, s.maximumInterval)
                    guard sqlite3_step(insertNewSample) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }
                }
                compactedBatch.removeAll(keepingCapacity: true)
            }

            while sqlite3_step(readOldSamples) == SQLITE_ROW {
                let sid = colString(readOldSamples, 0)
                let portIndex = Int(sqlite3_column_int(readOldSamples, 1))
                if sid != currentSessionID || portIndex != currentPortIndex {
                    if let prevID = currentSessionID, let prevSeq = seqByID[prevID] {
                        try writeCompactedBatch(seq: prevSeq)
                    } else {
                        compactedBatch.removeAll(keepingCapacity: true)
                    }
                    compactor.reset()
                    currentSessionID = sid
                    currentPortIndex = portIndex
                }
                guard seqByID[sid] != nil, (1...4).contains(portIndex) else { continue }
                let row = SessionSampleRow(
                    portIndex: portIndex,
                    ts: sqlite3_column_double(readOldSamples, 2),
                    voltage: sqlite3_column_double(readOldSamples, 3),
                    current: sqlite3_column_double(readOldSamples, 4),
                    power: sqlite3_column_double(readOldSamples, 5),
                    live: sqlite3_column_int(readOldSamples, 6) != 0,
                    state: colOptionalInt(readOldSamples, 7).map { UInt8(clamping: $0) },
                    sharedPassenger: sqlite3_column_int(readOldSamples, 8) != 0,
                    maximumInterval: colOptionalDouble(readOldSamples, 9)
                )
                compactor.push(row, into: &compactedBatch)
            }
            if let prevID = currentSessionID, let prevSeq = seqByID[prevID] {
                try writeCompactedBatch(seq: prevSeq)
            }

            let liveCutoff = Date().timeIntervalSince1970 - 2100
            let copyLive = try prepareStatement("""
            INSERT OR REPLACE INTO live_samples
            (device_mac, ts, port_index, voltage, current, power, live, state, shared_owner, shared_passenger, max_interval)
            SELECT device_mac, ts, port_index, voltage, current, power, live, state, shared_owner, shared_passenger, max_interval
            FROM live_samples_v1
            WHERE ts >= ?;
            """)
            defer { sqlite3_finalize(copyLive) }
            sqlite3_bind_double(copyLive, 1, liveCutoff)
            guard sqlite3_step(copyLive) == SQLITE_DONE else {
                throw TelemetryStoreError.sqlite(lastSQLiteError())
            }

            try execute("""
            DROP TABLE IF EXISTS session_samples_v1;
            DROP TABLE IF EXISTS live_samples_v1;
            DROP TABLE IF EXISTS session_ports_v1;
            DROP TABLE IF EXISTS sessions_v1;

            INSERT OR REPLACE INTO meta(key, value) VALUES ('schema_version', '2');
            """)
        }

        try execute("PRAGMA foreign_keys=ON;")
        try execute("PRAGMA auto_vacuum=INCREMENTAL;")
        try execute("VACUUM;")
        try execute("PRAGMA wal_checkpoint(TRUNCATE);")
    }

    private func repairDanglingV2ForeignKeysIfNeeded() throws {
        let needsRepair: Bool = try {
            let check = try prepareStatement("""
            SELECT 1 FROM sqlite_master
            WHERE type = 'table' AND sql LIKE '%sessions_v2%'
            LIMIT 1;
            """)
            defer { sqlite3_finalize(check) }
            return sqlite3_step(check) == SQLITE_ROW
        }()
        guard needsRepair else { return }

        finalizeCachedStatements()
        try execute("PRAGMA foreign_keys=OFF;")
        defer { try? execute("PRAGMA foreign_keys=ON;") }

        try inTransaction {
            try execute("""
            CREATE TEMP TABLE _repair_ports AS SELECT * FROM session_ports;
            CREATE TEMP TABLE _repair_samples AS SELECT * FROM session_samples;
            DROP TABLE session_samples;
            DROP TABLE session_ports;
            """)

            try createV2Schema(suffix: "")

            try execute("""
            INSERT OR IGNORE INTO session_ports
            (session_id, port_index, port_name, energy_wh, sample_count, peak_power, cable_label, protocol_label)
            SELECT session_id, port_index, port_name, energy_wh, sample_count, peak_power, cable_label, protocol_label
            FROM _repair_ports
            WHERE session_id IN (SELECT id FROM sessions);

            INSERT OR IGNORE INTO session_samples
            (session_seq, port_index, ts, voltage, current, power, live, state, shared_passenger, max_interval)
            SELECT session_seq, port_index, ts, voltage, current, power, live, state, shared_passenger, max_interval
            FROM _repair_samples
            WHERE session_seq IN (SELECT seq FROM sessions);

            DROP TABLE _repair_samples;
            DROP TABLE _repair_ports;
            """)
        }

        try execute("PRAGMA foreign_keys=ON;")
        try execute("PRAGMA incremental_vacuum(200);")
        try execute("PRAGMA wal_checkpoint(TRUNCATE);")
    }

    private func ensureIncrementalAutoVacuum() throws {
        let isIncremental: Bool = try {
            let stmt = try prepareStatement("PRAGMA auto_vacuum;")
            defer { sqlite3_finalize(stmt) }
            return sqlite3_step(stmt) == SQLITE_ROW && sqlite3_column_int(stmt, 0) == 2
        }()
        guard !isIncremental else { return }
        finalizeCachedStatements()
        try execute("PRAGMA auto_vacuum=INCREMENTAL;")
        try execute("VACUUM;")
        try execute("PRAGMA wal_checkpoint(TRUNCATE);")
    }

    private func tableExists(_ name: String) throws -> Bool {
        let stmt = try prepareStatement("SELECT 1 FROM sqlite_master WHERE type='table' AND name=? LIMIT 1;")
        defer { sqlite3_finalize(stmt) }
        bindText(stmt, 1, name)
        return sqlite3_step(stmt) == SQLITE_ROW
    }

    private func tableHasColumn(_ table: String, column: String) throws -> Bool {
        let stmt = try prepareStatement("PRAGMA table_info(\(table));")
        defer { sqlite3_finalize(stmt) }
        while sqlite3_step(stmt) == SQLITE_ROW {
            if colString(stmt, 1) == column { return true }
        }
        return false
    }

    private func metaValue(forKey key: String) throws -> String? {
        let stmt = try prepareStatement("SELECT value FROM meta WHERE key=? LIMIT 1;")
        defer { sqlite3_finalize(stmt) }
        bindText(stmt, 1, key)
        guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }
        return colString(stmt, 0)
    }

    private func prepareCachedStatements() throws {
        finalizeCachedStatements()
        stmtInsertLiveSample = try prepareStatement("""
        INSERT OR REPLACE INTO live_samples
        (device_mac, ts, port_index, voltage, current, power, live, state, shared_owner, shared_passenger, max_interval)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
        """)
        stmtInsertSessionSample = try prepareStatement("""
        INSERT OR REPLACE INTO session_samples
        (session_seq, port_index, ts, voltage, current, power, live, state, shared_passenger, max_interval)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?);
        """)
        stmtUpsertSessionPort = try prepareStatement("""
        INSERT OR REPLACE INTO session_ports
        (session_id, port_index, port_name, energy_wh, sample_count, peak_power, cable_label, protocol_label)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?);
        """)
        stmtSessionSeqByID = try prepareStatement("SELECT seq FROM sessions WHERE id = ? LIMIT 1;")
    }

    private func finalizeCachedStatements() {
        if let s = stmtInsertLiveSample { sqlite3_finalize(s); stmtInsertLiveSample = nil }
        if let s = stmtInsertSessionSample { sqlite3_finalize(s); stmtInsertSessionSample = nil }
        if let s = stmtUpsertSessionPort { sqlite3_finalize(s); stmtUpsertSessionPort = nil }
        if let s = stmtSessionSeqByID { sqlite3_finalize(s); stmtSessionSeqByID = nil }
    }

    private func sessionSeqSync(forID id: String) throws -> Int64? {
        guard let stmt = stmtSessionSeqByID else {
            let fallback = try prepareStatement("SELECT seq FROM sessions WHERE id = ? LIMIT 1;")
            defer { sqlite3_finalize(fallback) }
            bindText(fallback, 1, id)
            guard sqlite3_step(fallback) == SQLITE_ROW else { return nil }
            return sqlite3_column_int64(fallback, 0)
        }
        sqlite3_reset(stmt)
        sqlite3_clear_bindings(stmt)
        bindText(stmt, 1, id)
        defer { sqlite3_reset(stmt) }
        guard sqlite3_step(stmt) == SQLITE_ROW else { return nil }
        return sqlite3_column_int64(stmt, 0)
    }

    private func migrateLegacyArchivesIfNeeded() throws {
        let check = try prepareStatement("SELECT value FROM meta WHERE key = 'legacy_migrated';")
        defer { sqlite3_finalize(check) }
        if sqlite3_step(check) == SQLITE_ROW, colString(check, 0) == "1" {
            return
        }

        if FileManager.default.fileExists(atPath: legacyDirectory.path),
           let loaded = try? CaptureArchiveReader.read(in: legacyDirectory), !loaded.records.isEmpty {
            let groups = Dictionary(grouping: loaded.records, by: \.archiveGroupID)
            try inTransaction {
                for (groupID, records) in groups {
                    let sorted = records.sorted { $0.portIndex < $1.portIndex }
                    guard let first = sorted.first else { continue }
                    let insSession = try prepareStatement("""
                    INSERT OR IGNORE INTO sessions
                    (id, device_mac, device_name, started_at, ended_at, status, reason, firmware, scene_mode, custom_title, is_resumed, group_peak_power, group_effective_seconds)
                    VALUES (?, ?, ?, ?, ?, 'archived', ?, ?, ?, ?, 0, ?, ?);
                    """)
                    defer { sqlite3_finalize(insSession) }
                    bindText(insSession, 1, groupID)
                    bindOptionalText(insSession, 2, first.deviceAddress)
                    bindOptionalText(insSession, 3, first.deviceName)
                    sqlite3_bind_double(insSession, 4, first.startedAt.timeIntervalSince1970)
                    sqlite3_bind_double(insSession, 5, first.endedAt.timeIntervalSince1970)
                    bindText(insSession, 6, first.reason.rawValue)
                    bindOptionalText(insSession, 7, first.firmware)
                    bindOptionalInt(insSession, 8, first.sceneMode)
                    bindOptionalText(insSession, 9, first.customTitle)
                    bindOptionalDouble(insSession, 10, first.groupPeakPower)
                    bindOptionalDouble(insSession, 11, first.groupEffectiveSeconds)
                    guard sqlite3_step(insSession) == SQLITE_DONE else {
                        throw TelemetryStoreError.sqlite(lastSQLiteError())
                    }

                    guard sqlite3_changes(db) > 0 else { continue }

                    let portSnapshots = sorted.map { rec in
                        SessionPortSnapshot(
                            portIndex: rec.portIndex,
                            portName: rec.portName,
                            energyWh: rec.stats.energyWh,
                            sampleCount: rec.stats.sampleCount,
                            peakPower: rec.stats.peakPower,
                            cableLabel: rec.cableLabel,
                            protocolLabel: rec.protocolLabel
                        )
                    }
                    try upsertPorts(sessionID: groupID, ports: portSnapshots)

                    var sampleRows: [SessionSampleRow] = []
                    for rec in sorted {
                        let base = rec.startedAt.timeIntervalSince1970
                        var compactor = SessionSampleIdleCompactor()
                        for sample in rec.stats.samples {
                            compactor.push(SessionSampleRow(
                                portIndex: rec.portIndex,
                                ts: base + sample.t,
                                voltage: sample.voltage,
                                current: sample.current,
                                power: sample.power,
                                live: sample.live,
                                state: sample.state,
                                sharedPassenger: sample.sharedPassenger == true,
                                maximumInterval: sample.maximumInterval
                            ), into: &sampleRows)
                        }
                        compactor.flush(into: &sampleRows)
                    }
                    if !sampleRows.isEmpty {
                        try insertSamples(sessionID: groupID, samples: sampleRows)
                    }
                }
            }
        }

        try inTransaction {
            let mark = try prepareStatement("INSERT OR REPLACE INTO meta(key, value) VALUES ('legacy_migrated', '1');")
            defer { sqlite3_finalize(mark) }
            guard sqlite3_step(mark) == SQLITE_DONE else {
                throw TelemetryStoreError.sqlite(lastSQLiteError())
            }
        }
    }

    // MARK: - 内部读写工具

    private func upsertPorts(sessionID: String, ports: [SessionPortSnapshot]) throws {
        guard let stmt = stmtUpsertSessionPort else { throw TelemetryStoreError.sqlite("端口写入语句未就绪") }
        for port in ports {
            sqlite3_reset(stmt)
            sqlite3_clear_bindings(stmt)
            bindText(stmt, 1, sessionID)
            sqlite3_bind_int(stmt, 2, Int32(port.portIndex))
            bindText(stmt, 3, port.portName)
            sqlite3_bind_double(stmt, 4, port.energyWh)
            sqlite3_bind_int(stmt, 5, Int32(port.sampleCount))
            sqlite3_bind_double(stmt, 6, port.peakPower)
            bindOptionalText(stmt, 7, port.cableLabel)
            bindOptionalText(stmt, 8, port.protocolLabel)
            guard sqlite3_step(stmt) == SQLITE_DONE else {
                throw TelemetryStoreError.sqlite(lastSQLiteError())
            }
        }
    }

    private func insertSamples(sessionID: String, samples: [SessionSampleRow]) throws {
        guard !samples.isEmpty, let seq = try sessionSeqSync(forID: sessionID) else { return }
        guard let stmt = stmtInsertSessionSample else { throw TelemetryStoreError.sqlite("样本写入语句未就绪") }
        for s in samples {
            sqlite3_reset(stmt)
            sqlite3_clear_bindings(stmt)
            sqlite3_bind_int64(stmt, 1, seq)
            sqlite3_bind_int(stmt, 2, Int32(s.portIndex))
            sqlite3_bind_double(stmt, 3, s.ts)
            sqlite3_bind_double(stmt, 4, s.voltage)
            sqlite3_bind_double(stmt, 5, s.current)
            sqlite3_bind_double(stmt, 6, s.power)
            sqlite3_bind_int(stmt, 7, s.live ? 1 : 0)
            bindOptionalInt(stmt, 8, s.state.map(Int.init))
            sqlite3_bind_int(stmt, 9, s.sharedPassenger ? 1 : 0)
            bindOptionalDouble(stmt, 10, s.maximumInterval)
            guard sqlite3_step(stmt) == SQLITE_DONE else {
                throw TelemetryStoreError.sqlite(lastSQLiteError())
            }
        }
    }

    private func readSummariesSync(sessionID: String?) throws -> [CaptureArchiveSummary] {
        let filterClause = sessionID != nil ? "WHERE s.id = ?" : "WHERE s.status = 'archived'"
        let sql = """
        SELECT s.id, s.device_mac, s.device_name, s.started_at, s.ended_at, s.reason, s.scene_mode,
               s.custom_title, s.is_resumed,
               sp.port_index, sp.port_name, sp.energy_wh, sp.sample_count, sp.peak_power, sp.cable_label
        FROM sessions s
        JOIN session_ports sp ON sp.session_id = s.id
        \(filterClause)
        ORDER BY s.started_at DESC, sp.port_index ASC;
        """
        let stmt = try prepareStatement(sql)
        defer { sqlite3_finalize(stmt) }
        if let sessionID {
            bindText(stmt, 1, sessionID)
        }
        var results: [CaptureArchiveSummary] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            let sid = colString(stmt, 0)
            let reasonRaw = colString(stmt, 5)
            results.append(CaptureArchiveSummary(
                sessionID: sid,
                portIndex: Int(sqlite3_column_int(stmt, 9)),
                portName: colString(stmt, 10),
                startedAt: Date(timeIntervalSince1970: sqlite3_column_double(stmt, 3)),
                endedAt: Date(timeIntervalSince1970: sqlite3_column_double(stmt, 4)),
                energyWh: sqlite3_column_double(stmt, 11),
                sampleCount: Int(sqlite3_column_int(stmt, 12)),
                reason: CaptureEndReason(rawValue: reasonRaw),
                deviceAddress: colOptionalString(stmt, 1),
                deviceName: colOptionalString(stmt, 2),
                sceneMode: colOptionalInt(stmt, 6),
                cableLabel: colOptionalString(stmt, 14),
                customTitle: colOptionalString(stmt, 7),
                peakPower: colOptionalDouble(stmt, 13),
                isResumed: sqlite3_column_int(stmt, 8) != 0
            ))
        }
        return results
    }

    private func loadPortsSync(sessionID: String) throws -> [SessionPortSnapshot] {
        let stmt = try prepareStatement("""
        SELECT port_index, port_name, energy_wh, sample_count, peak_power, cable_label, protocol_label
        FROM session_ports
        WHERE session_id = ?
        ORDER BY port_index ASC;
        """)
        defer { sqlite3_finalize(stmt) }
        bindText(stmt, 1, sessionID)
        var out: [SessionPortSnapshot] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            out.append(SessionPortSnapshot(
                portIndex: Int(sqlite3_column_int(stmt, 0)),
                portName: colString(stmt, 1),
                energyWh: sqlite3_column_double(stmt, 2),
                sampleCount: Int(sqlite3_column_int(stmt, 3)),
                peakPower: sqlite3_column_double(stmt, 4),
                cableLabel: colOptionalString(stmt, 5),
                protocolLabel: colOptionalString(stmt, 6)
            ))
        }
        return out
    }

    private func loadSamplesSync(sessionSeq: Int64, startedAt: Date) throws -> [[CaptureSample]] {
        let baseTs = startedAt.timeIntervalSince1970
        let stmt = try prepareStatement("""
        SELECT port_index, ts, voltage, current, power, live, state, shared_passenger, max_interval
        FROM session_samples
        WHERE session_seq = ?
        ORDER BY port_index ASC, ts ASC;
        """)
        defer { sqlite3_finalize(stmt) }
        sqlite3_bind_int64(stmt, 1, sessionSeq)
        var byPort: [[CaptureSample]] = Array(repeating: [], count: 4)
        while sqlite3_step(stmt) == SQLITE_ROW {
            let portIndex = Int(sqlite3_column_int(stmt, 0))
            guard (1...4).contains(portIndex) else { continue }
            let ts = sqlite3_column_double(stmt, 1)
            let sample = CaptureSample(
                t: max(0, ts - baseTs),
                voltage: sqlite3_column_double(stmt, 2),
                current: sqlite3_column_double(stmt, 3),
                power: sqlite3_column_double(stmt, 4),
                live: sqlite3_column_int(stmt, 5) != 0,
                state: colOptionalInt(stmt, 6).map { UInt8(clamping: $0) },
                sharedPassenger: sqlite3_column_int(stmt, 7) != 0 ? true : nil,
                maximumInterval: colOptionalDouble(stmt, 8)
            )
            byPort[portIndex - 1].append(sample)
        }
        return byPort
    }

    private func readGroupSync(_ id: String) throws -> [CaptureResult] {
        let stmt = try prepareStatement("""
        SELECT seq, device_mac, device_name, started_at, ended_at, reason, firmware, scene_mode,
               custom_title, is_resumed, group_peak_power, group_effective_seconds
        FROM sessions WHERE id = ?;
        """)
        defer { sqlite3_finalize(stmt) }
        bindText(stmt, 1, id)
        guard sqlite3_step(stmt) == SQLITE_ROW else {
            throw TelemetryStoreError.notFound
        }
        let sessionSeq = sqlite3_column_int64(stmt, 0)
        let deviceAddress = colOptionalString(stmt, 1)
        let deviceName = colOptionalString(stmt, 2)
        let startedAt = Date(timeIntervalSince1970: sqlite3_column_double(stmt, 3))
        let endedAt = Date(timeIntervalSince1970: sqlite3_column_double(stmt, 4))
        let reason = CaptureEndReason(rawValue: colString(stmt, 5)) ?? .automatic
        let firmware = colOptionalString(stmt, 6)
        let sceneMode = colOptionalInt(stmt, 7)
        let customTitle = colOptionalString(stmt, 8)
        let isResumed = sqlite3_column_int(stmt, 9) != 0
        let groupPeak = colOptionalDouble(stmt, 10)
        let groupEffective = colOptionalDouble(stmt, 11)

        let ports = try loadPortsSync(sessionID: id)
        let samplesByPort = try loadSamplesSync(sessionSeq: sessionSeq, startedAt: startedAt)
        let portIndices = ports.isEmpty ? [1, 2, 3, 4] : ports.map(\.portIndex).sorted()

        return portIndices.map { portIndex in
            let meta = ports.first { $0.portIndex == portIndex }
            let acc = CaptureAccumulator.rebuild(startedAt: startedAt, samples: samplesByPort[portIndex - 1])
            var result = CaptureResult(
                portIndex: portIndex,
                startedAt: startedAt,
                endedAt: endedAt,
                stats: acc,
                reason: reason,
                firmware: firmware
            )
            result.portName = meta?.portName ?? PortData.portName(portIndex)
            result.deviceAddress = deviceAddress
            result.deviceName = deviceName
            result.setMetadata(
                sessionID: id,
                sceneMode: sceneMode,
                cableLabel: meta?.cableLabel,
                protocolLabel: meta?.protocolLabel,
                groupPeakPower: groupPeak,
                groupEffectiveSeconds: groupEffective,
                customTitle: customTitle,
                isResumed: isResumed
            )
            return result
        }
    }

    private func inTransaction(_ body: () throws -> Void) throws {
        try execute("BEGIN IMMEDIATE TRANSACTION;")
        do {
            try body()
            try execute("COMMIT TRANSACTION;")
        } catch {
            try? execute("ROLLBACK TRANSACTION;")
            throw error
        }
    }

    private func execute(_ sql: String) throws {
        guard let db else { throw TelemetryStoreError.sqlite("数据库未打开") }
        var errMsg: UnsafeMutablePointer<CChar>?
        if sqlite3_exec(db, sql, nil, nil, &errMsg) != SQLITE_OK {
            let msg = errMsg.map { String(cString: $0) } ?? lastSQLiteError()
            sqlite3_free(errMsg)
            throw TelemetryStoreError.sqlite(msg)
        }
    }

    private func prepareStatement(_ sql: String) throws -> OpaquePointer? {
        guard let db else { throw TelemetryStoreError.sqlite("数据库未打开") }
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else {
            throw TelemetryStoreError.sqlite(lastSQLiteError())
        }
        return stmt
    }

    private func lastSQLiteError() -> String {
        guard let db else { return "未知 SQLite 错误" }
        return String(cString: sqlite3_errmsg(db))
    }

    private func bindText(_ stmt: OpaquePointer?, _ index: Int32, _ value: String) {
        _ = value.withCString { cStr in
            sqlite3_bind_text(stmt, index, cStr, -1, SQLITE_TRANSIENT)
        }
    }

    private func bindOptionalText(_ stmt: OpaquePointer?, _ index: Int32, _ value: String?) {
        if let value { bindText(stmt, index, value) }
        else { sqlite3_bind_null(stmt, index) }
    }

    private func bindOptionalInt(_ stmt: OpaquePointer?, _ index: Int32, _ value: Int?) {
        if let value { sqlite3_bind_int(stmt, index, Int32(value)) }
        else { sqlite3_bind_null(stmt, index) }
    }

    private func bindOptionalDouble(_ stmt: OpaquePointer?, _ index: Int32, _ value: Double?) {
        if let value { sqlite3_bind_double(stmt, index, value) }
        else { sqlite3_bind_null(stmt, index) }
    }

    private func colString(_ stmt: OpaquePointer?, _ index: Int32) -> String {
        guard let ptr = sqlite3_column_text(stmt, index) else { return "" }
        return String(cString: ptr)
    }

    private func colOptionalString(_ stmt: OpaquePointer?, _ index: Int32) -> String? {
        guard sqlite3_column_type(stmt, index) != SQLITE_NULL else { return nil }
        return colString(stmt, index)
    }

    private func colOptionalInt(_ stmt: OpaquePointer?, _ index: Int32) -> Int? {
        guard sqlite3_column_type(stmt, index) != SQLITE_NULL else { return nil }
        return Int(sqlite3_column_int(stmt, index))
    }

    private func colOptionalDouble(_ stmt: OpaquePointer?, _ index: Int32) -> Double? {
        guard sqlite3_column_type(stmt, index) != SQLITE_NULL else { return nil }
        return sqlite3_column_double(stmt, index)
    }
}
