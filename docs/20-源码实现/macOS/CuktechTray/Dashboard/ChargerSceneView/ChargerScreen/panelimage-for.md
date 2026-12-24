<a id="sym-chargersceneview-chargerscreen-panelimage-for-method-sig1"></a>
# `ChargerScreen.panelImage(for:)`

**签名：** `static func panelImage(for snapshot: DeviceSnapshot) -> CGImage?`<br>
**源码：** [ChargerSceneView.swift:327–351](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L327-L351)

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

## 相关实现
- 调用者：[ChargerMetalView.buildDevice()](../ChargerMetalView/builddevice.md#sym-chargersceneview-chargermetalview-builddevice-method-sig1)
- 调用者：[ChargerMetalView.draw(in:)](../ChargerMetalView/draw-in.md#sym-chargersceneview-chargermetalview-draw-in-method-sig1)
- 被调者：[ChargerScreen.image(for:transparent:)](image-for-transparent.md#sym-chargersceneview-chargerscreen-image-for-transparent-method-sig1)
