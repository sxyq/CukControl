<a id="sym-deviceentityview-deviceentityview-previewangles-getter-sig1"></a>
# `DeviceEntityView.previewAngles`

**签名：** `private var previewAngles: some View { get }`<br>
**源码：** [DeviceEntityView.swift:137–174](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L137-L174)

**职责：** 显示正面、接口面、背面及复位按钮。
**状态 / 副作用：** 按钮写 viewpoint/poseRequest。
**边界：** 自由旋转不显示为预设按钮。

```mermaid
flowchart TD
    N0["遍历三个固定视角"]
    N1["按钮更新 viewpoint 与 poseRequest"]
    N2["复位按钮设 front 并递增 poseRequest"]
    N3["动画按减动偏好启用"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [hstack-spacing-8](previewangles/closures/hstack-spacing-8.md#sym-deviceentityview-deviceentityview-previewangles-closure-hstack-spacing-8-closure-sig1)

## 相关实现
- 被调者：[DeviceEntityView.previewAngles.closure@hstack-spacing-8](previewangles/closures/hstack-spacing-8.md#sym-deviceentityview-deviceentityview-previewangles-closure-hstack-spacing-8-closure-sig1)
