<a id="sym-chargersceneview-chargermetalview-viewdidmovetowindow-method-sig1"></a>
# `ChargerMetalView.viewDidMoveToWindow()`

**签名：** `override func viewDidMoveToWindow()`<br>
**源码：** [ChargerSceneView.swift:729–741](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L729-L741)

**职责：** 处理视图进出窗口、环境任务和 drawable 生命周期。
**状态 / 副作用：** 移出窗口时取消环境任务、收束动画、暂停并释放 drawables；重入窗口时恢复环境初始化并请求按需布局和绘帧。
**边界：** window 为 nil 时不保留环境任务或 drawable；重入时通过场景代次拒绝旧任务结果。

```mermaid
flowchart TD
    N0["调用 super"]
    N1["移出时取消环境任务、收束动画并释放 drawables"]
    N2["重入时启动环境任务；更新布局并请求帧"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 被调者：[ChargerMetalView.requestFrame()](requestframe.md#sym-chargersceneview-chargermetalview-requestframe-method-sig1)
