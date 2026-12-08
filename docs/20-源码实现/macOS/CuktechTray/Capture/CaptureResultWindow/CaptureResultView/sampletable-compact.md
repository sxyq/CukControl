<a id="sym-captureresultwindow-captureresultview-sampletable-compact-method-sig1"></a>
# `CaptureResultView.sampleTable(compact:)`

**签名：** `private func sampleTable(compact: Bool) -> some View`<br>
**源码：** [CaptureResultWindow.swift:125–193](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L125-L193)

**职责：** 构造状态筛选、排序选择表、复制行操作和样本计数
**结果：** 返回 View

**流程：** 错误：无 / 无抛出
**状态 / 副作用：** 输出筛选变化时清除选择
**边界：** 调用 visibleSamples、selectedReadings 逻辑、sampleNumber、copiedReadings

## 闭包
[简单闭包锚点](sampletable-compact/closures.md)
- [let-outputcount-result-stats-samples-reduce-into-0](sampletable-compact/closures/let-outputcount-result-stats-samples-reduce-into.md#sym-captureresultwindow-captureresultview-sampletable-compact-closure-let-outputcount-result-stats-samples-reduce-into-0-closure-sig1)
- [return-vstack-spacing-0](sampletable-compact/closures/return-vstack-spacing-0.md#sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-sig1)

## 相关实现
- 调用者：[CaptureResultView.body](body.md#sym-captureresultwindow-captureresultview-body-getter-sig1)
- 被调者：[CaptureResultView.sampleNumber(_:digits:)](samplenumber-digits.md#sym-captureresultwindow-captureresultview-samplenumber-digits-method-sig1)
- 被调者：[CaptureResultView.sampleTable(compact:).closure@let-outputcount-result-stats-samples-reduce-into-0](sampletable-compact/closures/let-outputcount-result-stats-samples-reduce-into.md#sym-captureresultwindow-captureresultview-sampletable-compact-closure-let-outputcount-result-stats-samples-reduce-into-0-closure-sig1)
- 被调者：[CaptureResultView.sampleTable(compact:).closure@let-selected-samples-filter](sampletable-compact/closures.md#sym-captureresultwindow-captureresultview-sampletable-compact-closure-let-selected-samples-filter-closure-sig1)
- 被调者：[CaptureResultView.sampleTable(compact:).closure@return-vstack-spacing-0](sampletable-compact/closures/return-vstack-spacing-0.md#sym-captureresultwindow-captureresultview-sampletable-compact-closure-return-vstack-spacing-0-closure-sig1)

```mermaid
flowchart LR
    N0["CaptureResultView.body"]
    N0 --> THIS
    N1["CaptureResultView.sampleNumber(_:digits:)"]
    THIS --> N1
    THIS["CaptureResultView.sampleTable(compact:)"]
```
