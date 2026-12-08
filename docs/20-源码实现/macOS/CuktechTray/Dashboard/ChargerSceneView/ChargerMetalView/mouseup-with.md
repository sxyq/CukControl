<a id="sym-chargersceneview-chargermetalview-mouseup-with-method-sig1"></a>
# `ChargerMetalView.mouseUp(with:)`

**签名：** `override func mouseUp(with event: NSEvent)`<br>
**源码：** [ChargerSceneView.swift:435–438](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L435-L438)

**职责：** 未形成拖动时按拾取结果选择端口。
**状态 / 副作用：** 可能改变上层 selectedPort。
**边界：** 拖动不触发选择；被机身遮挡的接口由 port(at:) 排除。
**并发：** 主线程鼠标事件。

```mermaid
flowchart TD
    N0["dragDistance 达 4 则返回"]
    N1["否则转换点击点并调用 port(at:)"]
    N2["命中时调用 onSelect"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[ChargerMetalView.port(at:)](port-at.md#sym-chargersceneview-chargermetalview-port-at-method-sig1)
