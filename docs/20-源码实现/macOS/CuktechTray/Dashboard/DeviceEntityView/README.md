# `DeviceEntityView.swift`

源码：`src/macos/Sources/CuktechTray/Dashboard/DeviceEntityView.swift`

`bccd1b7` 将端口卡片宽度改为 96–125 pt，保留 `27f81cc` 的展示过渡与 `75ff7f1` 的监测态观察轴线。

`DashboardTransition` 提供统一 `presentationState`，窗口可用尺寸形成的 `sceneMetrics` 决定最大稳定画布和原监测相机参考区域。模型倍率、画布归一化中心、参考尺寸和动画状态四项传给 `ChargerSceneView`，实际实体变换由 `presentationRoot` 应用。端口卡片沿同一进度收缩宽度、移动和淡出，引线锚点覆盖真实 Metal 画布。

页面切换保留同一个三维实例、当前旋转姿态与插脚状态，双击机身触发姿态复位。classicDeviceView 继续提供原平面显示。

`body` 的 31、40、49 行使用端口列宽与间距之和的一半作为固定画布位移，并补偿传入场景的展示中心。监测端点的 `presentationRoot.position` 为零，避免横向移动实体改变原始透视轮廓。1180×860 pt 窗口下实际日志恢复 184.7439×289.0553 pt 边界，相机 Z 仍为 0.22518685 m，画布为 894×524 pt。模式与预览继续在此固定画布中使用实体位移及 1.22／1.38 倍率。

## 类型
- [ClassicDeviceView](ClassicDeviceView/README.md)
- [PortCardBounds](PortCardBounds/README.md)
- [DeviceEntityView](DeviceEntityView/README.md)
