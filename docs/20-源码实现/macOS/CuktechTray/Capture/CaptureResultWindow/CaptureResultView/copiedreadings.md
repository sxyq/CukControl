<a id="sym-captureresultwindow-captureresultview-copiedreadings-getter-sig1"></a>
# `CaptureResultView.copiedReadings`

**签名：** `private var copiedReadings: String { get }`<br>
**源码：** [CaptureResultWindow.swift:35–40](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L35-L40)

**职责：** 生成复制所选行的制表符文本
**结果：** 表头加所选读数，列为时间、电压、电流、功率、状态

**流程：** 错误：无 / 无抛出
**状态 / 副作用：** 直接调用者/被调者=footerActions 的复制摘要不调用此属性
**边界：** 调用 CaptureResultView.selectedReadings

## 闭包
[简单闭包锚点](copiedreadings/closures.md)

## 相关实现
- 被调者：[CaptureResultView.copiedReadings.closure@s-t-v-t-a-t-w-t-selectedreadings-map](copiedreadings/closures.md#sym-captureresultwindow-captureresultview-copiedreadings-closure-s-t-v-t-a-t-w-t-selectedreadings-map-closure-sig1)
