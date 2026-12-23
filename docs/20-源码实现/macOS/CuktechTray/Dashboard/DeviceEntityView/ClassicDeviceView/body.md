<a id="sym-deviceentityview-classicdeviceview-body-getter-sig1"></a>
# `ClassicDeviceView.body`

**签名：** `var body: some View { get }`<br>
**源码：** [DeviceEntityView.swift:188–239](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L188-L239)

**职责：** 绘制真实机身图片、屏幕透视覆盖图和可点选端口区域。
**状态 / 副作用：** 点击写 selectedPort；hover 写 hoveredPort。
**边界：** deviceImage 缺失时走占位图，不绘屏幕纹理；屏幕图 nil 时只显示机身。

```mermaid
flowchart TD
    N0["按 imageFrame 定位图片"]
    N1["资源存在时叠屏幕图"]
    N2["资源缺失时显示占位卡"]
    N3["对每口绘选择按钮与 hover 区"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [geometryreader](body/closures/geometryreader.md#sym-deviceentityview-classicdeviceview-body-closure-geometryreader-closure-sig1)

## 相关实现
- 被调者：[ClassicDeviceView.body.closure@geometryreader](body/closures/geometryreader.md#sym-deviceentityview-classicdeviceview-body-closure-geometryreader-closure-sig1)
- 被调者：[ClassicDeviceView.imageFrame(in:)](imageframe-in.md#sym-deviceentityview-classicdeviceview-imageframe-in-method-sig1)
- 被调者：[ClassicDeviceView.screenImage(for:context:)](screenimage-for-context.md#sym-deviceentityview-classicdeviceview-screenimage-for-context-method-sig1)

```mermaid
flowchart LR
    N0["ClassicDeviceView.imageFrame(in:)"]
    THIS --> N0
    N1["ClassicDeviceView.screenImage(for:context:)"]
    THIS --> N1
    THIS["ClassicDeviceView.body"]
```
