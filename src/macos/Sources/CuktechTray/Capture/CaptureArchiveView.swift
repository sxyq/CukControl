import SwiftUI
import CuktechCore

struct CaptureArchiveEntry: Identifiable {
    let records: [CaptureResult]
    var record: CaptureResult { records[0] }
    var id: String {
        let time = "\(record.startedAt.timeIntervalSince1970)-\(record.endedAt.timeIntervalSince1970)"
        return record.deviceAddress.map { "\($0)-\(time)" } ?? time
    }
    var title: String {
        record.startedAt.formatted(.dateTime.year().month(.twoDigits).day(.twoDigits))
    }
    var timeRange: String {
        let endFormat: Date.FormatStyle = Calendar.current.isDate(record.startedAt, inSameDayAs: record.endedAt)
            ? .dateTime.hour().minute().second() : .dateTime.year().month().day().hour().minute().second()
        return "\(record.startedAt.formatted(.dateTime.hour().minute().second()))–\(record.endedAt.formatted(endFormat))"
    }
    var periodText: String { "\(title) \(timeRange)" }
    var energyText: String {
        String(format: "%.3f", records.reduce(0) { $0 + $1.stats.energyWh })
    }
}

struct CaptureArchiveView: View {
    @ObservedObject var model: PanelModel
    let selection: String?
    let records: [CaptureArchiveEntry]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if selection == "live", let port = model.capturePort, let stats = model.captureStats {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        Label("四口采集中", systemImage: "record.circle.fill")
                            .font(Theme.large)
                            .foregroundStyle(.red)
                        Text(model.device?.profile.label ?? model.deviceAddress).foregroundStyle(.secondary)
                        Text(model.captureHeadline ?? "等待采样")
                            .font(Theme.large.monospacedDigit())
                        Text("四路按真实应答时间保存；结束后查看同一时段四口报告。")
                            .font(Theme.small).foregroundStyle(.secondary)
                        CaptureTraceView(accumulator: stats, port: port - 1)
                        LabeledContent("峰值功率", value: String(format: "%.1f W", stats.peakPower))
                        LabeledContent("采样次数", value: "\(stats.sampleCount)")
                    }
                    .padding(24)
                }
            } else if let entry = records.first(where: { $0.id == selection }) {
                CapturePortReportView(selectedRecord: entry.record, records: entry.records)
                    .id(entry.id)
                    .transition(.opacity)
            } else {
                ContentUnavailableView(
                    selection == "live" ? "采集已结束" : "暂无采集记录",
                    systemImage: "chart.xyaxis.line",
                    description: Text("结束采集后，记录会出现在左侧列表。")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            if let error = model.archiveError ?? model.error {
                Text(error)
                    .font(Theme.small)
                    .foregroundStyle(.red)
                    .padding()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: selection)
    }
}
