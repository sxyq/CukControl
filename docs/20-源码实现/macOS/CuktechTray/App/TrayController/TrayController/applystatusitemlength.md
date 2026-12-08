<a id="sym-traycontroller-traycontroller-applystatusitemlength-method-sig1"></a>
# `TrayController.applyStatusItemLength()`

**签名：** `private func applyStatusItemLength()`<br>
**源码：** [TrayController.swift:133–136](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L133-L136)

**职责：** 按设置决定状态栏格宽。

**流程：** 两项均 true 时设 58 点，否则 NSStatusItem.variableLength。
**状态 / 副作用：** 改菜单栏布局。
**边界：** 图标模式不固定宽度。
**并发：** AppKit 主线程动作。

## 相关实现
- 调用者：[TrayController.init(settings:)](init-settings.md#sym-traycontroller-traycontroller-init-settings-initializer-sig1)
- 调用者：[TrayController.toggleFixedMenuBarWidth()](togglefixedmenubarwidth.md#sym-traycontroller-traycontroller-togglefixedmenubarwidth-method-sig1)
- 调用者：[TrayController.toggleWatts()](togglewatts.md#sym-traycontroller-traycontroller-togglewatts-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.init(settings:)"]
    N0 --> THIS
    N1["TrayController.toggleFixedMenuBarWidth()"]
    N1 --> THIS
    N2["TrayController.toggleWatts()"]
    N2 --> THIS
    THIS["TrayController.applyStatusItemLength()"]
```
