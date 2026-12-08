<a id="sym-traycontroller-traycontroller-togglewatts-method-sig1"></a>
# `TrayController.toggleWatts()`

**签名：** `@objc private func toggleWatts()`<br>
**源码：** [TrayController.swift:370–377](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L370-L377)

**职责：** 切换菜单栏数字/图标展示。
**状态 / 副作用：** 写 config.json 与 status item。
**边界：** 保存失败时 UI 不更新。
**并发：** 主线程。

```mermaid
flowchart TD
    N0["saveSettings 翻转 flag"]
    N1["更新勾选"]
    N2["重算长度"]
    N3["强制重画"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [do-try-savesettings](togglewatts/closures/do-try-savesettings.md#sym-traycontroller-traycontroller-togglewatts-closure-do-try-savesettings-closure-sig1)

## 相关实现
- 被调者：[TrayController.applyStatusItemLength()](applystatusitemlength.md#sym-traycontroller-traycontroller-applystatusitemlength-method-sig1)
- 被调者：[TrayController.presentAlert(title:text:)](presentalert-title-text.md#sym-traycontroller-traycontroller-presentalert-title-text-method-sig1)
- 被调者：[TrayController.toggleWatts().closure@do-try-savesettings](togglewatts/closures/do-try-savesettings.md#sym-traycontroller-traycontroller-togglewatts-closure-do-try-savesettings-closure-sig1)
- 被调者：[TrayController.updateTitle(force:)](updatetitle-force.md#sym-traycontroller-traycontroller-updatetitle-force-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.applyStatusItemLength()"]
    THIS --> N0
    N1["TrayController.presentAlert(title:text:)"]
    THIS --> N1
    N2["TrayController.updateTitle(force:)"]
    THIS --> N2
    THIS["TrayController.toggleWatts()"]
```
