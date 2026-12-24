<a id="sym-chargersceneview-chargermetalview-init-initializer-sig1"></a>
# `ChargerMetalView.init()`

**签名：** `init()`<br>
**源码：** [ChargerSceneView.swift:561–618](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L561-L618)

**职责：** 初始化 MetalKit 视图、RealityKit 渲染器、相机、模型、固定照明和窗口通知，并启动环境光异步生成。
**结果：** renderer 或模型初始化失败时记录并置空 renderer；环境资源处于 loading 时视图仍可用。
**状态 / 副作用：** 使用一个系统默认 MTLDevice、保留 4X MSAA、设置 `framebufferOnly=true`；模型与纹理缓冲同步创建，EnvironmentResource 由 MainActor 任务异步创建。
**边界：** renderer／模型失败或环境资源失败时才进入三维不可用路径；loading 不触发永久降级。

```mermaid
flowchart TD
    N0["创建默认 MTL device 与像素格式"]
    N1["配置暂停/按需绘制"]
    N2["创建 renderer"]
    N3["追加机身和相机"]
    N4["buildDevice 与 sRGB 混合缓冲"]
    N5["配置方向光和点光"]
    N6["应用初始姿态并注册通知"]
    N7["启动带代次的环境光任务"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
    N5 --> N6
    N6 --> N7
```

## 相关实现
- 调用者：[ChargerMetalView.init(coder:)](init-coder.md#sym-chargersceneview-chargermetalview-init-coder-initializer-sig1)
- 被调者：[ChargerMetalView.applyPose()](applypose.md#sym-chargersceneview-chargermetalview-applypose-method-sig1)
- 被调者：[ChargerMetalView.buildDevice()](builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
- 被调者：`startEnvironmentInitialization()`；MainActor 异步创建环境资源，成功后请求首帧。
- 被调者：[ChargerMetalView.init(coder:)](init-coder.md#sym-chargersceneview-chargermetalview-init-coder-initializer-sig1)
- 被调者：[ChargerMetalView.studioLight()](studiolight.md#sym-chargersceneview-chargermetalview-studiolight-method-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.init(coder:)"]
    N0 --> THIS
    N1["ChargerMetalView.applyPose()"]
    THIS --> N1
    N2["ChargerMetalView.buildDevice()"]
    THIS --> N2
    N3["ChargerMetalView.init(coder:)"]
    THIS --> N3
    N4["ChargerMetalView.studioLight()"]
    THIS --> N4
    THIS["ChargerMetalView.init()"]
```
