<a id="sym-settingswindow-settingsmodel-setusblowcurrent-method-sig1"></a>
# `SettingsModel.setUSBLowCurrent(_:)`

**签名：** `func setUSBLowCurrent(_ on: Bool)`<br>
**源码：** [SettingsWindow.swift:72–75](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L72-L75)

**职责：** 先更新本机 settings.usbALowCurrent，再发送设备写入动作。
**状态 / 副作用：** 源码可见写入/调用：settings.usbALowCurrent = on
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L72–L75 顺序：<code>func setUSBLowCurrent(_ on: Bool) {"]
    N1["settings.usbALowCurrent = on"]
    N2["onAction?(.usbALowCurrent(on))</code>"]
    N0 --> N1
    N1 --> N2
```

**需求：** [R-08](../../../../../../10-需求/产品需求索引.md)
