# `CaptureResultWindow.swift`

源码：`src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift`

## 视图、样本和窗口生命周期
<code>CaptureResultView</code> 以 result.id 作为 Equatable 相等依据。页头提供该单条记录全程能量 Wh、电量 mAh、平均/峰值功率 W 和总时长；曲线页调用 CaptureTraceView，读数页只列 stats.samples 中保留的样本。CaptureAccumulator.sampleCount 可能大于 samples.count：前者是整个采集过程的样本数，后者最多 7200 点；全程统计读累计字段，曲线/明细/CSV 只依赖保留点。
读数表对保留点按 outputFilter 先过滤再按 sortOrder 排序；初始按相对时间 t 升序。数值列时间、电压、电流、功率带 KeyPathComparator 值键，状态列没有 value 键。选中集合用 sample.id（t）保存。输出状态变化时清空选择。复制选中行按当前可见顺序生成制表符文本；⌘C 的 onCopyCommand 和“复制所选”按钮使用同一文本。复制摘要另取 Core 的 result.summaryText。
单记录 CSV 始终通过 NSSavePanel 选择位置，不使用表格筛选或排序结果；文件以 UTF-8 BOM 开头，正文来自 CaptureResult.csvText()，含表头与全部保留样本，数值格式固定、行尾 CRLF，写入使用 .atomic。保存面板取消不改状态；成功显示路径，写入失败显示 localizedDescription。Core 的 testCsvExport 有 CSV 文本断言；没有该保存面板或 NSWindow 的直接测试。
<code>CaptureResultController.shared</code> 持有最多一个报告 NSWindow。show 先关闭现有窗口，创建新窗口并将 CapturePortReportView 放入 FirstMouseHostingView，激活应用、居中和置前后保存引用。窗口关闭时，windowWillClose 仅在关闭对象仍是当前窗口时清空引用。show 的调用来源包括归档列表的 primaryAction 和采集完成回调；四口报告内“采样明细”以 sheet 展示 CaptureResultView。
电气均值按有效输出时长计算；有效输出秒只来自可积分且下一点 live 的区间。能量、输出电量、峰值、有效时长和 voltageChanges 来自 CaptureAccumulator 的累计字段；样本表、悬停曲线和 CSV 使用保留样本。mAh 为 A·s/3.6，不是电池侧容量换算。
## 逐项实现记录

## 类型
- [CaptureResultView](CaptureResultView/README.md)
- [CaptureResultController](CaptureResultController/README.md)
- [CaptureResultViewModel](CaptureResultViewModel/README.md)
