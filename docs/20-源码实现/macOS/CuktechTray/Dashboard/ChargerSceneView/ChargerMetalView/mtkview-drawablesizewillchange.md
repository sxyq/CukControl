<a id="sym-chargersceneview-chargermetalview-mtkview-drawablesizewillchange-method-sig1"></a>
# `ChargerMetalView.mtkView(_:drawableSizeWillChange:)`

**签名：** `func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize)`<br>
**源码：** [ChargerSceneView.swift:1073–1080](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L1073-L1080)

**职责：** drawable 尺寸变化时调整相机距离以维持设备画面比例。

**流程：** 尺寸为正且变化时更新 viewport、相机适配和投影，再 requestFrame。
**状态 / 副作用：** 同步相机与端口引线投影并请求绘制。
**边界：** 非正尺寸或同一显示周期重复尺寸直接返回。

## 相关实现
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
