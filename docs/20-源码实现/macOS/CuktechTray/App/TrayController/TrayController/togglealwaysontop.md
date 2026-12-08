<a id="sym-traycontroller-traycontroller-togglealwaysontop-method-sig1"></a>
# `TrayController.toggleAlwaysOnTop()`

**签名：** `@objc private func toggleAlwaysOnTop()`<br>
**源码：** [TrayController.swift:391–397](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L391-L397)

**职责：** 切换功率面板层级。
**状态 / 副作用：** 改 config 与窗口 level。
**边界：** 仅保存成功才更改 panel。
**并发：** 主线程。

```mermaid
flowchart TD
    N0["持久化翻转"]
    N1["更新勾选"]
    N2["调用 panel.setAlwaysOnTop"]
    N3["记录日志"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [do-try-savesettings](togglealwaysontop/closures/do-try-savesettings.md#sym-traycontroller-traycontroller-togglealwaysontop-closure-do-try-savesettings-closure-sig1)

## 相关实现
- 被调者：[TrayController.presentAlert(title:text:)](presentalert-title-text.md#sym-traycontroller-traycontroller-presentalert-title-text-method-sig1)
- 被调者：[TrayController.toggleAlwaysOnTop().closure@do-try-savesettings](togglealwaysontop/closures/do-try-savesettings.md#sym-traycontroller-traycontroller-togglealwaysontop-closure-do-try-savesettings-closure-sig1)
