<a id="sym-chargersceneview-chargerscreen-panelimage-for-method-sig1"></a>
# `ChargerScreen.panelImage(for:)`

**签名：** `static func panelImage(for snapshot: DeviceSnapshot) -> CGImage?`<br>
**源码：** [ChargerSceneView.swift:99–113](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L99-L113)

**职责：** 将屏幕图缩放并放置到机身显示区域，作为三维玻璃材质纹理。
**结果：** CGImage?；底层 image 返回 nil 时为 nil。
**状态 / 副作用：** 分配两张图像对象，不改快照。
**边界：** 屏幕图片生成失败即返回 nil。

```mermaid
flowchart TD
    N0["生成透明屏幕图"]
    N1["按设备尺寸/像素每米创建黑色面板图"]
    N2["将屏幕图绘入指定矩形并转 CGImage"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [let-image-nsimage-size-nssize-width-480-height-panelheight-pixelspermeter-flipped-false](panelimage-for/closures/let-image-nsimage-size-nssize-width-480-height-p.md#sym-chargersceneview-chargerscreen-panelimage-for-closure-let-image-nsimage-size-nssize-width-480-height-panelheight-pixelspermeter-flipped-false-closure-sig1)

## 相关实现
- 调用者：[ChargerMetalView.buildDevice()](../ChargerMetalView/builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
- 调用者：[ChargerMetalView.draw(in:)](../ChargerMetalView/draw-in.md#sym-chargersceneview-chargermetalview-draw-in-method-sig1)
- 被调者：[ChargerScreen.image(for:transparent:)](image-for-transparent.md#sym-chargersceneview-chargerscreen-image-for-transparent-method-sig1)
- 被调者：[ChargerScreen.panelImage(for:).closure@let-image-nsimage-size-nssize-width-480-height-panelheight-pixelspermeter-flipped-false](panelimage-for/closures/let-image-nsimage-size-nssize-width-480-height-p.md#sym-chargersceneview-chargerscreen-panelimage-for-closure-let-image-nsimage-size-nssize-width-480-height-panelheight-pixelspermeter-flipped-false-closure-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.buildDevice()"]
    N0 --> THIS
    N1["ChargerMetalView.draw(in:)"]
    N1 --> THIS
    N2["ChargerScreen.image(for:transparent:)"]
    THIS --> N2
    THIS["ChargerScreen.panelImage(for:)"]
```
