<a id="sym-deviceentityview-classicdeviceview-imageframe-in-method-sig1"></a>
# `ClassicDeviceView.imageFrame(in:)`

**签名：** `static func imageFrame(in size: CGSize) -> CGRect`<br>
**源码：** [DeviceEntityView.swift:172–176](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L172-L176)

**职责：** 按原图 542×753 比例，在容器中居中等比缩放。
**结果：** CGRect。

**流程：** 取宽、高比例较小值；计算图片尺寸和居中原点。
**边界：** size 由 GeometryReader 提供；正尺寸时正常缩放。

## 相关实现
- 调用者：[ClassicDeviceView.anchors(in:)](anchors-in.md#sym-deviceentityview-classicdeviceview-anchors-in-method-sig1)
- 调用者：[ClassicDeviceView.body](body.md#sym-deviceentityview-classicdeviceview-body-getter-sig1)
- 调用者：[DeviceEntityView.body](../DeviceEntityView/body.md#sym-deviceentityview-deviceentityview-body-getter-sig1)

**需求：** [R-16](../../../../../../10-需求/产品需求索引.md)
