<a id="sym-wizardwindow-wizardmodel-startscan-closure-scantask-task-closure-sig1"></a>
# `scantask task`

**源码：** [WizardWindow.swift:109–127](../../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L109-L127)
**触发：** 父方法完成状态初始化后创建并保存 Task。<br>
**行为：** 运行六秒附近设备扫描，发布扫描结果并收尾扫描状态。
**捕获：** 登录任务捕获 c、log 和 WizardModel self；扫描任务捕获 scanner 和 self。
**子闭包：** [let-found-try-await-scanner-scan-timeout-6](scantask-task-let-found-try-await-scan.md#sym-wizardwindow-wizardmodel-startscan-closure-scantask-task-closure-let-found-try-await-scanner-scan-timeout-6-closure-sig1)
