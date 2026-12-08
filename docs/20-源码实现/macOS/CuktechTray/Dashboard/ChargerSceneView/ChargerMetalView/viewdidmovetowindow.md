<a id="sym-chargersceneview-chargermetalview-viewdidmovetowindow-method-sig1"></a>
# `ChargerMetalView.viewDidMoveToWindow()`

**签名：** `override func viewDidMoveToWindow()`<br>
**源码：** [ChargerSceneView.swift:269–274](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L269-L274)

**职责：** 处理视图进出窗口和帧请求。
**状态 / 副作用：** 暂停动画或请求渲染；窗口切换改变 drawable 持有状态。
**边界：** window 为 nil 时只走暂停分支，随后 requestFrame 会因无 window 返回。

```mermaid
flowchart TD
    N0["调用 super"]
    N1["脱离窗口时暂停、清除 motion 并释放 drawables"]
    N2["标记布局并请求帧"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
