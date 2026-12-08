<a id="sym-chargersceneview-chargermetalview-viewdidchangebackingproperties-method-sig1"></a>
# `ChargerMetalView.viewDidChangeBackingProperties()`

**签名：** `override func viewDidChangeBackingProperties()`<br>
**源码：** [ChargerSceneView.swift:285–289](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L285-L289)

**职责：** 显示器缩放改变后重新布局并安排帧。
**状态 / 副作用：** 触发布局/显示刷新。
**边界：** 不直接读新缩放比例，layout 负责更新。

```mermaid
flowchart TD
    N0["调用 super"]
    N1["标记 needsLayout"]
    N2["requestFrame"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
