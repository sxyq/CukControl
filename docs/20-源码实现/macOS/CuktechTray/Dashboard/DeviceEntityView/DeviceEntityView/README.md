# `DeviceEntityView`

源码：[DeviceEntityView.swift:6](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L6)

实现 `Animatable`；[animatableData](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift#L14) 将 `expansion` 与 `previewProgress` 配对插值，分别控制实体扩展及视角栏展开。端口卡片、连线和视角栏保留视图身份，隐藏时收缩并淡出。

## 属性
- `snapshot`
- `selectedPort`
- `modeEmphasis`
- `previewMode`
- `expansion`
- `previewProgress`
- `animatableData`
- `classicDeviceView`
- `viewpoint`
- `poseRequest`
- `sceneUnavailable`
- `hoveredPort`
- `portAnchors`
- `deviceBounds`
- `reduceMotion`
- `classic`
- `showingClassic`
- `body`
- `previewAngles`

## 实现入口
- [classic](classic.md#sym-deviceentityview-deviceentityview-classic-getter-sig1)
- [showingClassic](showingclassic.md#sym-deviceentityview-deviceentityview-showingclassic-getter-sig1)
- [body](body.md#sym-deviceentityview-deviceentityview-body-getter-sig1)
- [previewAngles](previewangles.md#sym-deviceentityview-deviceentityview-previewangles-getter-sig1)
- [readout(_:)](readout.md#sym-deviceentityview-deviceentityview-readout-method-sig1)
