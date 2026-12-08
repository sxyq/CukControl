<a id="sym-traycontroller-traycontroller-openlog-method-sig1"></a>
# `TrayController.openLog()`

**签名：** `@objc private func openLog()`<br>
**源码：** [TrayController.swift:440–446](../../../../../../../src/macos/Sources/CuktechTray/App/TrayController.swift#L440-L446)

**职责：** 用系统默认应用打开 tray.log。

**流程：** 若文件不存在创建空文件；open URL。
**状态 / 副作用：** 可能创建日志文件并请求打开。
**边界：** 日志目录创建由 LogFile 写入负责；此处仅建文件。
**并发：** 主线程同步动作。
