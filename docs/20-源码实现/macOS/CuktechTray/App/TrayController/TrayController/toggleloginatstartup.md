<a id="sym-traycontroller-traycontroller-toggleloginatstartup-method-sig1"></a>
# `TrayController.toggleLoginAtStartup()`

**签名：** `@objc private func toggleLoginAtStartup()`<br>
**源码：** [TrayController.swift:570–580](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L570-L580)

**职责：** 通过 ServiceManagement 注册或取消主应用登录项。
**状态 / 副作用：** 委托 macOS 改登录项注册。
**边界：** 系统审批与启动时机由 macOS 决定。

```mermaid
flowchart TD
    N0["取 mainApp service"]
    N1["enabled 则 unregister，否则 register"]
    N2["刷新菜单状态"]
    N3["requiresApproval 时打开系统登录项设置"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 被调者：[TrayController.presentAlert(title:text:)](presentalert-title-text.md#sym-traycontroller-traycontroller-presentalert-title-text-method-sig1)
- 被调者：[TrayController.refreshLoginAtStartupItem()](refreshloginatstartupitem.md#sym-traycontroller-traycontroller-refreshloginatstartupitem-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.presentAlert(title:text:)"]
    THIS --> N0
    N1["TrayController.refreshLoginAtStartupItem()"]
    THIS --> N1
    THIS["TrayController.toggleLoginAtStartup()"]
```

**需求：** [R-13](../../../../../../10-需求/产品需求索引.md)
