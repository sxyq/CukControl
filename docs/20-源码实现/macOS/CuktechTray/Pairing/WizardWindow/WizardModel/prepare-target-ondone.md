<a id="sym-wizardwindow-wizardmodel-prepare-target-ondone-method-sig1"></a>
# `WizardModel.prepare(target:onDone:)`

**签名：** `func prepare(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void)`<br>
**源码：** [WizardWindow.swift:36–46](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L36-L46)

**职责：** 重置向导 step、状态、错误和设备列表；保存目标/完成回调并预填目标 MAC。
**结果：** Void)；throws 错误由调用者处理。
**状态 / 副作用：** 源码可见写入/调用：self.target = target；self.onDone = onDone；step = .welcome
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["源码 L36–L46 顺序：<code>func prepare(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -&gt"]
    N1["Void) {"]
    N2["self.target = target"]
    N3["self.onDone = onDone"]
    N4["…"]
    N5["manualMac = target?.mac ?? &quot"]
    N6["&quot"]
    N7["manualToken = &quot"]
    N8["&quot"]
    N9["</code>"]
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
