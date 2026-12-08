<a id="sym-chargersceneview-chargermetalview-init-initializer-sig1"></a>
# `ChargerMetalView.init()`

**签名：** `init()`<br>
**源码：** [ChargerSceneView.swift:188–236](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L188-L236)

**职责：** 初始化 MetalKit 视图、RealityKit 渲染器、相机、模型、照明和窗口通知。
**结果：** 完成后 renderer 可能为 nil；RealityKit/网格异常被 catch 并记录，构造器不抛错。
**状态 / 副作用：** 创建 GPU 资源、实体和三条通知订阅；失败时记录 NSLog 并置空 renderer。
**边界：** Renderer 或模型初始化 throws 时保留可降级视图。

```mermaid
flowchart TD
    N0["指定 MTL device 和像素格式"]
    N1["配置暂停/按需绘制"]
    N2["创建 renderer"]
    N3["追加机身和相机"]
    N4["buildDevice"]
    N5["建立环境贴图、方向光和点光"]
    N6["应用初始姿态"]
    N7["注册 App/window 通知"]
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
