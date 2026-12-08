<a id="sym-wizardwindow-wizardcontroller-makewindow-method-sig1"></a>
# `WizardController.makeWindow()`

**签名：** `private func makeWindow() -> NSWindow`<br>
**源码：** [WizardWindow.swift:448–461](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L448-L461)

**职责：** 创建并配置配对向导 NSWindow 与 SwiftUI 内容。
**结果：** NSWindow；不抛错。
**状态 / 副作用：** 源码可见写入/调用：let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 580),；win.title = &quot;\(BuildInfo.appName) · 连接充电器&quot;；win.delegate = self
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L448–L461 顺序：<code>private func makeWindow() -&gt"]
    N1["NSWindow {"]
    N2["let win = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 480, height: 580)"]
    N3["styleMask: [.titled, .closable, .fullSizeContentView]"]
    N4["…"]
    N5["win.collectionBehavior = [.moveToActiveSpace]"]
    N6["return win</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```

## 相关实现
- 调用者：[WizardController.present(target:onDone:)](present-target-ondone.md#sym-wizardwindow-wizardcontroller-present-target-ondone-method-sig1)
