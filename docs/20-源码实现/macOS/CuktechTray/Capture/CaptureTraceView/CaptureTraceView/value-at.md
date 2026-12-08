<a id="sym-capturetraceview-capturetraceview-value-at-method-sig1"></a>
# `CaptureTraceView.value(at:)`

**签名：** `private func value(at index: Int) -> Double`<br>
**源码：** [CaptureTraceView.swift:93–96](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureTraceView.swift#L93-L96)

**职责：** 取单个索引对应的当前绘图指标值
**结果：** sharedPassenger 返回 -1；Wh/mAh 取 cumulative；其余调用 CaptureMetric.value；无错误；无抛出

**流程：** 先排除 sharedPassenger→按指标取累计或瞬时值
**状态 / 副作用：** 无
**边界：** index 必须在 samples/cumulative 范围；只按 sharedPassenger 屏蔽

## 相关实现
- 调用者：[CaptureTraceView.body](body.md#sym-capturetraceview-capturetraceview-body-getter-sig1)

**需求：** [R-10](../../../../../../10-需求/产品需求索引.md)
