<a id="sym-traycontroller-traycontroller-refreshdevicemenu-method-sig1"></a>
# `TrayController.refreshDeviceMenu()`

**签名：** `private func refreshDeviceMenu()`<br>
**源码：** [TrayController.swift:321–342](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L321-L342)

**职责：** 刷新设备子菜单及活动设备动作。
**状态 / 副作用：** 重建 NSMenu 并改 deviceMenuItem.title/submenu。
**边界：** 无活动设备时不显示活动设备操作。

```mermaid
flowchart TD
    N0["逐设备生成启停/连接摘要项"]
    N1["选中项打勾"]
    N2["有活动设备时追加重配、改名、启停、忘记"]
    N3["最后追加添加设备并设 submenu"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
[简单闭包锚点](refreshdevicemenu/closures.md)

## 相关实现
- 调用者：[TrayController.statusItemClicked()](statusitemclicked.md#sym-traycontroller-traycontroller-statusitemclicked-method-sig1)
- 被调者：[TrayController.item(_:_:)](item.md#sym-traycontroller-traycontroller-item-method-sig1)
- 被调者：[TrayController.refreshDeviceMenu().closure@let-summary-profile-enabled-devices-profile-id-flatmap](refreshdevicemenu/closures.md#sym-traycontroller-traycontroller-refreshdevicemenu-closure-let-summary-profile-enabled-devices-profile-id-flatmap-closure-sig1)
- 被调者：[TrayController.selectMenuDevice(_:)](selectmenudevice.md#sym-traycontroller-traycontroller-selectmenudevice-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.statusItemClicked()"]
    N0 --> THIS
    N1["TrayController.item(_:_:)"]
    THIS --> N1
    N2["TrayController.selectMenuDevice(_:)"]
    THIS --> N2
    THIS["TrayController.refreshDeviceMenu()"]
```
