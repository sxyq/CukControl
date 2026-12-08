<a id="sym-traydevices-traycontroller-publishcapture-method-sig1"></a>
# `TrayController.publishCapture(_:)`

**签名：** `private func publishCapture(_ device: TrayDevice)`<br>
**源码：** [TrayDevices.swift:389–394](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L389-L394)

**职责：** 仅向活动设备面板发布采集统计、开始时间与端口。
**状态 / 副作用：** 源码可见写入/调用：panel.model.captureStats = device.captureStats；panel.model.captureStartedAt = device.captureStartedAt；panel.model.capturePort = device.capturePort
**边界：** guard device === activeDevice else { return }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L389–L394 顺序：<code>private func publishCapture(_ device: TrayDevice) {"]
    N1["guard device === activeDevice else { return }"]
    N2["panel.model.captureStats = device.captureStats"]
    N3["panel.model.captureStartedAt = device.captureStartedAt"]
    N4["panel.model.capturePort = device.capturePort</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[TrayController.clearCapture(_:id:)](clearcapture-id.md#sym-traydevices-traycontroller-clearcapture-id-method-sig1)
- 调用者：[TrayController.startCapture(_:)](startcapture.md#sym-traydevices-traycontroller-startcapture-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.clearCapture(_:id:)"]
    N0 --> THIS
    N1["TrayController.startCapture(_:)"]
    N1 --> THIS
    THIS["TrayController.publishCapture(_:)"]
```

**需求：** [R-11](../../../../../10-需求/产品需求索引.md)
