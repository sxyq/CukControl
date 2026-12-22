<a id="sym-chargersceneview-chargermetalview-teardown-method-sig1"></a>
# `ChargerMetalView.tearDown()`

**签名：** `func tearDown()`<br>
**源码：** [ChargerSceneView.swift:524–563](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L524-L563)

**职责：** 显式结束 MTKView 和 RealityKit 场景资源。
**状态 / 副作用：** 解除回调、通知、实体及 GPU 资源引用。
**边界：** `tornDown` 令重复调用直接返回；投影任务在清除前取消，后续回调通过 `tornDown` 与窗口可见性判断退出。
**并发：** 主线程结束 MTKView delegate、动画、窗口通知、投影任务、RealityKit renderer、纹理、实体和 drawable 引用；应用级 BLE 会话及历史记录不由此处关闭。

```mermaid
flowchart TD
    N0["暂停并禁用按需显示"]
    N1["清除 delegate、动画与通知"]
    N2["移除 tracking area"]
    N3["置空回调和 renderer"]
    N4["清空模型子项、端口边框、纹理"]
    N5["释放 drawables 并置空 device"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
    N4 --> N5
```

## 闭包
[简单闭包锚点](teardown/closures.md)

## 相关实现
- 被调者：[ChargerMetalView.tearDown().closure@onselect](teardown/closures.md#sym-chargersceneview-chargermetalview-teardown-closure-onselect-closure-sig1)
