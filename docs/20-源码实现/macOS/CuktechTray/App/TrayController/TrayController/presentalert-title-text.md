<a id="sym-traycontroller-traycontroller-presentalert-title-text-method-sig1"></a>
# `TrayController.presentAlert(title:text:)`

**签名：** `private func presentAlert(title: String, text: String)`<br>
**源码：** [TrayController.swift:547–554](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L547-L554)

**职责：** 呈现单按钮提示并激活 App。

**流程：** 建 NSAlert、设文案/按钮、activate、runModal。
**状态 / 副作用：** 激活应用并阻塞当前线程至关闭。
**边界：** 单按钮「知道了」。
**并发：** 需 UI 主线程。

## 相关实现
- 调用者：[TrayController.afterUpdateCheck(_:automatically:)](afterupdatecheck-automatically.md#sym-traycontroller-traycontroller-afterupdatecheck-automatically-method-sig1)
- 调用者：[TrayController.installApp()](installapp.md#sym-traycontroller-traycontroller-installapp-method-sig1)
- 调用者：[TrayController.offerUpdate(_:)](offerupdate.md#sym-traycontroller-traycontroller-offerupdate-method-sig1)
- 调用者：[TrayController.toggleAlwaysOnTop()](togglealwaysontop.md#sym-traycontroller-traycontroller-togglealwaysontop-method-sig1)
- 调用者：[TrayController.toggleCheckUpdatesOnStart()](togglecheckupdatesonstart.md#sym-traycontroller-traycontroller-togglecheckupdatesonstart-method-sig1)
- 调用者：[TrayController.toggleFixedMenuBarWidth()](togglefixedmenubarwidth.md#sym-traycontroller-traycontroller-togglefixedmenubarwidth-method-sig1)
- 调用者：[TrayController.toggleLoginAtStartup()](toggleloginatstartup.md#sym-traycontroller-traycontroller-toggleloginatstartup-method-sig1)
- 调用者：[TrayController.toggleWatts()](togglewatts.md#sym-traycontroller-traycontroller-togglewatts-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.afterUpdateCheck(_:automatically:)"]
    N0 --> THIS
    N1["TrayController.installApp()"]
    N1 --> THIS
    N2["TrayController.offerUpdate(_:)"]
    N2 --> THIS
    N3["TrayController.toggleAlwaysOnTop()"]
    N3 --> THIS
    N4["TrayController.toggleCheckUpdatesOnStart()"]
    N4 --> THIS
    N5["TrayController.toggleFixedMenuBarWidth()"]
    N5 --> THIS
    N6["TrayController.toggleLoginAtStartup()"]
    N6 --> THIS
    N7["TrayController.toggleWatts()"]
    N7 --> THIS
    THIS["TrayController.presentAlert(title:text:)"]
```
