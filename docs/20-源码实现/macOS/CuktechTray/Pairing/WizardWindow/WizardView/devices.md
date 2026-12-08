<a id="sym-wizardwindow-wizardview-devices-getter-sig1"></a>
# `WizardView.devices`

**签名：** `private var devices: some View { get }`<br>
**源码：** [WizardWindow.swift:360–383](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L360-L383)

**职责：** 展示米家账号酷态科设备；无 token 时禁用选择，保留附近扫描列表。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** if model.devices.filter(\.isCuktech).isEmpty {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [vstack-alignment-leading-spacing-14](devices/closures/vstack-alignment-leading-spacing-14.md#sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-sig1)

## 相关实现
- 被调者：[WizardView.devices.closure@vstack-alignment-leading-spacing-14](devices/closures/vstack-alignment-leading-spacing-14.md#sym-wizardwindow-wizardview-devices-closure-vstack-alignment-leading-spacing-14-closure-sig1)
