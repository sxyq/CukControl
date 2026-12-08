<a id="sym-jsonvalue-jsonvalue-boolvalue-getter-sig1"></a>
# `JSONValue.boolValue`

**签名：** `public var boolValue: Bool { get }`<br>
**源码：** [JSONValue.swift:72–79](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L72-L79)

**职责：** 按客户端规则将值转换为 Bool。
**结果：** bool 原值；number 转 Double 判非零；string 仅匹配 true/True/1；其他 false。
**状态 / 副作用：** 解析失败为 false；字符串大小写敏感。
**并发：** 同步读取或计算 JSONValue/ParseError 值；无 Actor、锁或共享可变状态。

```mermaid
flowchart TD
    N0["bool 原值"]
    N1["number 转 Double 判非零"]
    N2["string 仅匹配 true/True/1"]
    N3["其他 false"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [case-number-let-n-return-double-n-map](boolvalue/closures/case-number-let-n-return-double-n-map.md#sym-jsonvalue-jsonvalue-boolvalue-closure-case-number-let-n-return-double-n-map-closure-sig1)

## 相关实现
- 被调者：[JSONValue.boolValue.closure@case-number-let-n-return-double-n-map](boolvalue/closures/case-number-let-n-return-double-n-map.md#sym-jsonvalue-jsonvalue-boolvalue-closure-case-number-let-n-return-double-n-map-closure-sig1)

**测试：** [testJSONValueParseAndSerialize · XiaomiClientTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
