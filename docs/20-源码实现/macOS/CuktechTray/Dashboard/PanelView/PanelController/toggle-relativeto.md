<a id="sym-panelview-panelcontroller-toggle-relativeto-method-sig1"></a>
# `PanelController.toggle(relativeTo:)`

**签名：** `func toggle(relativeTo button: NSStatusBarButton?)`<br>
**源码：** [PanelView.swift:549–551](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/PanelView.swift#L549-L551)

**职责：** 切换弹出面板开/关。
**状态 / 副作用：** 操作 NSPopover 显示状态。
**边界：** button nil 时 show 不创建窗口。

```mermaid
flowchart TD
    A[toggle(relativeTo:)] --> B{popover 已显示}
    B -->|是| C[close]
    B -->|否| D[show]
    D --> E{状态栏 button 存在}
    E -->|否| R[返回]
    E -->|是| F{popover 已创建}
    F -->|否| G[创建 NSPopover 并挂载 PanelView]
    F -->|是| H[复用现有 popover]
    G --> I[按 pinned 设置 behavior 并显示]
    H --> I
    I --> J[按 alwaysOnTop 设置窗口 level]
```

## 相关实现
- 被调者：[PanelController.close()](close.md#sym-panelview-panelcontroller-close-method-sig1)
- 被调者：[PanelController.show(relativeTo:)](show-relativeto.md#sym-panelview-panelcontroller-show-relativeto-method-sig1)

```mermaid
flowchart LR
    N0["PanelController.close()"]
    THIS --> N0
    N1["PanelController.show(relativeTo:)"]
    THIS --> N1
    THIS["PanelController.toggle(relativeTo:)"]
```
