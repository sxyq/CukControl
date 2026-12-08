# `CaptureArchiveView.swift`

源码：`src/macos/Sources/CuktechTray/Capture/CaptureArchiveView.swift`

模块：CuktechTray/Capture
实现体：12（7 个 getter、5 个闭包）
需求：R-10 实时曲线；R-11 采集、归档与 CSV
## 类型与数据流
CaptureArchiveEntry 将一组 CaptureResult 包装为列表记录。DashboardView 通过 CaptureResult.orderedArchiveGroups 生成归档组；CaptureArchiveView 接收 PanelModel、selection 和组列表，显示实时采集、选中报告、空状态及错误。实时曲线使用 CaptureTraceView；归档报告使用 CapturePortReportView。
实时分支要求 selection == "live" 且 capturePort、captureStats 均存在。capturePort 从 1-based 转成曲线的 0-based 索引。错误文字按 archiveError ?? error 选择，归档错误优先。
| 类型/属性 | 类型及行为 |
| --- | --- |
| CaptureArchiveEntry.records | let [CaptureResult]，归档组记录 |
| CaptureArchiveEntry.record | 返回 records[0]，组内代表记录 |
| CaptureArchiveEntry.id | 返回 record.archiveGroupID，Identifiable 标识 |
| CaptureArchiveEntry.title | 按 startedAt 生成年、月、日 |
| CaptureArchiveEntry.timeRange | 同日显示结束时分秒，跨日显示完整结束日期 |
| CaptureArchiveEntry.periodText | 拼接 title 与 timeRange |
| CaptureArchiveEntry.energyText | 累计 records 中各项 stats.energyWh，格式为三位小数 |
| CaptureArchiveView.model | @ObservedObject PanelModel |
| CaptureArchiveView.selection | String?，实时、归档组 ID 或空选择 |
| CaptureArchiveView.records | [CaptureArchiveEntry] |
| CaptureArchiveView.reduceMotion | accessibilityReduceMotion 环境值 |
| CaptureArchiveView.body | 根据状态构造 SwiftUI 内容 |
### CaptureArchiveEntry.record

## 类型
- [CaptureArchiveView](CaptureArchiveView/README.md)
- [CaptureArchiveEntry](CaptureArchiveEntry/README.md)
