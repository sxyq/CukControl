<a id="sym-traydevices-traycontroller-setscene-method-sig1"></a>
# `TrayController.setScene(_:)`

**签名：** `func setScene(_ mode: Int)`<br>
**源码：** [TrayDevices.swift:284–286](../../../../../../src/macos/Sources/CuktechTray/Devices/TrayDevices.swift#L284-L286)

**职责：** 将场景模式命令交给统一 control。

**流程：** 源码 L284–L286 顺序：<code>func setScene(_ mode: Int) {；control { try await $0.setSceneMode(mode) }</code>。
**状态 / 副作用：** 源码可见写入/调用：control { try await $0.setSceneMode(mode) }
**边界：** 源码范围无独立条件分支。
**并发：** 含异步 Task/await/队列操作；调度点见实现流程，运行时序未实测。

## 闭包
- [control](setscene/closures/control.md#sym-traydevices-traycontroller-setscene-closure-control-closure-sig1)

## 相关实现
- 被调者：[TrayController.setScene(_:).closure@control](setscene/closures/control.md#sym-traydevices-traycontroller-setscene-closure-control-closure-sig1)

**需求：** [R-07](../../../../../10-需求/产品需求索引.md)
