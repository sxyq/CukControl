<a id="sym-traydevices-devicechoice-status-getter-sig1"></a>
# `DeviceChoice.status`

**签名：** `var status: String { get }`<br>
**源码：** [TrayDevices.swift:9–9](../../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L9-L9)

**职责：** 按 connected 优先、再看 profile.enabled 生成连接状态文案。
**结果：** String；不抛错。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L9–L9 顺序：<code>var status: String { connected ? &quot"]
    N1["已连接&quot"]
    N2[": profile.enabled ? &quot"]
    N3["未连接&quot"]
    N4[": &quot"]
    N5["已停用&quot"]
    N6["}</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
```
