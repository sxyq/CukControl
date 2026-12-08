<a id="sym-chargersceneview-chargermetalview-mousemoved-with-method-sig1"></a>
# `ChargerMetalView.mouseMoved(with:)`

**签名：** `override func mouseMoved(with event: NSEvent)`<br>
**源码：** [ChargerSceneView.swift:445–445](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L445-L445)

**职责：** 将鼠标位置转换成悬停端口并通知上层。
**状态 / 副作用：** 上层 hoveredPort 可能变化。
**边界：** 未命中时传 nil。
**并发：** 主线程鼠标事件。

```mermaid
flowchart TD
    N0["换算到 view 坐标"]
    N1["调用 port(at:)"]
    N2["把 Int? 传给 onHover"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[ChargerMetalView.port(at:)](port-at.md#sym-chargersceneview-chargermetalview-port-at-method-sig1)
