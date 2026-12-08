<a id="sym-wizardwindow-wizardmodel-rescan-method-sig1"></a>
# `WizardModel.rescan()`

**签名：** `func rescan()`<br>
**源码：** [WizardWindow.swift:130–132](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L130-L132)

**职责：** 复用 startScan 启动附近 BLE 扫描。

**流程：** 源码 L130–L132 顺序：<code>func rescan() {；startScan()</code>。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 相关实现
- 被调者：[WizardModel.startScan()](startscan.md#sym-wizardwindow-wizardmodel-startscan-method-sig1)
