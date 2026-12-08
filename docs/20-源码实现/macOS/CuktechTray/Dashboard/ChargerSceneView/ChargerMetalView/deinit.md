<a id="sym-chargersceneview-chargermetalview-deinit-deinitializer-sig1"></a>
# `ChargerMetalView.deinit`

**签名：** `deinit`<br>
**源码：** [ChargerSceneView.swift:239–239](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L239-L239)

**职责：** 移除对象注册的 NotificationCenter 观察者。
**结果：** Void；无错误。

**流程：** 调用 NotificationCenter.default.removeObserver(self)。
**状态 / 副作用：** 解除通知订阅。
**边界：** 只移除 self 的观察项。
