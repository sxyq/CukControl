<a id="sym-jsonvalue-jsonvalue-parser-parsestring-method-sig1"></a>
# `JSONValue.Parser.parseString()`

**签名：** `mutating func parseString() throws -> String`<br>
**源码：** [JSONValue.swift:248–303](../../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L248-L303)

**职责：** 解码 JSON 字符串和转义。
**结果：** 扫描结束引号；处理标准转义和四位 Unicode 转义；组合有效代理对；拒绝裸控制 byte。
**状态 / 副作用：** 返回 String；错误转义 badEscape，截断 unexpectedEnd，裸控制字符 unexpectedCharacter。

```mermaid
flowchart TD
    N0["扫描结束引号"]
    N1["处理标准转义和四位 Unicode 转义"]
    N2["组合有效代理对"]
    N3["拒绝裸控制 byte"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[JSONValue.Parser.parseObject()](parseobject.md#sym-jsonvalue-jsonvalue-parser-parseobject-method-sig1)
- 调用者：[JSONValue.Parser.parseValue()](parsevalue.md#sym-jsonvalue-jsonvalue-parser-parsevalue-method-sig1)
- 被调者：[JSONValue.Parser.parseHex4()](parsehex4.md#sym-jsonvalue-jsonvalue-parser-parsehex4-method-sig1)

```mermaid
flowchart LR
    N0["Parser.parseObject()"]
    N0 --> THIS
    N1["Parser.parseValue()"]
    N1 --> THIS
    N2["Parser.parseHex4()"]
    THIS --> N2
    THIS["Parser.parseString()"]
```
