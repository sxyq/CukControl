<a id="sym-capturetraceview-captureportreportview-axis-getter-sig1"></a>
# `CapturePortReportView.axis`

**签名：** `private var axis: PowerAxis { get }`<br>
**源码：** [CaptureTraceView.swift:316–318](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L316-L318)

**职责：** 合并四口当前指标最大值形成共享 y 轴
**结果：** PowerAxis；无错误；无抛出

**流程：** reduce maxima→调用 PowerAxis.init
**状态 / 副作用：** 无
**边界：** 每个 maxima 至少五项

## 闭包
[简单闭包锚点](axis/closures.md)

## 相关实现
- 被调者：[CapturePortReportView.axis.closure@poweraxis-maximum-ports-reduce-0](axis/closures.md#sym-capturetraceview-captureportreportview-axis-closure-poweraxis-maximum-ports-reduce-0-closure-sig1)
