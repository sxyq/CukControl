<a id="sym-deviceentityview-classicdeviceview-screenimage-for-method-sig1"></a>
# `ClassicDeviceView.screenImage(for:)`

**签名：** `private static func screenImage(for snapshot: DeviceSnapshot) -> CGImage?`<br>
**源码：** [DeviceEntityView.swift:269–280](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L269-L280)

**职责：** 将 ChargerScreen 图像透视变形并裁剪至实体照片屏幕区域。
**结果：** CGImage?；图像或 CIFilter 缺失、输出为空时 nil。
**状态 / 副作用：** 写 CIFilter 参数，不修改快照。
**边界：** 三维坐标角点固定；失败路径返回 nil。

```mermaid
flowchart TD
    N0["取透明屏幕图"]
    N1["创建 CIPerspectiveTransform"]
    N2["设置四角输入"]
    N3["裁剪 542×753 bounds"]
    N4["用 CIContext 生成 CGImage"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[ClassicDeviceView.body](body.md#sym-deviceentityview-classicdeviceview-body-getter-sig1)
- 被调者：[ChargerScreen.image(for:transparent:)](../../ChargerSceneView/ChargerScreen/image-for-transparent.md#sym-chargersceneview-chargerscreen-image-for-transparent-method-sig1)

```mermaid
flowchart LR
    N0["ClassicDeviceView.body"]
    N0 --> THIS
    N1["ChargerScreen.image(for:transparent:)"]
    THIS --> N1
    THIS["ClassicDeviceView.screenImage(for:)"]
```
