# `WizardModel.beginLogin()` 的简单闭包

<a id="sym-wizardwindow-wizardmodel-beginlogin-closure-let-c-xiaomiclient-logger-closure-sig1"></a>
### `let c xiaomiclient logger`

**源码：** [WizardWindow.swift:60–60](../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L60-L60)
**触发：** XiaomiClient 输出诊断信息时调用 logger。<br>
**行为：** 把 XiaomiClient 的诊断行交给本地 LogFile 写入。
**捕获：** 捕获 LogFile 实例 log，并接收 line: String。
