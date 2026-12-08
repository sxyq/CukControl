<a id="sym-captureresultwindow-captureresultview-samplenumber-digits-method-sig1"></a>
# `CaptureResultView.sampleNumber(_:digits:)`

**签名：** `private func sampleNumber(_ value: Double, digits: Int) -> some View`<br>
**源码：** [CaptureResultWindow.swift:195–200](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L195-L200)

**职责：** 将数值按指定位数格式化为右对齐文本
**结果：** digits：小数位数

**流程：** 返回/错误=返回单行 Text
**状态 / 副作用：** 流程=String(format:)→monospacedDigit→右对齐布局
**边界：** 副作用=无

## 相关实现
- 调用者：[CaptureResultView.sampleTable(compact:)](sampletable-compact.md#sym-captureresultwindow-captureresultview-sampletable-compact-method-sig1)
