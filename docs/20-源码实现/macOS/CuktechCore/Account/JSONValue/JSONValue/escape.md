<a id="sym-jsonvalue-jsonvalue-escape-method-sig1"></a>
# `JSONValue.escape(_:)`

**签名：** `static func escape(_ s: String) -> String`<br>
**源码：** [JSONValue.swift:120–139](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L120-L139)

**职责：** 转义 JSON 字符串。
**结果：** 遍历 Unicode scalar，转义引号、反斜线及 U+0000…001F，其余追加原 scalar。
**状态 / 副作用：** 返回新字符串。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。

## 相关实现
- 调用者：[JSONValue.rawText()](rawtext.md#sym-jsonvalue-jsonvalue-rawtext-method-sig1)
- 调用者：[JSONValue.rawText().closure@let-body-o-keys-sorted-map](rawtext/closures.md#sym-jsonvalue-jsonvalue-rawtext-closure-let-body-o-keys-sorted-map-closure-sig1)
- 调用者：[JSONValue.token(_:)](token.md#sym-jsonvalue-jsonvalue-token-method-sig1)

```mermaid
flowchart LR
    N0["JSONValue.rawText()"]
    N0 --> THIS
    N1["JSONValue.token(_:)"]
    N1 --> THIS
    THIS["JSONValue.escape(_:)"]
```
