<a id="sym-captureresultwindow-captureresultview-selectedreadings-getter-sig1"></a>
# `CaptureResultView.selectedReadings`

**签名：** `private var selectedReadings: [CaptureSample] { get }`<br>
**源码：** [CaptureResultWindow.swift:31–33](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L31-L33)

**职责：** 从当前可见样本中取已选行
**结果：** 按 visibleSamples 当前排序保留选择的行

**流程：** 错误：无 / 无抛出
**状态 / 副作用：** 直接调用者/被调者=CaptureResultView.copiedReadings、sampleTable(compact:)
**边界：** 副作用=分配结果数组，不改选择集

## 闭包
[简单闭包锚点](selectedreadings/closures.md)

## 相关实现
- 被调者：[CaptureResultView.selectedReadings.closure@visiblesamples-filter](selectedreadings/closures.md#sym-captureresultwindow-captureresultview-selectedreadings-closure-visiblesamples-filter-closure-sig1)
