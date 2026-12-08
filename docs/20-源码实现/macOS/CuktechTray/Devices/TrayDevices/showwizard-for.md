<a id="sym-traydevices-traycontroller-showwizard-for-method-sig1"></a>
# `TrayController.showWizard(for:)`

**签名：** `func showWizard(for target: TrayDevice?)`<br>
**源码：** [TrayDevices.swift:134–153](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L134-L153)

**职责：** 展示配对窗口；完成回调保留已有启用/名称/peripheralId 后替换资料并重启。
**状态 / 副作用：** 源码可见写入/调用：let profile = target?.profile；let existing = self.devices[incoming.id]；var updated = incoming
**边界：** guard let self else { return }；if let existing {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L134–L153 顺序：<code>func showWizard(for target: TrayDevice?) {"]
    N1["let profile = target?.profile"]
    N2["WizardController.show(target: profile) { [weak self] incoming in"]
    N3["…"]
    N4["self.boot(device)"]
    N5["self.showSelection()</code>"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [wizardcontroller-show-target-profile](showwizard-for/closures/wizardcontroller-show-target-profile.md#sym-traydevices-traycontroller-showwizard-for-closure-wizardcontroller-show-target-profile-closure-sig1)

## 相关实现
- 调用者：[TrayController.showWizardIfNeeded()](showwizardifneeded.md#sym-traydevices-traycontroller-showwizardifneeded-method-sig1)
- 被调者：[TrayController.boot(_:)](boot.md#sym-traydevices-traycontroller-boot-method-sig1)
- 被调者：[TrayController.showSelection()](showselection.md#sym-traydevices-traycontroller-showselection-method-sig1)
- 被调者：[TrayController.showWizard(for:).closure@wizardcontroller-show-target-profile](showwizard-for/closures/wizardcontroller-show-target-profile.md#sym-traydevices-traycontroller-showwizard-for-closure-wizardcontroller-show-target-profile-closure-sig1)
- 被调者：[TrayController.stop(_:)](stop.md#sym-traydevices-traycontroller-stop-method-sig1)
- 被调者：[TrayController.storeProfile(_:select:)](storeprofile-select.md#sym-traydevices-traycontroller-storeprofile-select-method-sig1)
- 被调者：[WizardController.show(target:onDone:)](../../Pairing/WizardWindow/WizardController/show-target-ondone.md#sym-wizardwindow-wizardcontroller-show-target-ondone-method-sig1)

```mermaid
flowchart LR
    N0["TrayController.showWizardIfNeeded()"]
    N0 --> THIS
    N1["TrayController.boot(_:)"]
    THIS --> N1
    N2["TrayController.showSelection()"]
    THIS --> N2
    N3["TrayController.stop(_:)"]
    THIS --> N3
    N4["TrayController.storeProfile(_:select:)"]
    THIS --> N4
    N5["WizardController.show(target:onDone:)"]
    THIS --> N5
    THIS["TrayController.showWizard(for:)"]
```
