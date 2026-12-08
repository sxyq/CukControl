<a id="sym-capturetraceview-capturetraceview-color-getter-sig1"></a>
# `CaptureTraceView.color`

**签名：** `private var color: Color { get }`<br>
**源码：** [CaptureTraceView.swift:85–85](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L85-L85)

**职责：** 读取当前端口颜色
**结果：** Theme.portColors[port]；无错误；无抛出

**流程：** 按 port 下标读取颜色数组
**状态 / 副作用：** 无
**边界：** port 必须为 0...3
