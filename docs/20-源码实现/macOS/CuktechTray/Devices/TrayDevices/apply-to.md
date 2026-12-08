<a id="sym-traydevices-traycontroller-apply-to-method-sig1"></a>
# `TrayController.apply(_:to:)`

**签名：** `func apply(_ snap: DeviceSnapshot, to device: TrayDevice)`<br>
**源码：** [TrayDevices.swift:229–249](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L229-L249)

**职责：** 忽略相同快照；更新历史和状态；连接变化同步选项、设置绑定和时钟。
**状态 / 副作用：** 源码可见写入/调用：let old = device.snapshot；device.snapshot = snap；if PanelModel.isPresenting { panel.model.snapshot = snap }
**边界：** guard old != snap else { return }；if old.at != snap.at || old.connected != snap.connected {；if old.connected != snap.connected {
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
