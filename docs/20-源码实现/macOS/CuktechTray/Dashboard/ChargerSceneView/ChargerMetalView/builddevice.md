<a id="sym-chargersceneview-chargermetalview-builddevice-method-sig1"></a>
# `ChargerMetalView.buildDevice()`

**签名：** `private func buildDevice() throws`<br>
**源码：** [ChargerSceneView.swift:520–610](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L520-L610)

**职责：** 用米制基础几何生成 AD1204U 机身、显示屏、折叠插脚、品牌文字和四接口。
**状态 / 副作用：** 向 charger 添加固定实体并写 portRims/screenTexture；失败时由 init 丢弃 renderer。
**边界：** 屏幕图 nil 时抛 CocoaError(.fileReadUnknown)；几何尺寸为源内固定值。

```mermaid
flowchart TD
    N0["创建多类材质"]
    N1["构造倒角机壳、端盖和屏幕边框"]
    N2["生成面板纹理"]
    N3["添加接缝、插脚、铭文、按键、接口板和逐口边框/腔体/插舌/标签"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[ChargerMetalView.init()](init.md#sym-chargersceneview-chargermetalview-init-initializer-sig1)
- 被调者：[PortData.portName(_:)](../../../../CuktechCore/Protocol/MIoT/MiotCodec/PortData/portname.md#sym-miotcodec-portdata-portname-method-sig1)
- 被调者：[ChargerMetalView.beveledPrism(width:height:depth:radius:bevel:openBottom:openFront:)](beveledprism-width-height-depth-radius-bevel-openbottom-openfront.md#sym-chargersceneview-chargermetalview-beveledprism-width-height-depth-radius-bevel-openbottom-openfront-method-sig1)
- 被调者：[ChargerMetalView.box(_:radius:at:material:)](box-radius-at-material.md#sym-chargersceneview-chargermetalview-box-radius-at-material-method-sig1)
- 被调者：[ChargerMetalView.face(width:height:radius:at:material:)](face-width-height-radius-at-material.md#sym-chargersceneview-chargermetalview-face-width-height-radius-at-material-method-sig1)
- 被调者：[ChargerMetalView.portOpening(width:height:usbA:)](portopening-width-height-usba.md#sym-chargersceneview-chargermetalview-portopening-width-height-usba-method-sig1)
- 被调者：[ChargerMetalView.portPlate(centers:)](portplate-centers.md#sym-chargersceneview-chargermetalview-portplate-centers-method-sig1)
- 被调者：[ChargerMetalView.text(_:size:color:)](text-size-color.md#sym-chargersceneview-chargermetalview-text-size-color-method-sig1)
- 被调者：[ChargerScreen.panelImage(for:)](../ChargerScreen/panelimage-for.md#sym-chargersceneview-chargerscreen-panelimage-for-method-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.init()"]
    N0 --> THIS
    N1["PortData.portName(_:)"]
    THIS --> N1
    N2["ChargerMetalView.beveledPrism(width:height:depth:radius:bevel:ope..."]
    THIS --> N2
    N3["ChargerMetalView.box(_:radius:at:material:)"]
    THIS --> N3
    N4["ChargerMetalView.face(width:height:radius:at:material:)"]
    THIS --> N4
    N5["ChargerMetalView.portOpening(width:height:usbA:)"]
    THIS --> N5
    N6["ChargerMetalView.portPlate(centers:)"]
    THIS --> N6
    N7["ChargerMetalView.text(_:size:color:)"]
    THIS --> N7
    N8["ChargerScreen.panelImage(for:)"]
    THIS --> N8
    THIS["ChargerMetalView.buildDevice()"]
```

**需求：** [R-16](../../../../../../10-需求/产品需求索引.md)
