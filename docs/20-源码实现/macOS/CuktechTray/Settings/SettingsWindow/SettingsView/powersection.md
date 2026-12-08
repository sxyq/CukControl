<a id="sym-settingswindow-settingsview-powersection-getter-sig1"></a>
# `SettingsView.powerSection`

**签名：** `private var powerSection: some View { get }`<br>
**源码：** [SettingsWindow.swift:253–285](../../../../../../../src/macos/Sources/CuktechTray/Settings/SettingsWindow.swift#L253-L285)

**职责：** 组合 USB-A 小电流开关与四个端口各自支持的快充协议开关。
**状态 / 副作用：** 源码可见写入/调用：model.setUSBLowCurrent($0)；let on = s.protocolOn(cap, port: port)；model.setProtocol(port: port, cap: cap, on: !(on ?? false))
**边界：** switchRow(&quot;USB-A 小电流&quot;, hint: &quot;给耳机、手表这类要小电流的设备供电&quot;,
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [section](powersection/closures/section.md#sym-settingswindow-settingsview-powersection-closure-section-closure-sig1)

## 相关实现
- 被调者：[ProtocolCap.available(onPort:)](../../../../CuktechCore/Device/DeviceSettings/ProtocolCap/available-onport.md#sym-devicesettings-protocolcap-available-onport-method-sig1)
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[SettingsView.chip(_:on:enabled:action:)](chip-on-enabled-action.md#sym-settingswindow-settingsview-chip-on-enabled-action-method-sig1)
- 被调者：[SettingsView.powerSection.closure@section](powersection/closures/section.md#sym-settingswindow-settingsview-powersection-closure-section-closure-sig1)
- 被调者：[SettingsView.section](section.md#sym-settingswindow-settingsview-section-method-sig1)
- 被调者：[SettingsView.switchRow(_:hint:value:enabled:set:)](switchrow-hint-value-enabled-set.md#sym-settingswindow-settingsview-switchrow-hint-value-enabled-set-method-sig1)

```mermaid
flowchart LR
    N0["ProtocolCap.available(onPort:)"]
    THIS --> N0
    N1["PortData.portName(_:)"]
    THIS --> N1
    N2["SettingsView.chip(_:on:enabled:action:)"]
    THIS --> N2
    N3["SettingsView.section"]
    THIS --> N3
    N4["SettingsView.switchRow(_:hint:value:enabled:set:)"]
    THIS --> N4
    THIS["SettingsView.powerSection"]
```
