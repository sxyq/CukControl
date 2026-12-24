<a id="sym-chargersceneview-chargermetalview-layout-method-sig1"></a>
# `ChargerMetalView.layout()`

**签名：** `override func layout()`<br>
**源码：** [ChargerSceneView.swift:748–758](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L748-L758)

**职责：** 以窗口 backing scale 更新原生 drawable 像素尺寸并处理待绘请求。
**状态 / 副作用：** 尺寸变化只写入一次 drawableSize 并唤醒请求帧；尺寸已同步时仅在存在待绘请求时继续。
**边界：** 已销毁、脱离窗口或宽高非正时返回。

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
