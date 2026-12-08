<a id="sym-traycontroller-traycontroller-willsleep-method-sig1"></a>
# `TrayController.willSleep()`

**签名：** `@objc private func willSleep()`<br>
**源码：** [TrayController.swift:426–431](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L426-L431)

**职责：** 睡眠时停掉定时及唤醒重连。
**状态 / 副作用：** 停止 timer/连接任务。
**边界：** 无活动任务时仍清空状态。

```mermaid
flowchart TD
    N0["清 lastWakeReconnect"]
    N1["取消并清 wakeReconnectTask"]
    N2["schedule.suspend"]
    N0 --> N1
    N1 --> N2
```
