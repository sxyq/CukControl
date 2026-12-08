<a id="sym-chargersceneview-chargermetalview-applypose-method-sig1"></a>
# `ChargerMetalView.applyPose()`

**签名：** `private func applyPose()`<br>
**源码：** [ChargerSceneView.swift:502–505](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L502-L505)

**职责：** 把 angles 转成机身四元数方向并请求绘制。

**流程：** 按 x/y 轴角度组合 quaternion，写 charger.orientation，requestFrame。
**状态 / 副作用：** 改变实体方向和绘制状态。
**边界：** 角度范围由调用者维护。
**并发：** 同步主线程交互或视角更新。

## 相关实现
- 调用者：[ChargerMetalView.init()](init.md#sym-chargersceneview-chargermetalview-init-initializer-sig1)
- 调用者：[ChargerMetalView.mouseDragged(with:)](mousedragged-with.md#sym-chargersceneview-chargermetalview-mousedragged-with-method-sig1)
- 调用者：[ChargerMetalView.move(to:animated:)](move-to-animated.md#sym-chargersceneview-chargermetalview-move-to-animated-method-sig1)
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.init()"]
    N0 --> THIS
    N1["ChargerMetalView.mouseDragged(with:)"]
    N1 --> THIS
    N2["ChargerMetalView.move(to:animated:)"]
    N2 --> THIS
    N3["ChargerMetalView.requestFrame()"]
    THIS --> N3
    THIS["ChargerMetalView.applyPose()"]
```
