<a id="sym-capturetraceview-capturetraceview-upperbound-getter-sig1"></a>
# `CaptureTraceView.upperBound`

**签名：** `private var upperBound: Double { get }`<br>
**源码：** [CaptureTraceView.swift:86–86](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L86-L86)

**职责：** 读取当前指标 y 轴上界
**结果：** axes[metric.index].upper；无错误；无抛出

**流程：** 通过 metric.index 查轴上界
**状态 / 副作用：** 无
**边界：** 下标须在 0...4
