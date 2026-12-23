<a id="sym-chargersceneview-chargerscreen-image-for-transparent-method-sig1"></a>
# `ChargerScreen.image(for:transparent:)`

**签名：** `static func image(for snapshot: DeviceSnapshot, transparent: Bool = false) -> CGImage?`<br>
**源码：** [ChargerSceneView.swift:97–152](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L97-L152)

**职责：** 绘制 480×720 设备屏幕图层，供平面图和模型贴图使用。
**结果：** CGImage?；图像创建失败时为 nil，不抛错。
**状态 / 副作用：** 只写入新图像上下文，无文件与设备状态变更。
**边界：** 字体名 DINCondensed-Bold 不存在时用系统粗体；transparent 时不画黑底和渐变。

```mermaid
flowchart TD
    N0["调用 values"]
    N1["创建 NSImage 绘制回调"]
    N2["画总读数、品牌、四端口卡片和状态"]
    N3["不透明模式叠加渐变"]
    N4["转换 CGImage"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
- [let-image-nsimage-size-nssize-width-480-height-720-flipped-false](image-for-transparent/closures/let-image-nsimage-size-nssize-width-480-height-7.md#sym-chargersceneview-chargerscreen-image-for-transparent-closure-let-image-nsimage-size-nssize-width-480-height-720-flipped-false-closure-sig1)

## 相关实现
- 调用者：[ChargerScreen.panelImage(for:)](panelimage-for.md#sym-chargersceneview-chargerscreen-panelimage-for-method-sig1)
- 调用者：[ClassicDeviceView.screenImage(for:context:)](../../DeviceEntityView/ClassicDeviceView/screenimage-for-context.md#sym-deviceentityview-classicdeviceview-screenimage-for-context-method-sig1)
- 被调者：[ChargerScreen.image(for:transparent:).closure@let-image-nsimage-size-nssize-width-480-height-720-flipped-false](image-for-transparent/closures/let-image-nsimage-size-nssize-width-480-height-7.md#sym-chargersceneview-chargerscreen-image-for-transparent-closure-let-image-nsimage-size-nssize-width-480-height-720-flipped-false-closure-sig1)
- 被调者：[ChargerScreen.values(for:)](values-for.md#sym-chargersceneview-chargerscreen-values-for-method-sig1)

```mermaid
flowchart LR
    N0["ChargerScreen.panelImage(for:)"]
    N0 --> THIS
    N1["ClassicDeviceView.screenImage(for:context:)"]
    N1 --> THIS
    N2["ChargerScreen.values(for:)"]
    THIS --> N2
    THIS["ChargerScreen.image(for:transparent:)"]
```
