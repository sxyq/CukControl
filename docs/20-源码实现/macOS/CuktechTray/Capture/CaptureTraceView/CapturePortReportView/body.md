<a id="sym-capturetraceview-captureportreportview-body-getter-sig1"></a>
# `CapturePortReportView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [CaptureTraceView.swift:320–492](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L320-L492)

**职责：** 展示四口报告曲线、局部/全程统计、样本明细入口和 CSV 导出
**结果：** View；无错误；无抛出
**状态 / 副作用：** metric、selectedRange、sampleRecord、导出状态随交互变化；不改 archive records
**边界：** 完整记录 totals 可用全程累计；Chart 和 partial totals 限保留样本；共享通道不拆单口

```mermaid
flowchart TD
    N0["标题/指标/图例/菜单→截断说明→Chart→逐口 totals→选区日期"]
    N1["指标变化清除选择"]
    N2["记录选择打开 sheet"]
    N0 --> N1
    N1 --> N2
```

## 闭包
[简单闭包锚点](body/closures.md)
- [scrollview](body/closures/scrollview.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-sig1)

## 相关实现
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[CapturePortReportView.body.closure@onchange-of-metric](body/closures.md#sym-capturetraceview-captureportreportview-body-closure-onchange-of-metric-closure-sig1)
- 被调者：[CapturePortReportView.body.closure@scrollview](body/closures/scrollview.md#sym-capturetraceview-captureportreportview-body-closure-scrollview-closure-sig1)
- 被调者：[CapturePortReportView.body.closure@sheet-item-samplerecord](body/closures.md#sym-capturetraceview-captureportreportview-body-closure-sheet-item-samplerecord-closure-sig1)
