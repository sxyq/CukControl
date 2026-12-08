<a id="sym-wizardwindow-wizardmodel-startscan-closure-scantask-task-closure-let-found-try-await-scanner-scan-timeout-6-closure-sig1"></a>
# `let found try await scanner scan timeout 6`

**源码：** [WizardWindow.swift:111–115](../../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L111-L115)
**触发：** BleScanner 发现设备或列表变化时调用 onUpdate。<br>
**行为：** 接收 BleScanner 的设备列表更新，并切换到主 actor 发布。
**捕获：** list: [BleFoundDevice]、本次 scanner 和 WizardModel self。
**子闭包：** [task](t-scanner-scan-timeout-6-task.md#sym-wizardwindow-wizardmodel-startscan-closure-scantask-task-closure-let-found-try-await-scanner-scan-timeout-6-closure-task-closure-sig1)
