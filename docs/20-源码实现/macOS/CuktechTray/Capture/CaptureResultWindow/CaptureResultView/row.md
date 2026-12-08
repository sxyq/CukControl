<a id="sym-captureresultwindow-captureresultview-row-method-sig1"></a>
# `CaptureResultView.row(_:_:)`

**签名：** `private func row(_ name: String, _ value: String) -> some View`<br>
**源码：** [CaptureResultWindow.swift:334–344](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L334-L344)

**职责：** 构造一个统计标签与数值行
**结果：** value：已格式化数值

**流程：** 返回/错误=View
**状态 / 副作用：** 流程=HStack 显示 name、Spacer、value
**边界：** 副作用=无

## 闭包
- [hstack-alignment-firsttextbaseline-spacing-8](row/closures/hstack-alignment-firsttextbaseline-spacing-8.md#sym-captureresultwindow-captureresultview-row-closure-hstack-alignment-firsttextbaseline-spacing-8-closure-sig1)

## 相关实现
- 调用者：[CaptureResultView.electricalStatistics](electricalstatistics.md#sym-captureresultwindow-captureresultview-electricalstatistics-getter-sig1)
- 被调者：[CaptureResultView.row(_:_:).closure@hstack-alignment-firsttextbaseline-spacing-8](row/closures/hstack-alignment-firsttextbaseline-spacing-8.md#sym-captureresultwindow-captureresultview-row-closure-hstack-alignment-firsttextbaseline-spacing-8-closure-sig1)
