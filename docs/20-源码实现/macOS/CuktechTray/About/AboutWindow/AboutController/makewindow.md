<a id="sym-aboutwindow-aboutcontroller-makewindow-method-sig1"></a>
# `AboutController.makeWindow()`

**签名：** `private func makeWindow() -> NSWindow`<br>
**源码：** [AboutWindow.swift:335–367](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L335-L367)

**职责：** 创建可复用 About NSWindow。
**结果：** NSWindow；不抛错。
**状态 / 副作用：** 写 window/hosting/stateObserver；Combine sink 持续到 controller 释放。
**边界：** fitting 高度由当前 SwiftUI 内容决定。
**并发：** AppKit 主线程；闭包弱捕获 controller，另以 DispatchQueue.main.async 延后一轮。

```mermaid
flowchart TD
    N0["创建 FirstMouseHostingView"]
    N1["先算 fittingSize"]
    N2["建透明标题栏浮动窗并设 delegate/host"]
    N3["订阅 model.$state，变化后排主队列拟合窗口"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [sink](makewindow/closures/sink.md#sym-aboutwindow-aboutcontroller-makewindow-closure-sink-closure-sig1)

## 相关实现
- 调用者：[AboutController.show()](show.md#sym-aboutwindow-aboutcontroller-show-method-sig1)
- 被调者：[AboutController.fitWindow(animated:)](fitwindow-animated.md#sym-aboutwindow-aboutcontroller-fitwindow-animated-method-sig1)
- 被调者：[AboutController.makeWindow().closure@sink](makewindow/closures/sink.md#sym-aboutwindow-aboutcontroller-makewindow-closure-sink-closure-sig1)

```mermaid
flowchart LR
    N0["AboutController.show()"]
    N0 --> THIS
    N1["AboutController.fitWindow(animated:)"]
    THIS --> N1
    THIS["AboutController.makeWindow()"]
```
