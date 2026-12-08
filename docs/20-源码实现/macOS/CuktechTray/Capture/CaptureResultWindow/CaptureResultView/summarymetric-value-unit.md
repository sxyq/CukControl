<a id="sym-captureresultwindow-captureresultview-summarymetric-value-unit-method-sig1"></a>
# `CaptureResultView.summaryMetric(_:value:unit:)`

**签名：** `private func summaryMetric(_ title: String, value: String, unit: String) -> some View`<br>
**源码：** [CaptureResultWindow.swift:114–123](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L114-L123)

**职责：** 构造单个标题、数值和单位指标
**结果：** value：已格式化值

**流程：** unit：单位
**状态 / 副作用：** 错误：无 / 无抛出
**边界：** 直接调用者/被调者=header LazyVGrid content closure

## 闭包
- [vstack-alignment-leading-spacing-6](summarymetric-value-unit/closures/vstack-alignment-leading-spacing-6.md#sym-captureresultwindow-captureresultview-summarymetric-value-unit-closure-vstack-alignment-leading-spacing-6-closure-sig1)

## 相关实现
- 调用者：[CaptureResultView.header(compact:)](header-compact.md#sym-captureresultwindow-captureresultview-header-compact-method-sig1)
- 被调者：[CaptureResultView.summaryMetric(_:value:unit:).closure@vstack-alignment-leading-spacing-6](summarymetric-value-unit/closures/vstack-alignment-leading-spacing-6.md#sym-captureresultwindow-captureresultview-summarymetric-value-unit-closure-vstack-alignment-leading-spacing-6-closure-sig1)
