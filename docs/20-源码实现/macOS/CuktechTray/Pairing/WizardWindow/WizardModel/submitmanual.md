<a id="sym-wizardwindow-wizardmodel-submitmanual-method-sig1"></a>
# `WizardModel.submitManual()`

**签名：** `func submitManual()`<br>
**源码：** [WizardWindow.swift:147–154](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L147-L154)

**职责：** 规范化手动 MAC、裁剪 token 并交给 finish。
**状态 / 副作用：** 源码可见写入/调用：guard let mac = DeviceProfile.normalizedMac(manualMac) else {；error = &quot;MAC 要 6 段十六进制，例如 3C:CD:73:27:61:A0&quot;；let token = manualToken.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
**边界：** guard let mac = DeviceProfile.normalizedMac(manualMac) else {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L147–L154 顺序：<code>func submitManual() {"]
    N1["guard let mac = DeviceProfile.normalizedMac(manualMac) else {"]
    N2["error = &quot"]
    N3["MAC 要 6 段十六进制，例如 3C:CD:73:27:61:A0&quot"]
    N4["…"]
    N5["let token = manualToken.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()"]
    N6["finish(DeviceProfile(mac: mac, tokenHex: token))</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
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
    THIS["WizardModel.submitManual()"]
```
