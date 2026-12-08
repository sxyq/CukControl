<a id="sym-deviceentityview-classicdeviceview-anchors-in-method-sig1"></a>
# `ClassicDeviceView.anchors(in:)`

**签名：** `static func anchors(in size: CGSize) -> [ChargerPortAnchor?]`<br>
**源码：** [DeviceEntityView.swift:206–214](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L206-L214)

**职责：** 将四个相对端口中心转成容器归一化锚点。
**结果：** 四项可选 ChargerPortAnchor 数组。
**状态 / 副作用：** 分配新数组。
**边界：** 中心位置按透明机身图 542×753 固定。

```mermaid
flowchart TD
    N0["取 imageFrame"]
    N1["对 centers 映射图片内坐标到归一化坐标"]
    N2["生成 outlet 偏移"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [return-centers-map](anchors-in/closures/return-centers-map.md#sym-deviceentityview-classicdeviceview-anchors-in-closure-return-centers-map-closure-sig1)

## 相关实现
- 调用者：[DeviceEntityView.body](../DeviceEntityView/body.md#sym-deviceentityview-deviceentityview-body-getter-sig1)
- 调用者：[DeviceEntityView.body.closure@vstack-spacing-5](../DeviceEntityView/body/closures/vstack-spacing-5.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-sig1)
- 调用者：[DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader](../DeviceEntityView/body/closures/vstack-spacing-5-geometryreader.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-sig1)
- 调用者：[DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self](../DeviceEntityView/body/closures/geometryreader-overlaypreferencevalue-p.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-overlaypreferencevalue-portcardbounds-self-closure-sig1)
- 调用者：[DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader](../DeviceEntityView/body/closures/alue-portcardbounds-self-geometryreader.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-overlaypreferencevalue-portcardbounds-self-closure-geometryreader-closure-sig1)
- 调用者：[DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader.closure@canvas](../DeviceEntityView/body/closures/geometryreader-canvas.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-overlaypreferencevalue-portcardbounds-self-closure-geometryreader-closure-canvas-closure-sig1)
- 被调者：[ClassicDeviceView.anchors(in:).closure@return-centers-map](anchors-in/closures/return-centers-map.md#sym-deviceentityview-classicdeviceview-anchors-in-closure-return-centers-map-closure-sig1)
- 被调者：[ClassicDeviceView.imageFrame(in:)](imageframe-in.md#sym-deviceentityview-classicdeviceview-imageframe-in-method-sig1)

```mermaid
flowchart LR
    N0["DeviceEntityView.body"]
    N0 --> THIS
    N1["ClassicDeviceView.imageFrame(in:)"]
    THIS --> N1
    THIS["ClassicDeviceView.anchors(in:)"]
```

**需求：** [R-16](../../../../../../10-需求/产品需求索引.md)
