<a id="sym-wizardwindow-wizardcontroller-present-target-ondone-method-sig1"></a>
# `WizardController.present(target:onDone:)`

**签名：** `private func present(target: DeviceProfile?, onDone: @escaping (DeviceProfile) throws -> Void)`<br>
**源码：** [WizardWindow.swift:421–446](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L421-L446)

**职责：** 复用或创建窗口，更新模型目标/回调后显示向导。
**结果：** Void)；throws 错误由调用者处理。
**状态 / 副作用：** 源码可见写入/调用：if let win = window, win.isVisible {；model.onDone = onDone；let m = model
**边界：** if let win = window, win.isVisible {；if model.target?.id != target?.id {
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

```mermaid
flowchart TD
    N0["可见且目标变化时 close、prepare、scan"]
    N1["目标相同只替换 onDone"]
    N2["置前并激活后返回"]
    N3["无可见窗口时 prepare/scan、安装弱引用 onClose，创建或复用 NSWindow、替换 rootView、居中并激活"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [m-onclose](present-target-ondone/closures/m-onclose.md#sym-wizardwindow-wizardcontroller-present-target-ondone-closure-m-onclose-closure-sig1)

## 相关实现
- 调用者：[WizardController.show(target:onDone:)](show-target-ondone.md#sym-wizardwindow-wizardcontroller-show-target-ondone-method-sig1)
- 被调者：[WizardController.makeWindow()](makewindow.md#sym-wizardwindow-wizardcontroller-makewindow-method-sig1)
- 被调者：[WizardController.present(target:onDone:).closure@m-onclose](present-target-ondone/closures/m-onclose.md#sym-wizardwindow-wizardcontroller-present-target-ondone-closure-m-onclose-closure-sig1)

```mermaid
flowchart LR
    N0["WizardController.show(target:onDone:)"]
    N0 --> THIS
    N1["WizardController.makeWindow()"]
    THIS --> N1
    THIS["WizardController.present(target:onDone:)"]
```
