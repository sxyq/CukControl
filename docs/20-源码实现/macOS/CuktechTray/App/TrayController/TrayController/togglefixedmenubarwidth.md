<a id="sym-traycontroller-traycontroller-togglefixedmenubarwidth-method-sig1"></a>
# `TrayController.toggleFixedMenuBarWidth()`

**签名：** `@objc private func toggleFixedMenuBarWidth()`<br>
**源码：** [TrayController.swift:380–387](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L380-L387)

**职责：** 切换 58 点固定宽度。
**状态 / 副作用：** 配置、菜单和日志更新。
**边界：** 保存失败不应用新值。
**并发：** 主线程。

```mermaid
flowchart TD
    N0["持久化翻转"]
    N1["改勾选"]
    N2["重算长度与标题"]
    N3["写日志"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [do-try-savesettings](togglefixedmenubarwidth/closures/do-try-savesettings.md#sym-traycontroller-traycontroller-togglefixedmenubarwidth-closure-do-try-savesettings-closure-sig1)

## 相关实现
- 被调者：[TrayController.applyStatusItemLength()](applystatusitemlength.md#sym-traycontroller-traycontroller-applystatusitemlength-method-sig1)
- 被调者：[TrayController.presentAlert(title:text:)](presentalert-title-text.md#sym-traycontroller-traycontroller-presentalert-title-text-method-sig1)
- 被调者：[TrayController.toggleFixedMenuBarWidth().closure@do-try-savesettings](togglefixedmenubarwidth/closures/do-try-savesettings.md#sym-traycontroller-traycontroller-togglefixedmenubarwidth-closure-do-try-savesettings-closure-sig1)
- 被调者：[TrayController.updateTitle(force:)](updatetitle-force.md#sym-traycontroller-traycontroller-updatetitle-force-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.applyStatusItemLength()"]
    THIS --> N0
    N1["TrayController.presentAlert(title:text:)"]
    THIS --> N1
    N2["TrayController.updateTitle(force:)"]
    THIS --> N2
    THIS["TrayController.toggleFixedMenuBarWidth()"]
```
