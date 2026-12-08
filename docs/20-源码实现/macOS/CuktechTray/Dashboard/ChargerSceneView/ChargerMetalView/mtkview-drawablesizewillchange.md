<a id="sym-chargersceneview-chargermetalview-mtkview-drawablesizewillchange-method-sig1"></a>
# `ChargerMetalView.mtkView(_:drawableSizeWillChange:)`

**签名：** `func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize)`<br>
**源码：** [ChargerSceneView.swift:402–406](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L402-L406)

**职责：** drawable 尺寸变化时调整相机距离以维持设备画面比例。

**流程：** 尺寸为正时按宽高比设置 camera.position.z，再 requestFrame。
**状态 / 副作用：** 修改 camera.position 并请求绘制。
**边界：** 非正尺寸直接返回；高度分母至少为 1。

## 相关实现
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
