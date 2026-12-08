<a id="sym-wizardwindow-wizardmodel-startscan-closure-scantask-task-closure-let-found-try-await-scanner-scan-timeout-6-closure-task-closure-sig1"></a>
# `task`

**源码：** [WizardWindow.swift:112–114](../../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L112-L114)
**触发：** 扫描 onUpdate 回调为当前列表创建 Task。<br>
**行为：** 确认回调所属 scanner 仍为当前实例后更新 nearby。
**捕获：** 捕获 list、scanner 与 WizardModel self。
