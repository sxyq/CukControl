<a id="sym-traydevices-traycontroller-control-pending-confirmed-method-sig1"></a>
# `TrayController.control(pending:confirmed:_:)`

**签名：** `private func control(pending: String? = nil, confirmed: String? = nil, _ command: @escaping (DeviceSession) async throws -> Void)`<br>
**源码：** [TrayDevices.swift:288–319](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L288-L319)

**职责：** 校验活动会话后乐观设 busy；异步执行命令、回读并按会话身份提交结果。
**结果：** Void)；throws 错误由调用者处理。
**状态 / 副作用：** 源码可见写入/调用：private func control(pending: String? = nil, confirmed: String? = nil,；guard let device = activeDevice, let session = device.session,；device.busy = true
**边界：** guard let device = activeDevice, let session = device.session,；guard device.session === session else { return }；guard device.session === session else { return }
**并发：** 含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。

```mermaid
flowchart TD
    N0["验证设备/session/connected/busy"]
    N1["先发布 busy 和 pending"]
    N2["MainActor Task 执行 command 并回读 snapshot"]
    N3["同会话时 apply/confirmed"]
    N4["catch 写错误/日志"]
    N5["末尾清 busy 并同步活动面板"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [task](control-pending-confirmed/closures/task.md#sym-traydevices-traycontroller-control-pending-confirmed-closure-task-closure-sig1)

## 相关实现
- 调用者：[TrayController.setPort(_:_:)](setport.md#sym-traydevices-traycontroller-setport-method-sig1)
- 被调者：[TrayController.apply(_:to:)](apply-to.md#sym-traydevices-traycontroller-apply-to-method-sig1)
- 被调者：[TrayController.control(pending:confirmed:_:).closure@task](control-pending-confirmed/closures/task.md#sym-traydevices-traycontroller-control-pending-confirmed-closure-task-closure-sig1)

```mermaid
flowchart LR
    N0["TrayController.setPort(_:_:)"]
    N0 --> THIS
    N1["TrayController.apply(_:to:)"]
    THIS --> N1
    THIS["TrayController.control(pending:confirmed:_:)"]
```
