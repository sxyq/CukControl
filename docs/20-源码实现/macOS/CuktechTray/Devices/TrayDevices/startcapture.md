<a id="sym-traydevices-traycontroller-startcapture-method-sig1"></a>
# `TrayController.startCapture(_:)`

**签名：** `func startCapture(_ port: Int)`<br>
**源码：** [TrayDevices.swift:321–378](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L321-L378)

**职责：** 建立采集 ID 和初态，协调 DeviceSession 回调、记录归档和结果窗口。
**状态 / 副作用：** 源码可见写入/调用：guard let device = activeDevice, let session = device.session,；let id = UUID()；let profile = device.profile
**边界：** guard let device = activeDevice, let session = device.session,；guard let owner = self, let captureDevice = device else { return }；guard let self, let device, device.captureID == id else { return }
**并发：** 含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。

```mermaid
flowchart TD
    N0["校验已连接且无 capture"]
    N1["建立 UUID/初态并发布"]
    N2["启动 session.startCapture"]
    N3["更新/结束回调回 MainActor 校验 ID"]
    N4["结束时补设备信息、保存记录、清状态并可显示结果"]
    N5["核对启动结果和 session 身份"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [task](startcapture/closures/task.md#sym-traydevices-traycontroller-startcapture-closure-task-closure-sig1)

## 相关实现
- 被调者：[TrayController.clearCapture(_:id:)](clearcapture-id.md#sym-traydevices-traycontroller-clearcapture-id-method-sig1)
- 被调者：[TrayController.publishCapture(_:)](publishcapture.md#sym-traydevices-traycontroller-publishcapture-method-sig1)
- 被调者：[TrayController.startCapture(_:).closure@task](startcapture/closures/task.md#sym-traydevices-traycontroller-startcapture-closure-task-closure-sig1)

```mermaid
flowchart LR
    N0["TrayController.clearCapture(_:id:)"]
    THIS --> N0
    N1["TrayController.publishCapture(_:)"]
    THIS --> N1
    THIS["TrayController.startCapture(_:)"]
```

**需求：** [R-11](../../../../../10-需求/产品需求索引.md)
