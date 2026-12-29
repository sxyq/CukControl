# Tray Capture 源码实现

源码版本：已升级为 `AutoSessionRecorder` + `TelemetryStore`（SQLite3 WAL），原 JSON 归档器文档保留在[历史归档](../../../../90-历史归档/源码实现/CaptureArchiveStore/README.md)。统计依赖说明参照 CuktechCore 源码。

## 文档

- [AutoSessionRecorder.swift](AutoSessionRecorder/README.md)：四口自动分段记录、空载/跨日封存及重连续接协调。
- [TelemetryStore.swift](TelemetryStore/README.md)：基于系统 `SQLite3` WAL 模式的近期波形与分段存储及历史迁移。
- [ResumeSessionWindow.swift](ResumeSessionWindow/README.md)：主窗口内断点续接模态弹窗（继续上一段 / 开启新一段）。
- [CaptureArchiveView.swift](CaptureArchiveView/README.md)：实时运行分段展示、归档分流、空状态和错误展示。
- [CaptureReportInsightsView.swift](CaptureReportInsightsView/README.md)：报告页累计能耗增长与充电阶段分布洞察卡片。
- [CaptureResultWindow.swift](CaptureResultWindow/README.md)：单记录详情、读数筛选/排序/复制、CSV 保存和窗口生命周期。
- [CaptureTraceView.swift](CaptureTraceView/README.md)：曲线、包络/原始切换、四口报告、页内单口推拉明细、选区统计与对比。

## 记录到报告的数据流

```mermaid
sequenceDiagram
    participant PM as PanelModel
    participant AS as CaptureArchiveStore
    participant AR as CaptureArchiveReader
    participant AV as CaptureArchiveView
    participant DV as DashboardView / TrayDevices
    participant WC as CaptureResultController
    participant PR as CapturePortReportView
    participant RV as CaptureResultView
    participant TV as CaptureTraceView
    PM->>AS: 按需读取归档摘要
    AS->>AR: 解析本地 JSON / JSON.GZ
    AR-->>AS: 返回摘要或完整样本
    AS-->>PM: 提供记录与加载状态
    AV->>PR: 内嵌显示选中记录及相关端口记录
    DV->>WC: show(record, records)
    WC->>PR: 创建独立四口报告窗口
    PR->>RV: 打开选中端口的采样明细
    RV->>TV: 展示单记录曲线
    RV-->>RV: 复制摘要或导出保留样本 CSV
    PR-->>PR: 导出报告记录中的四口保留样本 CSV
```

全程积分值由 Core 累计器提供；曲线、局部统计、读数表和 CSV 只访问仍保留的样本。归档 I/O 由 `CaptureArchiveStore` 串行处理，`CaptureArchiveReader` 兼容 JSON 与 JSON.GZ，视图不直接打开压缩文件。

## 函数索引

每个源文件目录按类型和函数提供实现说明；完整函数身份、签名、行号、调用关系及锚点见[函数技术说明索引](../../../../00-总览/数据表/函数技术说明索引.csv)。

## 需求与现有测试

- R-10：实时/采集曲线及缺测断线，映射到 CaptureTraceView。
- R-11：保存后查看采集记录及 CSV，映射到归档、详情和导出入口；实际持久化由 CaptureArchiveStore 和 CaptureArchiveReader 处理。
- <code>src/macos/Tests/CuktechCoreTests/CaptureTests.swift</code> 覆盖累计积分、跨档、空载、缺测、抖动、格式化、CSV、共用通道和样本上限；没有覆盖本目录 SwiftUI 视图或 NSWindow 的直接用例。

## 单位和数据范围

- W 为功率，V 为电压，A 为电流；采样功率为 V×A。
- Wh 为输出能量，按功率乘秒积分后除以 3600。
- mAh 为输出电量，按 A·s 除以 3.6；不换算为电池侧容量。
- CaptureSample.t 是相对首个采样点的秒数；startedAt 和 endedAt 是绝对日期时间；时长与缺测量以秒计。
- CaptureAccumulator 的累计统计在每次应答时更新，样本数组最多保留前 7200 点。完整单记录汇总可用全程累计字段；图表、读数、CSV 和局部区间重算只使用保留样本。完整归档统计与内存/归档中保留的样本序列不是同一口径。

## 实现体计数与未知项

| 源码文件 | 非闭包实现体 | 闭包 | 实现体合计 |
| --- | ---: | ---: | ---: |
| CaptureArchiveView.swift | 7 | 5 | 12 |
| CaptureResultWindow.swift | 18 | 50 | 68 |
| CaptureTraceView.swift | 19 | 78 | 97 |
| 总计 | 44 | 133 | 177 |

耗时、渲染吞吐和运行时内存实测值未知；本次只依据源码和现有测试源码记录行为，未运行测试或性能测量。
