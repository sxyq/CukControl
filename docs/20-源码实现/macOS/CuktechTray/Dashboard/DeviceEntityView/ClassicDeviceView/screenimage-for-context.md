<a id="sym-deviceentityview-classicdeviceview-screenimage-for-context-method-sig1"></a>
# `ClassicDeviceView.screenImage(for:context:)`

**签名：** `private static func screenImage(for snapshot: DeviceSnapshot, context: CIContext) -> CGImage?`<br>
**源码：** [DeviceEntityView.swift:241–252](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L241-L252)

**职责：** 通过 `ChargerScreen.image(for:transparent:)` 生成透明屏幕，用 `CIPerspectiveTransform` 对应机身照片的四角，裁至 542×753 后复用传入的 `CIContext` 输出。图片、滤镜或输出缺失时返回 nil。
