<a id="sym-capturetraceview-captureportreportview-reportrange-getter-sig1"></a>
# `CapturePortReportView.reportRange`

**签名：** `private var reportRange: ClosedRange<Date> { get }`<br>
**源码：** [CaptureTraceView.swift:311–314](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L311-L314)

**职责：** 将选区夹入完整报告时窗
**结果：** 选区 nil 返回 window，否则返回夹边范围；无错误；无抛出

**流程：** max(window.lowerBound, selection.lowerBound) 与 min(window.upperBound, selection.upperBound)
**状态 / 副作用：** 无
**边界：** 假设 Charts 给出有效闭区间
