<a id="sym-aboutwindow-aboutview-statusrow-getter-sig1"></a>
# `AboutView.statusRow`

**签名：** `private var statusRow: some View { get }`<br>
**源码：** [AboutWindow.swift:237–278](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L237-L278)

**职责：** 按查询状态展示进度、版本、失败文字及安装按钮。
**结果：** SwiftUI View；安装错误以 NSAlert 显示。
**状态 / 副作用：** 安装按钮改局部状态并启下载，失败时复位并呈现 NSError。
**边界：** idle/checking 共用进度分支；page URL 缺失时不绘制链接。
**并发：** 下载在 Task 中异步运行；视图离开不显式取消。

```mermaid
flowchart TD
    N0["switch State"]
    N1["newer 分支显示版本和安装动作"]
    N2["可用 pageURL 时显示说明链接"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [hstack-spacing-6](statusrow/closures/hstack-spacing-6.md#sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-6-closure-sig1)
- [hstack-spacing-8](statusrow/closures/hstack-spacing-8.md#sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-8-closure-sig1)

## 相关实现
- 被调者：[AboutView.label(_:color:)](label-color.md#sym-aboutwindow-aboutview-label-color-method-sig1)
- 被调者：[AboutView.pill(_:prominent:_:)](pill-prominent.md#sym-aboutwindow-aboutview-pill-prominent-method-sig1)
- 被调者：[AboutView.statusRow.closure@hstack-spacing-6](statusrow/closures/hstack-spacing-6.md#sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-6-closure-sig1)
- 被调者：[AboutView.statusRow.closure@hstack-spacing-8](statusrow/closures/hstack-spacing-8.md#sym-aboutwindow-aboutview-statusrow-closure-hstack-spacing-8-closure-sig1)
- 被调者：[CukControlUpdater.downloadAndInstall(_:)](../../../App/CukControlUpdater/CukControlUpdater/downloadandinstall.md#sym-cukcontrolupdater-cukcontrolupdater-downloadandinstall-method-sig1)

```mermaid
flowchart LR
    N0["AboutView.label(_:color:)"]
    THIS --> N0
    N1["AboutView.pill(_:prominent:_:)"]
    THIS --> N1
    N2["CukControlUpdater.downloadAndInstall(_:)"]
    THIS --> N2
    THIS["AboutView.statusRow"]
```
