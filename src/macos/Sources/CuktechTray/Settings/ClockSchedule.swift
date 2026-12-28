import AppKit
import SwiftUI
import CuktechCore
import CuktechBle

struct ClockRule: Codable, Identifiable, Equatable {
    var id = UUID()
    let device: String
    let port: Int? // 1...4; nil = 全部口
    let daily: Bool
    let hour: Int
    let minute: Int
    var next: Date?
    var lastDue: Date?
    var pendingSince: Date?
    var outcome: String?

    var target: String { port.map(PortData.portName) ?? "全部口" }
    var time: String { String(format: "%02d:%02d", hour, minute) }

    func occurrence(from date: Date, direction: Calendar.SearchDirection = .forward) -> Date? {
        Calendar.autoupdatingCurrent.nextDate(after: date, matching: DateComponents(hour: hour, minute: minute, second: 0),
                                             matchingPolicy: .strict, repeatedTimePolicy: .first, direction: direction)
    }
}

/// 按墙钟执行；错过两小时内补发，连接后最多等待五分钟。
final class ClockSchedule: ObservableObject {
    static let lateLimit: TimeInterval = 2 * 60 * 60
    static let pendingLimit: TimeInterval = 5 * 60

    @Published private(set) var rules: [ClockRule]
    @Published private(set) var error: String?
    @Published private(set) var running: Set<UUID> = []
    var save: (([ClockRule]) throws -> Void)?
    var connectedSession: ((String) -> DeviceSession?)?
    var onFeedback: ((String) -> Void)?
    var onConfirmed: ((ClockRule) -> Void)?

    private var timer: Timer?
    private var attempts: [UUID: Task<Void, Never>] = [:]
    private var awake = false

    init(rules: [ClockRule]) { self.rules = rules }

    func resume() {
        awake = true
        step()
    }

    func suspend() {
        awake = false
        timer?.invalidate()
        timer = nil
    }

    func add(device: String, port: Int?, daily: Bool, time: Date) {
        let parts = Calendar.autoupdatingCurrent.dateComponents([.hour, .minute], from: time)
        guard let hour = parts.hour, let minute = parts.minute else { return }
        var rule = ClockRule(device: device, port: port, daily: daily, hour: hour, minute: minute)
        rule.next = rule.occurrence(from: Date())
        if persist(rules + [rule]) { step() } else { arm() }
    }

    func remove(_ id: UUID) {
        if persist(rules.filter { $0.id != id }) {
            attempts[id]?.cancel()
            running.remove(id)
            step()
        } else {
            arm()
        }
    }

    func didForgetDevice(_ device: String) {
        for rule in rules where rule.device == device {
            attempts[rule.id]?.cancel()
            running.remove(rule.id)
        }
        rules.removeAll { $0.device == device }
        step()
    }

    func timeZoneChanged() {
        guard awake else { return }
        let now = Date()
        let calendar = Calendar.autoupdatingCurrent
        var updated = rules
        for i in updated.indices where updated[i].daily && updated[i].pendingSince == nil {
            let rule = updated[i]
            let usedToday = rule.lastDue.map { calendar.isDate($0, inSameDayAs: now) } ?? false
            let after = usedToday ? calendar.date(bySettingHour: 23, minute: 59, second: 59, of: now) ?? now : now
            updated[i].next = rule.occurrence(from: after)
        }
        if updated != rules, !persist(updated, keepInMemoryOnFailure: true) {
            arm()
            return
        }
        step()
        arm()
    }

    private func arm() {
        timer?.invalidate()
        timer = nil
        guard awake else { return }
        let now = Date()
        let next = rules.compactMap { rule in
            rule.pendingSince.map { $0.addingTimeInterval(Self.pendingLimit) } ?? rule.next
        }.filter { $0 > now }.min()
        guard let next else { return }
        let timer = Timer(timeInterval: max(0.5, next.timeIntervalSince(now)), repeats: false) { [weak self] _ in
            self?.step()
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func step() {
        guard awake else { return }
        let now = Date()
        var updated = rules
        var ready: [(ClockRule, Date, Date, DeviceSession)] = []
        var skipped: [String] = []
        for i in updated.indices {
            let rule = updated[i]
            guard let due = rule.next, due <= now else { continue }
            let pendingSince = rule.pendingSince ?? now
            if rule.outcome == "正在执行", attempts[rule.id] == nil {
                Self.consume(&updated[i], due: due, result: "执行中断，状态未知，未自动重发")
                skipped.append("定时关闭未重发：\(rule.target)，上次执行中断，实际状态未知")
            } else if now.timeIntervalSince(due) > Self.lateLimit {
                Self.consume(&updated[i], due: due, result: "已放弃：错过两小时")
                skipped.append("定时关闭跳过：\(rule.target)，错过两小时")
            } else if now.timeIntervalSince(pendingSince) > Self.pendingLimit && attempts[rule.id] == nil {
                Self.consume(&updated[i], due: due, result: "已放弃：等待设备连接超过五分钟")
                skipped.append("定时关闭跳过：\(rule.target)，设备离线超过五分钟")
            } else {
                updated[i].pendingSince = pendingSince
                if attempts[rule.id] != nil {
                    updated[i].outcome = "正在执行"
                } else if let session = connectedSession?(rule.device) {
                    updated[i].outcome = "正在执行"
                    ready.append((rule, due, pendingSince.addingTimeInterval(Self.pendingLimit), session))
                } else {
                    updated[i].outcome = "等待设备连接"
                }
            }
        }
        if updated != rules && !persist(updated) {
            arm()
            return
        }
        for message in skipped { onFeedback?(message) }
        for (rule, due, deadline, session) in ready { fire(rule, due: due, deadline: deadline, session: session) }
        arm()
    }

    private static func consume(_ rule: inout ClockRule, due: Date, result: String) {
        rule.lastDue = due
        rule.pendingSince = nil
        rule.next = rule.daily ? rule.occurrence(from: due.addingTimeInterval(1)) : nil
        rule.outcome = result
    }

    private func fire(_ rule: ClockRule, due: Date, deadline: Date, session: DeviceSession) {
        running.insert(rule.id)
        attempts[rule.id] = Task { @MainActor [weak self] in
            var failure: String?
            do {
                try await session.closeScheduledPorts(rule.port.map { $0 - 1 }, deadline: deadline)
            } catch {
                failure = String(describing: error)
            }
            self?.finish(rule.id, due: due, failure: failure)
        }
    }

    private func finish(_ id: UUID, due: Date, failure: String?) {
        attempts[id] = nil
        running.remove(id)
        guard let i = rules.firstIndex(where: { $0.id == id && $0.next == due }) else { return }
        var updated = rules
        if let failure {
            Self.consume(&updated[i], due: due, result: "执行失败，状态未知：\(failure)")
            onFeedback?("定时关闭未成功：\(updated[i].target)，结果见设备设置")
        } else {
            Self.consume(&updated[i], due: due, result: "设备已确认关闭")
            onConfirmed?(updated[i])
            onFeedback?("定时关闭完成：\(updated[i].target)")
        }
        persist(updated, keepInMemoryOnFailure: true)
        arm()
    }

    @discardableResult
    private func persist(_ updated: [ClockRule], keepInMemoryOnFailure: Bool = false) -> Bool {
        do {
            try save?(updated)
            rules = updated
            error = nil
            return true
        } catch {
            if keepInMemoryOnFailure { rules = updated }
            self.error = "保存本机定时失败：\(error.localizedDescription)"
            return false
        }
    }
}

struct ClockScheduleView: View {
    @ObservedObject var schedule: ClockSchedule
    let device: String
    @ViewState private var time = Date().addingTimeInterval(60)
    @ViewState private var daily = false
    @ViewState private var port = 0
    @Namespace private var portNamespace
    @Namespace private var repeatNamespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let springAnim: Animation? = reduceMotion ? nil : .spring(response: 0.24, dampingFraction: 0.84)
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                HStack(spacing: 2) {
                    ForEach(0...4, id: \.self) { index in
                        let selected = port == index
                        Button {
                            withAnimation(springAnim) { port = index }
                        } label: {
                            Text(index == 0 ? "全部" : PortData.portName(index))
                                .font(.system(size: 11.5, weight: selected ? .semibold : .medium))
                                .foregroundStyle(selected ? .primary : .secondary)
                                .padding(.horizontal, 8)
                                .frame(height: 24)
                                .background {
                                    if selected {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(.background)
                                            .shadow(color: .black.opacity(0.14), radius: 1, y: 0.5)
                                            .matchedGeometryEffect(id: "schedulePortPill", in: portNamespace)
                                    }
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(2)
                .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))

                Spacer(minLength: 4)

                HStack(spacing: 2) {
                    ForEach([false, true], id: \.self) { isDaily in
                        let selected = daily == isDaily
                        Button {
                            withAnimation(springAnim) { daily = isDaily }
                        } label: {
                            Text(isDaily ? "每天" : "一次")
                                .font(.system(size: 11.5, weight: selected ? .semibold : .medium))
                                .foregroundStyle(selected ? .primary : .secondary)
                                .padding(.horizontal, 9)
                                .frame(height: 24)
                                .background {
                                    if selected {
                                        RoundedRectangle(cornerRadius: 6)
                                            .fill(.background)
                                            .shadow(color: .black.opacity(0.14), radius: 1, y: 0.5)
                                            .matchedGeometryEffect(id: "scheduleRepeatPill", in: repeatNamespace)
                                    }
                                }
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(2)
                .background(.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
            }
            HStack {
                DatePicker("关闭时间", selection: $time, displayedComponents: .hourAndMinute)
                Spacer()
                Button("添加规则") { schedule.add(device: device, port: port == 0 ? nil : port, daily: daily, time: time) }
            }
            ForEach(schedule.rules.filter { $0.device == device }) { rule in
                Divider()
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(rule.daily ? "每天" : "一次") \(rule.time) · 关闭\(rule.target)").fontWeight(.medium)
                        if let next = rule.next, rule.pendingSince == nil {
                            Text("下次：\(next.formatted(date: .abbreviated, time: .shortened))").foregroundStyle(.secondary)
                        }
                        if schedule.running.contains(rule.id) {
                            Text("正在等待设备确认…").foregroundStyle(.secondary)
                        } else if rule.pendingSince != nil {
                            Text(rule.outcome ?? "已到点，等待设备连接").foregroundStyle(.secondary)
                        } else if let due = rule.lastDue, let outcome = rule.outcome {
                            Text("\(due.formatted(date: .abbreviated, time: .shortened)) · \(outcome)")
                                .foregroundStyle(outcome == "设备已确认关闭" ? Color.secondary : Theme.bad)
                        }
                    }
                    Spacer()
                    Button(rule.next == nil && !schedule.running.contains(rule.id) ? "移除" : "取消") {
                        schedule.remove(rule.id)
                    }
                }
            }
            if let error = schedule.error { Text(error).foregroundStyle(Theme.bad) }
        }
        .controlSize(.small)
    }
}
