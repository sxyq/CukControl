<a id="sym-traycontroller-traycontroller-didwake-method-sig1"></a>
# `TrayController.didWake()`

**签名：** `@objc private func didWake()`<br>
**源码：** [TrayController.swift:401–424](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L401-L424)

**职责：** 睡眠唤醒后重建 BLE 会话并恢复 schedule。
**状态 / 副作用：** 更新 lastWakeReconnect/wakeReconnectTask，串行蓝牙重连。
**边界：** 60 秒内唤醒忽略；睡眠时取消；session 被替换则跳过。
**并发：** MainActor Task；每步检查取消与 session 身份。

```mermaid
flowchart TD
    N0["60 秒节流"]
    N1["取消旧唤醒任务"]
    N2["suspend schedule"]
    N3["主 actor task 按字典顺序取 session"]
    N4["逐个 reconnectNow、取 snapshot、identity 对比后 apply"]
    N5["全部完成才 resume"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [wakereconnecttask-task](didwake/closures/wakereconnecttask-task.md#sym-traycontroller-traycontroller-didwake-closure-wakereconnecttask-task-closure-sig1)

## 相关实现
- 被调者：[TrayController.didWake().closure@wakereconnecttask-task](didwake/closures/wakereconnecttask-task.md#sym-traycontroller-traycontroller-didwake-closure-wakereconnecttask-task-closure-sig1)
