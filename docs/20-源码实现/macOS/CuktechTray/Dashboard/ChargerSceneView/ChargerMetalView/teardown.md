<a id="sym-chargersceneview-chargermetalview-teardown-method-sig1"></a>
# `ChargerMetalView.tearDown()`

**签名：** `func tearDown()`<br>
**源码：** [ChargerSceneView.swift:241–256](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L241-L256)

**职责：** 显式结束 MTKView 和 RealityKit 场景资源。
**状态 / 副作用：** 解除回调、通知、实体及 GPU 资源引用。
**边界：** 重复由 deinit 移除通知；源码未声明 tearDown 可重复调用的完整幂等保证。
**并发：** SwiftUI 原生视图拆除时执行；当前实现不等待异步 GPU 完成回调。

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
