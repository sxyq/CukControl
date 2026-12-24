<a id="sym-chargersceneview-chargermetalview-teardown-method-sig1"></a>
# `ChargerMetalView.tearDown()`

**签名：** `func tearDown()`<br>
**源码：** [ChargerSceneView.swift:676–715](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L676-L715)

**职责：** 显式结束 MTKView 和 RealityKit 场景资源。
**状态 / 副作用：** 使场景代次失效、取消环境资源任务、写入帧统计，解除 delegate、通知、实体、纹理与 drawable 引用，并清除屏幕混合缓冲。
**边界：** `tornDown` 令重复调用直接返回；停止后不再上传纹理或提交新帧，已提交帧由捕获的 drawable 完成回调。
**并发：** 主线程结束视图与场景资源；应用级 BLE 会话及历史记录不由此处关闭。

```mermaid
flowchart TD
    N0["标记销毁并取消环境任务"]
    N1["写入帧统计，暂停并清除 delegate"]
    N2["清理动画、投影任务、通知与跟踪区"]
    N3["释放 renderer、实体、纹理和混合缓冲"]
    N4["释放 drawables 并置空 device"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 闭包
[简单闭包锚点](teardown/closures.md)

## 相关实现
- 被调者：[ChargerMetalView.tearDown().closure@onselect](teardown/closures.md#sym-chargersceneview-chargermetalview-teardown-closure-onselect-closure-sig1)
