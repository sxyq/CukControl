<a id="sym-wizardwindow-wizardmodel-pick-method-sig1"></a>
# `WizardModel.pick(_:)`

**签名：** `func pick(_ device: MiDevice)`<br>
**源码：** [WizardWindow.swift:134–145](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L134-L145)

**职责：** 校验账号设备 token 长度和规范化 MAC；通过后构造 DeviceProfile 并交给 finish。
**状态 / 副作用：** 源码可见写入/调用：guard let token = device.tokenHex, token.count == 24 else {；error = &quot;这台设备没拿到 12 字节 token（\(device.tokenSource.isEmpty ? &quot;云端无&quot; : device.tokenSource)），换一台试，或者退回手动填。&quot;；guard let address = DeviceProfile.normalizedMac(device.mac) else {
**边界：** guard let token = device.tokenHex, token.count == 24 else {；guard let address = DeviceProfile.normalizedMac(device.mac) else {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L134–L145 顺序：<code>func pick(_ device: MiDevice) {"]
    N1["guard let token = device.tokenHex, token.count == 24 else {"]
    N2["error = &quot"]
    N3["这台设备没拿到 12 字节 token（\(device.tokenSource.isEmpty ? &quot"]
    N4["云端无&quot"]
    N5[": device.tokenSource)），换一台试，或者退回手动填"]
    N6["&quot"]
    N7["…"]
    N8["return"]
    N9["finish(DeviceProfile(mac: address, tokenHex: token, name: device.name))</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
    N7 --> N8
    N8 --> N9
```

## 相关实现
- 被调者：[WizardModel.finish(_:)](finish.md#sym-wizardwindow-wizardmodel-finish-method-sig1)
- 被调者：[DeviceProfile.normalizedMac(_:)](../../../Settings/AppSettings/DeviceProfile/normalizedmac.md#sym-appsettings-deviceprofile-normalizedmac-method-sig1)

```mermaid
flowchart LR
    N0["WizardModel.finish(_:)"]
    THIS --> N0
    N1["DeviceProfile.normalizedMac(_:)"]
    THIS --> N1
    THIS["WizardModel.pick(_:)"]
```

**需求：** [R-02](../../../../../../10-需求/产品需求索引.md)
