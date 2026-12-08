<a id="sym-settingswindow-settingsmodel-setprotocol-port-cap-on-method-sig1"></a>
# `SettingsModel.setProtocol(port:cap:on:)`

**签名：** `func setProtocol(port: Int, cap: ProtocolCap, on: Bool)`<br>
**源码：** [SettingsWindow.swift:83–89](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L83-L89)

**职责：** 取得协议位掩码和能力位后按位设置或清除该位，再发送设备写入动作。
**状态 / 副作用：** 源码可见写入/调用：if let flags = settings.protocolFlags, let bit = cap.bit(port: port) {；let mask = UInt32(1) &lt;&lt; bit；settings.protocolFlags = on ? (flags | mask) : (flags &amp; ~mask)
**边界：** if let flags = settings.protocolFlags, let bit = cap.bit(port: port) {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L83–L89 顺序：<code>func setProtocol(port: Int, cap: ProtocolCap, on: Bool) {"]
    N1["if let flags = settings.protocolFlags, let bit = cap.bit(port: port) {"]
    N2["let mask = UInt32(1) &lt"]
    N3["&lt"]
    N4["bit"]
    N5["settings.protocolFlags = on ? (flags | mask) : (flags &amp"]
    N6["~mask)"]
    N7["onAction?(.protocolCap(port: port, cap: cap, on: on))</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
```

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
