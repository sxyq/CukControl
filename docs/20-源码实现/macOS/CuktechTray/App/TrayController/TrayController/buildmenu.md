<a id="sym-traycontroller-traycontroller-buildmenu-method-sig1"></a>
# `TrayController.buildMenu()`

**签名：** `private func buildMenu()`<br>
**源码：** [TrayController.swift:240–288](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L240-L288)

**职责：** 构造状态、设备、显示、更新、安装与退出菜单。
**状态 / 副作用：** 写 NSMenuItem! 属性并设置初值/子菜单关系。
**边界：** 右键菜单在状态栏点击时临时挂载。

```mermaid
flowchart TD
    N0["禁用自动启用"]
    N1["建状态行、面板/监测/设置/设备动作"]
    N2["建显示选项、日志/config、更新/登录项、安装、关于、退出"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[TrayController.init(settings:)](init-settings.md#sym-traycontroller-traycontroller-init-settings-initializer-sig1)
- 被调者：[TrayController.item(_:_:)](item.md#sym-traycontroller-traycontroller-item-method-sig1)
- 被调者：[TrayController.refreshLoginAtStartupItem()](refreshloginatstartupitem.md#sym-traycontroller-traycontroller-refreshloginatstartupitem-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.init(settings:)"]
    N0 --> THIS
    N1["TrayController.item(_:_:)"]
    THIS --> N1
    N2["TrayController.refreshLoginAtStartupItem()"]
    THIS --> N2
    THIS["TrayController.buildMenu()"]
```

**需求：** [R-01](../../../../../../10-需求/产品需求索引.md)
