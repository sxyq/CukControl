<a id="sym-traydevices-traycontroller-clearcapture-id-method-sig1"></a>
# `TrayController.clearCapture(_:id:)`

**签名：** `private func clearCapture(_ device: TrayDevice, id: UUID)`<br>
**源码：** [TrayDevices.swift:380–387](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L380-L387)

**职责：** 仅清理 ID 匹配的采集状态并同步活动设备。
**状态 / 副作用：** 源码可见写入/调用：device.captureID = nil；device.capturePort = nil；device.captureStats = nil
**边界：** guard device.captureID == id else { return }
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L380–L387 顺序：<code>private func clearCapture(_ device: TrayDevice, id: UUID) {"]
    N1["guard device.captureID == id else { return }"]
    N2["device.captureID = nil"]
    N3["…"]
    N4["device.captureStartedAt = nil"]
    N5["publishCapture(device)</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 相关实现
- 调用者：[TrayController.startCapture(_:)](startcapture.md#sym-traydevices-traycontroller-startcapture-method-sig1)
- 被调者：[TrayController.publishCapture(_:)](publishcapture.md#sym-traydevices-traycontroller-publishcapture-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.startCapture(_:)"]
    N0 --> THIS
    N1["TrayController.publishCapture(_:)"]
    THIS --> N1
    THIS["TrayController.clearCapture(_:id:)"]
```
