<a id="sym-models-scenemode-hint-method-sig1"></a>
# `SceneMode.hint(_:)`

**签名：** `public static func hint(_ value: Int) -> String`<br>
**源码：** [Models.swift:64–66](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/MIoT/Models.swift#L64-L66)

**职责：** 读取模式辅助说明。
**结果：** 匹配 hint；未知码为空串；不抛错。；CSV 返回语义：String

**流程：** 在 all 里取首个同码项的 hint，否则空串。
**边界：** all 未匹配时空串。

## 闭包
[简单闭包锚点](hint/closures.md)

## 相关实现
- 被调者：[SceneMode.hint(_:).closure@all-first](hint/closures.md#sym-models-scenemode-hint-closure-all-first-closure-sig1)
