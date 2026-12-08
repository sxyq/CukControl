<a id="sym-deviceentityview-classicdeviceview-imageframe-in-method-sig1"></a>
# `ClassicDeviceView.imageFrame(in:)`

**签名：** `static func imageFrame(in size: CGSize) -> CGRect`<br>
**源码：** [DeviceEntityView.swift:200–204](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L200-L204)

**职责：** 按原图 542×753 比例，在容器中居中等比缩放。
**结果：** CGRect。

**流程：** 取宽、高比例较小值；计算图片尺寸和居中原点。
**边界：** size 由 GeometryReader 提供；正尺寸时正常缩放。

## 相关实现
- 调用者：[ClassicDeviceView.anchors(in:)](anchors-in.md#sym-deviceentityview-classicdeviceview-anchors-in-method-sig1)
- 调用者：[ClassicDeviceView.body](body.md#sym-deviceentityview-classicdeviceview-body-getter-sig1)
- 调用者：[DeviceEntityView.body](../DeviceEntityView/body.md#sym-deviceentityview-deviceentityview-body-getter-sig1)
- 调用者：[DeviceEntityView.body.closure@vstack-spacing-5](../DeviceEntityView/body/closures/vstack-spacing-5.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-sig1)
- 调用者：[DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader](../DeviceEntityView/body/closures/vstack-spacing-5-geometryreader.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-sig1)
- 调用者：[DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self](../DeviceEntityView/body/closures/geometryreader-overlaypreferencevalue-p.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-overlaypreferencevalue-portcardbounds-self-closure-sig1)
- 调用者：[DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader](../DeviceEntityView/body/closures/alue-portcardbounds-self-geometryreader.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-overlaypreferencevalue-portcardbounds-self-closure-geometryreader-closure-sig1)
- 调用者：[DeviceEntityView.body.closure@vstack-spacing-5.closure@geometryreader.closure@overlaypreferencevalue-portcardbounds-self.closure@geometryreader.closure@canvas](../DeviceEntityView/body/closures/geometryreader-canvas.md#sym-deviceentityview-deviceentityview-body-closure-vstack-spacing-5-closure-geometryreader-closure-overlaypreferencevalue-portcardbounds-self-closure-geometryreader-closure-canvas-closure-sig1)

```mermaid
flowchart LR
    N0["ClassicDeviceView.anchors(in:)"]
    N0 --> THIS
    N1["ClassicDeviceView.body"]
    N1 --> THIS
    N2["DeviceEntityView.body"]
    N2 --> THIS
    THIS["ClassicDeviceView.imageFrame(in:)"]
```

**需求：** [R-16](../../../../../../10-需求/产品需求索引.md)
