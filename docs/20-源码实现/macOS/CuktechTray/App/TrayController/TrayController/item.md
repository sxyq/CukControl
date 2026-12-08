<a id="sym-traycontroller-traycontroller-item-method-sig1"></a>
# `TrayController.item(_:_:)`

**签名：** `private func item(_ title: String, _ action: Selector) -> NSMenuItem`<br>
**源码：** [TrayController.swift:315–319](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L315-L319)

**职责：** 创建 target 指向本 controller 的菜单项。
**结果：** NSMenuItem。

**流程：** 构造 item；target=self。
**状态 / 副作用：** 创建菜单对象。
**边界：** action selector 由调用点提供。

## 相关实现
- 调用者：[TrayController.buildMenu()](buildmenu.md#sym-traycontroller-traycontroller-buildmenu-method-sig1)
- 调用者：[TrayController.refreshDeviceMenu()](refreshdevicemenu.md#sym-traycontroller-traycontroller-refreshdevicemenu-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.buildMenu()"]
    N0 --> THIS
    N1["TrayController.refreshDeviceMenu()"]
    N1 --> THIS
    THIS["TrayController.item(_:_:)"]
```
