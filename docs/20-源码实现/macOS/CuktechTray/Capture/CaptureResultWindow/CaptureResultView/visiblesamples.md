<a id="sym-captureresultwindow-captureresultview-visiblesamples-getter-sig1"></a>
# `CaptureResultView.visibleSamples`

**签名：** `private var visibleSamples: [CaptureSample] { get }`<br>
**源码：** [CaptureResultWindow.swift:25–29](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L25-L29)

**职责：** 生成当前筛选且按列排序的保留样本
**结果：** 排序后的 CaptureSample 数组

**流程：** 错误：无 / 无抛出
**状态 / 副作用：** 直接调用者/被调者=CaptureResultView.body 的 sampleTable(compact:)
**边界：** 副作用=分配过滤/排序数组，不改 result

## 闭包
[简单闭包锚点](visiblesamples/closures.md)

## 相关实现
- 被调者：[CaptureResultView.visibleSamples.closure@result-stats-samples-filter](visiblesamples/closures.md#sym-captureresultwindow-captureresultview-visiblesamples-closure-result-stats-samples-filter-closure-sig1)
