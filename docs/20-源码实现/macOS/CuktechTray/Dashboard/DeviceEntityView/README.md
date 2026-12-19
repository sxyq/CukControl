# `DeviceEntityView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift`

当前本地版本 0.3.1，对应功能提交 `27f81cc`，更新于 2026-12-20。

`DashboardTransition` 提供统一 `presentationState`，窗口可用尺寸形成的 `sceneMetrics` 决定最大稳定画布和原监测相机参考区域。模型倍率、画布归一化中心、参考尺寸和动画状态四项传给 `ChargerSceneView`，实际实体变换由 `presentationRoot` 应用。端口卡片沿同一进度收缩宽度、移动和淡出，引线锚点覆盖真实 Metal 画布。

页面切换保留同一个三维实例、当前旋转姿态与插脚状态，双击机身触发姿态复位。classicDeviceView 继续提供原平面显示。

## 类型
- [ClassicDeviceView](ClassicDeviceView/README.md)
- [PortCardBounds](PortCardBounds/README.md)
- [DeviceEntityView](DeviceEntityView/README.md)
