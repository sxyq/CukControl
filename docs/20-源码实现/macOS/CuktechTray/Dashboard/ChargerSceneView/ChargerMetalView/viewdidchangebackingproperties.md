<a id="sym-chargersceneview-chargermetalview-viewdidchangebackingproperties-method-sig1"></a>
# `ChargerMetalView.viewDidChangeBackingProperties()`

**签名：** `override func viewDidChangeBackingProperties()`<br>
**源码：** [ChargerSceneView.swift:760–763](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L760-L763)

**职责：** 显示器 backing scale 改变后安排布局更新。
**状态 / 副作用：** 仅设置 needsLayout；`layout()` 读取新 scale、应用完整像素尺寸并唤醒待绘请求。
**边界：** 不直接修改 drawableSize。

```mermaid
flowchart TD
    N0["调用 super"]
    N1["标记 needsLayout"]
    N0 --> N1
```

## 相关实现
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
