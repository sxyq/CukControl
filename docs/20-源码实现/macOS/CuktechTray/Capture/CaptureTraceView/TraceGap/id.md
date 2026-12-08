<a id="sym-capturetraceview-tracegap-id-getter-sig1"></a>
# `TraceGap.id`

**签名：** `var id: Double { get }`<br>
**源码：** [CaptureTraceView.swift:25–25](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L25-L25)

**职责：** 以缺测开始时间作为图表识别标识
**结果：** 返回 start；无错误；无抛出

**流程：** 读取 start
**状态 / 副作用：** 无
**边界：** 同一 gaps 中 start 应唯一
