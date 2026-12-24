# `ChargerScreen`

源码：[ChargerSceneView.swift:82–352](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L82-L352)

`panelImage(for:page:orientation:)` 生成映射到机身玻璃区域的纹理图；`blend(_:_:progress:into:)` 在复用的 sRGB `CGContext` 中混合动画帧。`ChargerScreenBlendBuffer`（源码 354–376 行）持有固定尺寸位图缓冲，由同一 TextureResource 接收限频更新。

## 实现入口
- [values(for:)](values-for.md#sym-chargersceneview-chargerscreen-values-for-method-sig1)
- [image(for:transparent:)](image-for-transparent.md#sym-chargersceneview-chargerscreen-image-for-transparent-method-sig1)
- [panelImage(for:)](panelimage-for.md#sym-chargersceneview-chargerscreen-panelimage-for-method-sig1)
