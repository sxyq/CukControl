<a id="sym-traycontroller-traycontroller-refreshmenustatus-method-sig1"></a>
# `TrayController.refreshMenuStatus()`

**签名：** `func refreshMenuStatus()`<br>
**源码：** [TrayController.swift:216–225](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L216-L225)

**职责：** 同步右键菜单顶部活动设备状态。

**流程：** 无活动设备写「还没配对」；在线用 headline，离线优先展示 error，否则 status。
**状态 / 副作用：** 写 statusLineItem.title。
**边界：** 无 active 时不读取快照文本。
**并发：** UI 主线程。

## 闭包
[简单闭包锚点](refreshmenustatus/closures.md)

## 相关实现
- 调用者：[TrayController.afterUpdateCheck(_:automatically:)](afterupdatecheck-automatically.md#sym-traycontroller-traycontroller-afterupdatecheck-automatically-method-sig1)
- 调用者：[TrayController.offerUpdate(_:)](offerupdate.md#sym-traycontroller-traycontroller-offerupdate-method-sig1)
- 调用者：[TrayController.showScheduleFeedback(_:)](showschedulefeedback.md#sym-traycontroller-traycontroller-showschedulefeedback-method-sig1)
- 被调者：[TrayController.refreshMenuStatus().closure@snapshot-error-map](refreshmenustatus/closures.md#sym-traycontroller-traycontroller-refreshmenustatus-closure-snapshot-error-map-closure-sig1)

```mermaid
flowchart LR
    N0["TrayController.afterUpdateCheck(_:automatically:)"]
    N0 --> THIS
    N1["TrayController.offerUpdate(_:)"]
    N1 --> THIS
    N2["TrayController.showScheduleFeedback(_:)"]
    N2 --> THIS
    THIS["TrayController.refreshMenuStatus()"]
```
