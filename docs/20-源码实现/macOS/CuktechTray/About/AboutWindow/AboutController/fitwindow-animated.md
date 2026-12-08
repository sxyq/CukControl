<a id="sym-aboutwindow-aboutcontroller-fitwindow-animated-method-sig1"></a>
# `AboutController.fitWindow(animated:)`

**签名：** `private func fitWindow(animated: Bool)`<br>
**源码：** [AboutWindow.swift:373–383](../../../../../../../src/macos/Sources/CuktechTray/About/AboutWindow.swift#L373-L383)

**职责：** 令窗口高度贴合内容且保持顶边位置。
**状态 / 副作用：** 改变窗口 frame。
**边界：** 高度 ≤1 或变化 ≤0.5 不处理。
**并发：** 要求窗口与 host 同时存活；由主线程 show/队列闭包调用。

```mermaid
flowchart TD
    N0["取得 win/host"]
    N1["布局"]
    N2["读 fitting 高度"]
    N3["过滤无效或微小差异"]
    N4["按左上锚点重设 380 宽窗口"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[AboutController.makeWindow()](makewindow.md#sym-aboutwindow-aboutcontroller-makewindow-method-sig1)
- 调用者：[AboutController.show()](show.md#sym-aboutwindow-aboutcontroller-show-method-sig1)

```mermaid
flowchart LR
    N0["AboutController.makeWindow()"]
    N0 --> THIS
    N1["AboutController.show()"]
    N1 --> THIS
    THIS["AboutController.fitWindow(animated:)"]
```
