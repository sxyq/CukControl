# Tray Capture 源码实现

源码版本：<code>5ce95d6</code>（<code>5ce95d67116dd8ab943c62da124c6caaa9387a89</code>）。文档逐项记录指定三个 Swift 文件；统计依赖说明参照同一版本的 CuktechCore 源码。

## 文档

- [CaptureArchiveView.swift](CaptureArchiveView.md)：实时采集页、归档分流、空状态和错误展示。
- [CaptureResultWindow.swift](CaptureResultWindow.md)：单记录详情、读数筛选/排序/复制、CSV 保存和窗口生命周期。
- [CaptureTraceView.swift](CaptureTraceView.md)：曲线、缺测、四口报告构造、选区统计和四口 CSV。

## 记录到报告的数据流

```mermaid
sequenceDiagram
    participant PM as PanelModel
    participant AR as CaptureArchiveReader
    participant AV as CaptureArchiveView
    participant DV as DashboardView / TrayDevices
    participant WC as CaptureResultController
    participant PR as CapturePortReportView
    participant RV as CaptureResultView
    participant TV as CaptureTraceView
    PM->>AR: 读取本地采集归档
    AR-->>PM: 解析 CaptureResult 记录
    PM-->>AV: 提供记录与加载状态
    AV->>PR: 内嵌显示选中记录及相关端口记录
    DV->>WC: show(record, records)
    WC->>PR: 创建独立四口报告窗口
    PR->>RV: 打开选中端口的采样明细
    RV->>TV: 展示单记录曲线
    RV-->>RV: 复制摘要或导出保留样本 CSV
    PR-->>PR: 导出报告记录中的四口保留样本 CSV
```

全程积分值由 Core 累计器提供；曲线、局部统计、读数表和 CSV 只访问仍保留的样本。归档文件读取与压缩由 `PanelModel`、`CaptureArchiveReader` 处理，视图不直接打开压缩文件。

## Symbol_ID 与锚点

普通实现体 Symbol_ID = <code>source_path#qualified_name#kind#完整签名</code>。闭包 ID 包含父 Symbol_ID、调用点源码语义、完整签名和同调用点序号。行段只定位源码，不参与身份唯一性。

每条锚点格式为 <code>sym-文件名-限定名-类型-签名序号</code>：各文字字段转为小写 ASCII slug，非字母数字连续字符折为短横线；签名序号从 1 起，在同一文件、限定名和类型下按源码顺序递增。每条以 <code>&lt;a id="..."&gt;</code> 落锚。闭包条目另列父 Symbol_ID、语法位置、触发条件、捕获值、输入输出及状态变化。

## 逐项记录字段

每个条目分别记录完整签名、起止行、访问级别、目的、逐个参数及返回/错误语义、按源码顺序的流程、直接调用者/被调者、副作用、并发/生命周期、适用边界、复杂度/资源、需求编号、现有测试证据及验证状态。框架动态回调注明 SwiftUI、Charts、AppKit 或标准库来源；没有可确定的项目调用者、需求编号或测试证据时明写未知/无直接证据。SwiftUI 与 Charts 的泛型 builder 返回名按调用点记为 Content 形状，具体泛型实参未展开。

## 需求与现有测试

- R-10：实时/采集曲线及缺测断线，映射到 CaptureTraceView。
- R-11：保存后查看采集记录及 CSV，映射到归档、详情和导出入口；实际持久化由本目录之外的 PanelModel/CaptureArchiveReader 处理。
- 现有 <code>src/macos/Tests/CuktechCoreTests/CaptureTests.swift</code> 覆盖累计积分、跨档、空载、缺测、抖动、格式化、CSV、共用通道和样本上限。没有找到本目录 SwiftUI 视图或 NSWindow 的直接测试；本次未运行测试，所有条目的验证状态均为未运行。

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
