<a id="sym-aboutwindow-aboutcontroller-show-method-sig1"></a>
# `AboutController.show()`

**签名：** `func show()`<br>
**源码：** [AboutWindow.swift:320–333](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L320-L333)

**职责：** 显示或复用 About 窗口。
**状态 / 副作用：** 保留用户拖动位置；不主动发网络请求。
**边界：** checking 状态由 reset 保留。
**并发：** AppKit 主线程窗口动作；controller 为 static shared。

```mermaid
flowchart TD
    N0["判断首次创建"]
    N1["makeWindow 或复用"]
    N2["model.reset"]
    N3["首次居中"]
    N4["置前、激活"]
    N5["fitWindow(false)"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 被调者：[AboutController.fitWindow(animated:)](fitwindow-animated.md#sym-aboutwindow-aboutcontroller-fitwindow-animated-method-sig1)
- 被调者：[AboutController.makeWindow()](makewindow.md#sym-aboutwindow-aboutcontroller-makewindow-method-sig1)

```mermaid
flowchart LR
    N0["AboutController.fitWindow(animated:)"]
    THIS --> N0
    N1["AboutController.makeWindow()"]
    THIS --> N1
    THIS["AboutController.show()"]
```
