<a id="sym-chargersceneview-chargermetalview-publishportprojection-method-sig1"></a>
# `ChargerMetalView.publishPortProjection()`

**签名：** `private func publishPortProjection()`<br>
**源码：** [ChargerSceneView.swift:469–491](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L469-L491)

**职责：** 发布四端口中心、出口点和设备外框的归一化位置。
**状态 / 副作用：** 更新 projectedPorts/projectedBounds；可能排主队列回调。
**边界：** 背向相机或坐标不可投影时对应端口为 nil；结果未改变时不通知。

```mermaid
flowchart TD
    N0["判断接口面朝向"]
    N1["逐端口调用 project"]
    N2["投影设备八个边界角"]
    N3["归一化"]
    N4["与上次值比较"]
    N5["变化时异步调用 onProject"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
- [let-points-portcenters-map](publishportprojection/closures/let-points-portcenters-map.md#sym-chargersceneview-chargermetalview-publishportprojection-closure-let-points-portcenters-map-closure-sig1)
- [dispatchqueue-main-async](publishportprojection/closures/dispatchqueue-main-async.md#sym-chargersceneview-chargermetalview-publishportprojection-closure-dispatchqueue-main-async-closure-sig1)

## 相关实现
- 调用者：[ChargerMetalView.draw(in:)](draw-in.md#sym-chargersceneview-chargermetalview-draw-in-method-sig1)
- 被调者：[ChargerMetalView.project(_:)](project.md#sym-chargersceneview-chargermetalview-project-method-sig1)
- 被调者：[ChargerMetalView.publishPortProjection().closure@dispatchqueue-main-async](publishportprojection/closures/dispatchqueue-main-async.md#sym-chargersceneview-chargermetalview-publishportprojection-closure-dispatchqueue-main-async-closure-sig1)
- 被调者：[ChargerMetalView.publishPortProjection().closure@let-points-portcenters-map](publishportprojection/closures/let-points-portcenters-map.md#sym-chargersceneview-chargermetalview-publishportprojection-closure-let-points-portcenters-map-closure-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.draw(in:)"]
    N0 --> THIS
    N1["ChargerMetalView.project(_:)"]
    THIS --> N1
    THIS["ChargerMetalView.publishPortProjection()"]
```
