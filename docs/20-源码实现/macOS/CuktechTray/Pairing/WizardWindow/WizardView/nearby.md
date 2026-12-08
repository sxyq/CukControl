<a id="sym-wizardwindow-wizardview-nearby-getter-sig1"></a>
# `WizardView.nearby`

**签名：** `private var nearby: some View { get }`<br>
**源码：** [WizardWindow.swift:301–328](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L301-L328)

**职责：** 显示扫描/错误/空状态或附近设备广播，并提供重扫。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** if model.scanning { ProgressView().controlSize(.small) }；if chargers.isEmpty {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [vstack-alignment-leading-spacing-13](nearby/closures/vstack-alignment-leading-spacing-13.md#sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-sig1)

## 相关实现
- 被调者：[WizardView.nearby.closure@vstack-alignment-leading-spacing-13](nearby/closures/vstack-alignment-leading-spacing-13.md#sym-wizardwindow-wizardview-nearby-closure-vstack-alignment-leading-spacing-13-closure-sig1)
