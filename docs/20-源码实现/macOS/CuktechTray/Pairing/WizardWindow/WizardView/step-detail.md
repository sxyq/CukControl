<a id="sym-wizardwindow-wizardview-step-detail-method-sig1"></a>
# `WizardView.step(_:_:detail:)`

**签名：** `private func step(_ number: String, _ title: String, detail: String) -> some View`<br>
**源码：** [WizardWindow.swift:394–403](../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L394-L403)

**职责：** 根据 number/title/detail 构造一条向导步骤说明。
**状态 / 副作用：** 无直接写入；读取或视图构造。
**边界：** 源码范围无独立条件分支。
**并发：** 同步执行；源码未标注 actor 隔离或并发任务。

## 闭包
- [hstack-alignment-top-spacing-14](step-detail/closures/hstack-alignment-top-spacing-14.md#sym-wizardwindow-wizardview-step-detail-closure-hstack-alignment-top-spacing-14-closure-sig1)

## 相关实现
- 调用者：[WizardView.welcome](welcome.md#sym-wizardwindow-wizardview-welcome-getter-sig1)
- 被调者：[WizardView.step(_:_:detail:).closure@hstack-alignment-top-spacing-14](step-detail/closures/hstack-alignment-top-spacing-14.md#sym-wizardwindow-wizardview-step-detail-closure-hstack-alignment-top-spacing-14-closure-sig1)
