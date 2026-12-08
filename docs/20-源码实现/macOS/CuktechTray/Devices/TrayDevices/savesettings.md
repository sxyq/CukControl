<a id="sym-traydevices-traycontroller-savesettings-method-sig1"></a>
# `TrayController.saveSettings(_:)`

**签名：** `func saveSettings(_ change: (inout AppSettings) -> Void) throws`<br>
**源码：** [TrayDevices.swift:33–38](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L33-L38)

**职责：** 复制 settings、执行变更闭包并先写盘，成功后替换控制器状态。
**结果：** Void；`updated.save()` 的错误向调用者抛出；仅写盘成功后才替换 `settings`。
**状态 / 副作用：** 源码可见写入/调用：var updated = settings；try updated.save()；settings = updated
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L33–L38 顺序：<code>func saveSettings(_ change: (inout AppSettings) -&gt"]
    N1["Void) throws {"]
    N2["var updated = settings"]
    N3["change(&amp"]
    N4["updated)"]
    N5["try updated.save()"]
    N6["settings = updated</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```
