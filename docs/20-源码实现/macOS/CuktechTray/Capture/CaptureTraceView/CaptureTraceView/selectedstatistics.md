<a id="sym-capturetraceview-capturetraceview-selectedstatistics-getter-sig1"></a>
# `CaptureTraceView.selectedStatistics`

**签名：** `private var selectedStatistics: CaptureStatistics { get }`<br>
**源码：** [CaptureTraceView.swift:90–92](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L90-L92)

**职责：** 选择当前范围统计或全段保留样本统计
**结果：** rangeStatistics 优先，否则 fullStatistics；无错误；无抛出

**流程：** 可选值 nil-coalescing
**状态 / 副作用：** 无
**边界：** 两份统计都不覆盖未保留点的区间统计
