<a id="sym-chargersceneview-chargermetalview-builddevice-method-sig1"></a>
# `ChargerMetalView.buildDevice()`

**签名：** `private func buildDevice() throws`<br>
**源码：** [ChargerSceneView.swift:1598–1714](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L1598-L1714)

**职责：** 创建带端面 UV 动态纹理的连续外壳网格，并添加估算的折叠插脚、品牌文字和四个端口组件。
**状态 / 副作用：** 向 charger 添加实体并写 portRims/screenTexture；一次建立匹配屏幕图尺寸的 sRGB 混合缓冲；网格通过弱缓存供仍在显示的窗口共用。
**边界：** 屏幕图 nil 时抛 CocoaError(.fileReadUnknown)；外形尺寸引用公开报告值，细部尺寸标为估算。

```mermaid
flowchart TD
    N0["创建材质并生成面板纹理"]
    N1["将纹理映射至 ChargerMeshBuilder 外壳端面"]
    N2["添加连续外壳网格"]
    N3["添加分界、插脚、铭文、按键和逐口边框/腔体/插舌/标签"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[ChargerMetalView.init()](init.md#sym-chargersceneview-chargermetalview-init-initializer-sig1)
- 被调者：[ChargerMeshBuilder.body()](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerMeshBuilder.swift)
- 被调者：[ChargerMeshBuilder.portOpening(for:)](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerMeshBuilder.swift)
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[ChargerMetalView.box(_:radius:at:material:)](box-radius-at-material.md#sym-chargersceneview-chargermetalview-box-radius-at-material-method-sig1)
- 被调者：[ChargerMetalView.face(width:height:radius:at:material:)](face-width-height-radius-at-material.md#sym-chargersceneview-chargermetalview-face-width-height-radius-at-material-method-sig1)
- 被调者：[ChargerMetalView.text(_:size:color:)](text-size-color.md#sym-chargersceneview-chargermetalview-text-size-color-method-sig1)
- 被调者：[ChargerScreen.panelImage(for:)](../ChargerScreen/panelimage-for.md#sym-chargersceneview-chargerscreen-panelimage-for-method-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.init()"]
    N0 --> THIS
    N1["PortData.portName(_:)"]
    THIS --> N1
    N2["ChargerMeshBuilder.body()"]
    THIS --> N2
    N3["ChargerMetalView.box(_:radius:at:material:)"]
    THIS --> N3
    N4["ChargerMetalView.face(width:height:radius:at:material:)"]
    THIS --> N4
    N5["ChargerMeshBuilder.portOpening(for:)"]
    THIS --> N5
    N6["ChargerMetalView.text(_:size:color:)"]
    THIS --> N6
    N7["ChargerScreen.panelImage(for:)"]
    THIS --> N7
    THIS["ChargerMetalView.buildDevice()"]
```

**需求：** [R-16](../../../../../../10-需求/产品需求索引.md)
