<a id="sym-chargersceneview-chargermetalview-update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-method-sig1"></a>
# `ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:)`

**签名：** `func update(snapshot: DeviceSnapshot, selectedPort: Int, hoveredPort: Int?, viewpoint: ChargerViewpoint, poseRequest: Int, modeEmphasis: Bool, reduceMotion: Bool)`<br>
**源码：** [ChargerSceneView.swift:308](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L308)

**职责：** 接收 SwiftUI 输入并决定画面刷新或镜头移动。
**状态 / 副作用：** 更新渲染输入和 motion；不修改设备供电状态。
**边界：** 模式强调只处理 1...4 且旧模式大于 0；初次姿态不动画；reduceMotion 禁止镜头动画。

**运行中启用减动：** 若已有 motion，立即清空运动、暂停连续绘制，将 angles 设置为该运动终点并调用 applyPose；随后沿用姿态请求及按需刷新逻辑。

```mermaid
flowchart TD
    N0["保存旧模式并比较端口选择"]
    N1["更新本地快照和选择"]
    REDUCE["减动开启且已有运动时立即落到终点并暂停"]
    N2["姿态计数变化时移动至视角"]
    N3["否则真实模式回读且前后台条件符合时短暂强调镜头"]
    N4["状态文本/选择变化或已有帧请求时 requestFrame"]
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
