<a id="sym-chargersceneview-chargermetalview-init-coder-initializer-sig1"></a>
# `ChargerMetalView.init(coder:)`

**签名：** `required init(coder: NSCoder)`<br>
**源码：** [ChargerSceneView.swift:238–238](../../../../../../../src/macos/Sources/CuktechTray/Dashboard/ChargerSceneView.swift#L238-L238)

**职责：** 满足 NSView 初始化器要求；不支持归档构造。
**结果：** 不返回；执行 fatalError。

**流程：** 直接终止并报告未实现初始化器。
**状态 / 副作用：** 触发进程级 fatalError。
**边界：** 正常 representable 创建使用 init()，不走此入口。

## 相关实现
- 调用者：[ChargerMetalView.init()](init.md#sym-chargersceneview-chargermetalview-init-initializer-sig1)
- 被调者：[ChargerMetalView.init()](init.md#sym-chargersceneview-chargermetalview-init-initializer-sig1)

```mermaid
flowchart LR
    N0["ChargerMetalView.init()"]
    N0 --> THIS
    N1["ChargerMetalView.init()"]
    THIS --> N1
    THIS["ChargerMetalView.init(coder:)"]
```
