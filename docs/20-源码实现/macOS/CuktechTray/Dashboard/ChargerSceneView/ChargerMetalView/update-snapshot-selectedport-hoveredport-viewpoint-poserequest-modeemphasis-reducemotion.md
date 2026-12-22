<a id="sym-chargersceneview-chargermetalview-update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-method-sig1"></a>
# `ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:sceneVisible:)`

**签名：** `func update(snapshot: DeviceSnapshot, selectedPort: Int, hoveredPort: Int?, viewpoint: ChargerViewpoint, poseRequest: Int, modeEmphasis: Bool, reduceMotion: Bool, sceneVisible: Bool)`<br>
**源码：** [ChargerSceneView.swift:675–720](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L675-L720)

**职责：** 接收 SwiftUI 场景状态，维护可见性、交互选择、屏幕更新和模型姿态。
**状态 / 副作用：** 保存快照及展示状态；场景隐藏时收尾动画、暂停并释放 drawable；只在屏幕渲染键、选择键或明确帧请求变化时请求渲染。
**边界：** 普通功率变化不重建网格；无关快照不强制提交 Metal 帧。模式强调仅响应真实设备模式回读，初始姿态不动画，`reduceMotion` 关闭姿态和插脚过渡。

**运行中启用减动：** 若已有 motion，立即清空运动、暂停连续绘制，将 angles 设置为该运动终点并调用 applyPose；随后沿用姿态请求及按需刷新逻辑。

```mermaid
flowchart TD
    N0["保存旧模式并比较端口选择"]
    N1["同步场景可见性、快照和选择键"]
    REDUCE["减动开启时结束姿态或插脚动画"]
    N2["姿态请求变化时移动至视角"]
    N3["真实模式回读时按需强调镜头"]
    N4["屏幕键、选择键或待绘帧变化时 requestFrame"]
    N0 --> N1
    N1 --> REDUCE
    REDUCE --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 被调者：[ChargerMetalView.applyPose()](applypose.md#sym-chargersceneview-chargermetalview-applypose-method-sig1)
- 被调者：[ChargerMetalView.move(to:animated:)](move-to-animated.md#sym-chargersceneview-chargermetalview-move-to-animated-method-sig1)
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.move(to:animated:)"]
    THIS --> N0
    N1["ChargerMetalView.requestFrame()"]
    THIS --> N1
    THIS["ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoi..."]
```

**需求：** [R-16](../../../../../../10-需求/产品需求索引.md)
