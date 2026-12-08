<a id="sym-traycontroller-traycontroller-wirestatusitembutton-method-sig1"></a>
# `TrayController.wireStatusItemButton()`

**签名：** `private func wireStatusItemButton()`<br>
**源码：** [TrayController.swift:291–296](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L291-L296)

**职责：** 让左键切面板、右键显示菜单。
**状态 / 副作用：** 写 NSStatusBarButton target/action。
**边界：** button nil 时返回。

```mermaid
flowchart TD
    N0["取 button"]
    N1["设 target/action"]
    N2["设置左/右鼠标抬起事件"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[TrayController.init(settings:)](init-settings.md#sym-traycontroller-traycontroller-init-settings-initializer-sig1)
