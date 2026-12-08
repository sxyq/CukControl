<a id="sym-traycontroller-traycontroller-refreshloginatstartupitem-method-sig1"></a>
# `TrayController.refreshLoginAtStartupItem()`

**签名：** `private func refreshLoginAtStartupItem()`<br>
**源码：** [TrayController.swift:565–568](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L565-L568)

**职责：** 同步登录启动菜单项的可用性和勾选。

**流程：** 仅 bundle 等于 destination 时启用；status 为 enabled 时勾选。
**状态 / 副作用：** 改菜单项 enabled/state。
**边界：** 其他 app 路径禁用该项；requiresApproval 显示为 off。

## 相关实现
- 调用者：[TrayController.buildMenu()](buildmenu.md#sym-traycontroller-traycontroller-buildmenu-method-sig1)
- 调用者：[TrayController.installApp()](installapp.md#sym-traycontroller-traycontroller-installapp-method-sig1)
- 调用者：[TrayController.toggleLoginAtStartup()](toggleloginatstartup.md#sym-traycontroller-traycontroller-toggleloginatstartup-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.buildMenu()"]
    N0 --> THIS
    N1["TrayController.installApp()"]
    N1 --> THIS
    N2["TrayController.toggleLoginAtStartup()"]
    N2 --> THIS
    THIS["TrayController.refreshLoginAtStartupItem()"]
```
