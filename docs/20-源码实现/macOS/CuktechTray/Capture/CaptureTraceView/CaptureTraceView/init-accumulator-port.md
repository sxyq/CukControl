<a id="sym-capturetraceview-capturetraceview-init-accumulator-port-initializer-sig1"></a>
# `CaptureTraceView.init(accumulator:port:)`

**签名：** `init(accumulator: CaptureAccumulator, port: Int)`<br>
**源码：** [CaptureTraceView.swift:44–83](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L44-L83)

**职责：** 从保留样本建立单口曲线、缺测带、分段、坐标轴和全段保留样本统计
**结果：** 初始化 samples/cumulative/segments/gaps/axes/order/time/fullStatistics；无错误；无抛出

**流程：** 取 samples→cumulativeOutput→顺序遍历时间、间隔、共享标记、积分有效性与 maxima→建 PowerAxis→statistics()
**状态 / 副作用：** 分配多个按样本数增长的数组；不改 accumulator
**边界：** port 需 0...3；仅检查 retained samples；乱序时最近点搜索改线性

## 闭包
[简单闭包锚点](init-accumulator-port/closures.md)

## 相关实现
- 调用者：[CaptureTraceView.body](body.md#sym-capturetraceview-capturetraceview-body-getter-sig1)
- 被调者：[CaptureTraceView.init(accumulator:port:).closure@axes-maxima-map](init-accumulator-port/closures.md#sym-capturetraceview-capturetraceview-init-accumulator-port-closure-axes-maxima-map-closure-sig1)

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
