<a id="sym-panelview-panelcontroller-show-relativeto-method-sig1"></a>
# `PanelController.show(relativeTo:)`

**签名：** `func show(relativeTo button: NSStatusBarButton?)`<br>
**源码：** [PanelView.swift:552–564](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L552-L564)

**职责：** 延迟创建并呈现菜单栏 NSPopover。
**状态 / 副作用：** 创建/显示 popover 与 SwiftUI host window；设置 floating/normal。
**边界：** popover 只创建一次并复用。
**并发：** 主线程 AppKit UI。

```mermaid
flowchart TD
    N0["保存 button"]
    N1["popover nil 时创建并设 delegate/NSHostingController root PanelView"]
    N2["按 pinned 设 behavior"]
    N3["相对按钮弹出"]
    N4["设置窗口 level"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[PanelController.toggle(relativeTo:)](toggle-relativeto.md#sym-panelview-panelcontroller-toggle-relativeto-method-sig1)
