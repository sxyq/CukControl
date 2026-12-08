# `CaptureTraceView.selectedIndex` 的简单闭包

<a id="sym-capturetraceview-capturetraceview-selectedindex-closure-selectedtime-flatmap-closure-sig1"></a>
### `selectedtime flatmap`

**源码：** [CaptureTraceView.swift:88–88](../../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L88-L88)
**行为：** selectedTime 非空时将悬停秒数交给最近样本查询，并传播其可选索引。
**子闭包：** [selectedtime-flatmap-time-in-nearestsampleindex-samples-to-time-at](closures.md#sym-capturetraceview-capturetraceview-selectedindex-closure-selectedtime-flatmap-closure-selectedtime-flatmap-time-in-nearestsampleindex-samples-to-time-at-closure-sig1)

<a id="sym-capturetraceview-capturetraceview-selectedindex-closure-selectedtime-flatmap-closure-selectedtime-flatmap-time-in-nearestsampleindex-samples-to-time-at-closure-sig1"></a>
### `selectedtime flatmap time in nearestsampleindex samples to time at`

**源码：** [CaptureTraceView.swift:88–88](../../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L88-L88)
**行为：** 为最近样本查询提供 CaptureSample.t 秒数，不重排样本。
