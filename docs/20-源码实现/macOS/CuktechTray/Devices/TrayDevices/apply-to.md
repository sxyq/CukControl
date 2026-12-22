<a id="sym-traydevices-traycontroller-apply-to-method-sig1"></a>
# `TrayController.apply(_:to:)`

**签名：** `func apply(_ snap: DeviceSnapshot, to device: TrayDevice)`<br>
**源码：** [TrayDevices.swift:237–254](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L237-L254)

**职责：** 忽略相同快照，更新设备和状态栏；仅监测窗或弹出面板可见且面板快照变化时发布 SwiftUI 状态。
**状态 / 副作用：** BLE 读数及历史继续更新；无可见面板时不触发 PanelModel.snapshot 的 SwiftUI 更新。
**边界：** 变化快照始终保存设备状态；仅可见面板且面板快照不同时发布 SwiftUI 更新。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["比较新旧快照"]
    N1["变化时写 snapshot，时间/连接变化时追加 history"]
    N2["连接变化刷新选择/设置并 step schedule"]
    N3["总功率变化更新标题"]
    N4["活动设备变化同步菜单和面板"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[TrayController.boot(_:)](boot.md#sym-traydevices-traycontroller-boot-method-sig1)
- 调用者：[TrayController.control(pending:confirmed:_:)](control-pending-confirmed.md#sym-traydevices-traycontroller-control-pending-confirmed-method-sig1)
- 被调者：[TrayController.publishChoices()](publishchoices.md#sym-traydevices-traycontroller-publishchoices-method-sig1)
- 被调者：[TrayController.updateSettingsConnection(_:)](updatesettingsconnection.md#sym-traydevices-traycontroller-updatesettingsconnection-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.boot(_:)"]
    N0 --> THIS
    N1["TrayController.control(pending:confirmed:_:)"]
    N1 --> THIS
    N2["TrayController.publishChoices()"]
    THIS --> N2
    N3["TrayController.updateSettingsConnection(_:)"]
    THIS --> N3
    THIS["TrayController.apply(_:to:)"]
```

**需求：** [R-05](../../../../../10-需求/产品需求索引.md)
