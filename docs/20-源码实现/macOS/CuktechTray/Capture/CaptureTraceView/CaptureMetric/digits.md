<a id="sym-capturetraceview-capturemetric-digits-getter-sig1"></a>
# `CaptureMetric.digits`

**签名：** `var digits: Int { get }`<br>
**源码：** [CaptureTraceView.swift:18–18](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L18-L18)

**职责：** 选取悬停读数小数位数
**结果：** 电流/电量为 3，其余为 2；无错误；无抛出

**流程：** 判断 metric 是 current 或 charge
**状态 / 副作用：** 无
**边界：** 只影响格式
