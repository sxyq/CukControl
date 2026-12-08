<a id="sym-wizardwindow-wizardcontroller-show-target-ondone-method-sig1"></a>
# `WizardController.show(target:onDone:)`

**签名：** `static func show(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void)`<br>
**源码：** [WizardWindow.swift:413–415](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L413-L415)

**职责：** 取得共享控制器并交给实例呈现目标设备及完成回调。
**结果：** Void)；throws 错误由调用者处理。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L413–L415 顺序：<code>static func show(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt"]
    N1["Void) {"]
    N2["shared.present(target: target, onDone: onDone)</code>"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[TrayController.showWizard(for:)](../../../Devices/TrayDevices/showwizard-for.md#sym-traydevices-traycontroller-showwizard-for-method-sig1)
- 被调者：[WizardController.present(target:onDone:)](present-target-ondone.md#sym-wizardwindow-wizardcontroller-present-target-ondone-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.showWizard(for:)"]
    N0 --> THIS
    N1["WizardController.present(target:onDone:)"]
    THIS --> N1
    THIS["WizardController.show(target:onDone:)"]
```
