<a id="sym-wizardwindow-wizardmodel-finish-method-sig1"></a>
# `WizardModel.finish(_:)`

**签名：** `private func finish(_ profile: DeviceProfile)`<br>
**源码：** [WizardWindow.swift:185–210](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L185-L210)

**职责：** 调用保存回调；成功时收尾任务并进入完成页，抛错时保留错误给界面。
**状态 / 副作用：** 源码可见写入/调用：error = &quot;设备密钥须为 24 位十六进制（12 字节）。&quot;；error = &quot;重新配对的目标是 \(target.mac)。要连接另一台充电器，请使用「添加设备」。&quot;；self.error = &quot;\(error)&quot
**边界：** guard profile.tokenBytes != nil else {；if let target, profile.mac != target.mac {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["验证 12 字节 token 与重配设备 MAC"]
    N1["调用 onDone"]
    N2["错误只发布 error"]
    N3["成功后取消任务、清 client/devices/token/error，记录配置路径并设 done/status"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[WizardModel.pick(_:)](pick.md#sym-wizardwindow-wizardmodel-pick-method-sig1)
- 调用者：[WizardModel.submitManual()](submitmanual.md#sym-wizardwindow-wizardmodel-submitmanual-method-sig1)
- 被调者：[WizardModel.cancelLogin()](cancellogin.md#sym-wizardwindow-wizardmodel-cancellogin-method-sig1)
- 被调者：[WizardModel.stopScan()](stopscan.md#sym-wizardwindow-wizardmodel-stopscan-method-sig1)

```mermaid
flowchart LR
    N0["WizardModel.pick(_:)"]
    N0 --> THIS
    N1["WizardModel.submitManual()"]
    N1 --> THIS
    N2["WizardModel.cancelLogin()"]
    THIS --> N2
    N3["WizardModel.stopScan()"]
    THIS --> N3
    THIS["WizardModel.finish(_:)"]
```
