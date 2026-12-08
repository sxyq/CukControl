<a id="sym-jsonvalue-jsonvalue-rawtext-method-sig1"></a>
# `JSONValue.rawText()`

**签名：** `public func rawText() -> String`<br>
**源码：** [JSONValue.swift:99–111](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L99-L111)

**职责：** 序列化为紧凑 JSON。
**结果：** 按 case 输出；数组递归保序；对象键排序、转义键并递归编码值。
**状态 / 副作用：** 返回新文本；number 原文直出，因此输入必须合法。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。

```mermaid
flowchart TD
    N0["按 case 输出"]
    N1["数组递归保序"]
    N2["对象键排序、转义键并递归编码值"]
    N0 --> N1
    N1 --> N2
```

## 闭包
[简单闭包锚点](rawtext/closures.md)
- [return-a-map](rawtext/closures/return-a-map.md#sym-jsonvalue-jsonvalue-rawtext-closure-return-a-map-closure-sig1)

## 相关实现
- 调用者：[JSONValue.flatString()](flatstring.md#sym-jsonvalue-jsonvalue-flatstring-method-sig1)
- 被调者：[JSONValue.escape(_:)](escape.md#sym-jsonvalue-jsonvalue-escape-method-sig1)
- 被调者：[JSONValue.rawText().closure@let-body-o-keys-sorted-map](rawtext/closures.md#sym-jsonvalue-jsonvalue-rawtext-closure-let-body-o-keys-sorted-map-closure-sig1)
- 被调者：[JSONValue.rawText().closure@return-a-map](rawtext/closures/return-a-map.md#sym-jsonvalue-jsonvalue-rawtext-closure-return-a-map-closure-sig1)

```mermaid
flowchart LR
    N0["JSONValue.flatString()"]
    N0 --> THIS
    N1["JSONValue.escape(_:)"]
    THIS --> N1
    THIS["JSONValue.rawText()"]
```

**测试：** [testJSONValueEscapes · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
