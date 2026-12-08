<a id="sym-captureresultwindow-captureresultview-header-compact-method-sig1"></a>
# `CaptureResultView.header(compact:)`

**签名：** `private func header(compact: Bool) -> some View`<br>
**源码：** [CaptureResultWindow.swift:73–112](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L73-L112)

**职责：** 构造记录标题、日期、结束原因、指标及内容切换器
**结果：** 返回 View

**流程：** 错误：无 / 无抛出
**状态 / 副作用：** 直接调用者/被调者=CaptureResultView.body
**边界：** 副作用=无

## 闭包
- [vstack-alignment-leading-spacing-compact-12-20](header-compact/closures/vstack-alignment-leading-spacing-compact-12-20.md#sym-captureresultwindow-captureresultview-header-compact-closure-vstack-alignment-leading-spacing-compact-12-20-closure-sig1)

## 相关实现
- 调用者：[CaptureResultView.body](body.md#sym-captureresultwindow-captureresultview-body-getter-sig1)
- 被调者：[CaptureResultView.header(compact:).closure@vstack-alignment-leading-spacing-compact-12-20](header-compact/closures/vstack-alignment-leading-spacing-compact-12-20.md#sym-captureresultwindow-captureresultview-header-compact-closure-vstack-alignment-leading-spacing-compact-12-20-closure-sig1)
- 被调者：[CaptureResultView.summaryMetric(_:value:unit:)](summarymetric-value-unit.md#sym-captureresultwindow-captureresultview-summarymetric-value-unit-method-sig1)

```mermaid
flowchart LR
    N0["CaptureResultView.body"]
    N0 --> THIS
    N1["CaptureResultView.summaryMetric(_:value:unit:)"]
    THIS --> N1
    THIS["CaptureResultView.header(compact:)"]
```
