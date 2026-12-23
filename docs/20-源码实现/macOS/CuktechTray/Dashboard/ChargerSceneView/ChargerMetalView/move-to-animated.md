<a id="sym-chargersceneview-chargermetalview-move-to-animated-method-sig1"></a>
# `ChargerMetalView.move(to:animated:)`

**签名：** `private func move(to target: SIMD2<Float>, animated: Bool)`<br>
**源码：** [ChargerSceneView.swift:1304–1317](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L1304-L1317)

**职责：** 立即或动画移动镜头姿态到目标角度。

**流程：** 动画且 app active 时记录 from/to/start，设 60 FPS 并解除暂停；否则清 motion、暂停、赋角度并 applyPose。
**状态 / 副作用：** 改 motion、preferredFramesPerSecond、isPaused、angles 或实体 orientation。
**边界：** reduceMotion 在调用点转为 animated=false。

## 相关实现
- 调用者：[ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoint:poseRequest:modeEmphasis:reduceMotion:sceneVisible:)](update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-scenevisible.md#sym-chargersceneview-chargermetalview-update-snapshot-selectedport-hoveredport-viewpoint-poserequest-modeemphasis-reducemotion-scenevisible-method-sig1)
- 被调者：[ChargerMetalView.applyPose()](applypose.md#sym-chargersceneview-chargermetalview-applypose-method-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.update(snapshot:selectedPort:hoveredPort:viewpoi..."]
    N0 --> THIS
    N1["ChargerMetalView.applyPose()"]
    THIS --> N1
    THIS["ChargerMetalView.move(to:animated:)"]
```
