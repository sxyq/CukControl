<a id="sym-chargersceneview-chargermetalview-redisplay-method-sig1"></a>
# `ChargerMetalView.redisplay(_:)`

**签名：** `@objc private func redisplay(_ notification: Notification)`<br>
**源码：** [ChargerSceneView.swift:408–417](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L408-L417)

**职责：** 应用活跃/失活或窗口遮挡变化时停止无效动画并请求可见帧。

**流程：** 应用不活跃或窗口不可见时暂停、清 motion、释放 drawables；应用重新激活或通知对象为当前窗口时 requestFrame。
**状态 / 副作用：** 改 isPaused、motion 和 drawable 状态。
**边界：** 只对应用激活通知或当前窗口对象请求绘制。

## 相关实现
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
