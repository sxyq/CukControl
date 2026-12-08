<a id="sym-capturetraceview-capturemetric-index-getter-sig1"></a>
# `CaptureMetric.index`

**签名：** `var index: Int { get }`<br>
**源码：** [CaptureTraceView.swift:19–19](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L19-L19)

**职责：** 映射指标到 axes 数组下标
**结果：** 返回 0...4 固定下标；无抛出

**流程：** switch 按 case 返回下标
**状态 / 副作用：** 无
**边界：** 与五个指标数组顺序一致
