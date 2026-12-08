<a id="sym-chargersceneview-chargermetalview-layout-method-sig1"></a>
# `ChargerMetalView.layout()`

**签名：** `override func layout()`<br>
**源码：** [ChargerSceneView.swift:276–283](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L276-L283)

**职责：** 以窗口 backing scale 更新 drawable 像素尺寸并请求帧。
**状态 / 副作用：** 可能更新 drawableSize 和 needsDisplay。
**边界：** 宽或高不大于零时提前返回。

```mermaid
flowchart TD
    N0["调用 super"]
    N1["尺寸非正则返回"]
    N2["读取 backingScaleFactor"]
    N3["仅在大小变化时写 drawableSize"]
    N4["requestFrame"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
