<a id="sym-capturetraceview-capturemetric-value-method-sig1"></a>
# `CaptureMetric.value(_:)`

**签名：** `func value(_ sample: CaptureSample) -> Double`<br>
**源码：** [CaptureTraceView.swift:12–17](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L12-L17)

**职责：** 读取瞬时功率、电压或电流曲线值
**结果：** 瞬时指标值；Wh/mAh 返回 -1 哨兵；无错误；无抛出

**流程：** 按当前指标取 sample.power/voltage/current；累计项不从样本字段取
**状态 / 副作用：** 无
**边界：** 只适用于瞬时指标

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
