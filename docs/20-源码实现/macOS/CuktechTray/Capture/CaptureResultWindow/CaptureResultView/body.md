<a id="sym-captureresultwindow-captureresultview-body-getter-sig1"></a>
# `CaptureResultView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [CaptureResultWindow.swift:42–71](../../../../../../../src/macos/Sources/CuktechTray/Capture/CaptureResultWindow.swift#L42-L71)

**职责：** 按可用尺寸构造详情页并切换曲线统计与读数表
**结果：** 返回 View

**流程：** 错误：无 / 无抛出
**状态 / 副作用：** 直接调用者/被调者=SwiftUI View.body 动态读取
**边界：** 副作用=创建视图

## 闭包
- [geometryreader](body/closures/geometryreader.md#sym-captureresultwindow-captureresultview-body-closure-geometryreader-closure-sig1)

## 相关实现
- 被调者：[CaptureResultView.body.closure@geometryreader](body/closures/geometryreader.md#sym-captureresultwindow-captureresultview-body-closure-geometryreader-closure-sig1)
- 被调者：[CaptureResultView.footer(compact:)](footer-compact.md#sym-captureresultwindow-captureresultview-footer-compact-method-sig1)
- 被调者：[CaptureResultView.header(compact:)](header-compact.md#sym-captureresultwindow-captureresultview-header-compact-method-sig1)
- 被调者：[CaptureResultView.sampleTable(compact:)](sampletable-compact.md#sym-captureresultwindow-captureresultview-sampletable-compact-method-sig1)

```mermaid
flowchart LR
    N0["CaptureResultView.footer(compact:)"]
    THIS --> N0
    N1["CaptureResultView.header(compact:)"]
    THIS --> N1
    N2["CaptureResultView.sampleTable(compact:)"]
    THIS --> N2
    THIS["CaptureResultView.body"]
```
