<a id="sym-wizardwindow-wizardview-chargers-getter-sig1"></a>
# `WizardView.chargers`

**签名：** `private var chargers: [BleFoundDevice] { get }`<br>
**源码：** [WizardWindow.swift:218–218](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L218-L218)

**职责：** 筛出附近广播中的酷态科充电器。
**结果：** [BleFoundDevice]；不抛错。

**流程：** 源码 L218–L218 顺序：<code>private var chargers: [BleFoundDevice] { model.nearby.filter(\.isCuktechCharger) }</code>。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。
