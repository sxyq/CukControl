<a id="sym-wizardwindow-wizardmodel-beginlogin-closure-logintask-task-closure-sig1"></a>
# `logintask task`

**源码：** [WizardWindow.swift:63–98](../../../../../../../../../src/macos/Sources/CuktechTray/Pairing/WizardWindow.swift#L63-L98)
**触发：** 父方法完成状态初始化后创建并保存 Task。<br>
**行为：** 串起二维码申请、图像解码、扫码登录、设备列表读取及配对步骤更新。
**捕获：** 登录任务捕获 c、log 和 WizardModel self；扫描任务捕获 scanner 和 self。
