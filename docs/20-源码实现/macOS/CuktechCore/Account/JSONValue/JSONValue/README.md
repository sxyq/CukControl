# `JSONValue`

源码：[JSONValue.swift:8–364](../../../../../../../src/macos/Sources/CuktechCore/Account/JSONValue.swift#L8-L364)

极简 JSON 值类型。  为什么不用 JSONSerialization：小米返回的响应里 `code` 有时是数字有时是字符串， 日志要打原始文本（`GetRawText`），拼请求时还要把 userId 当「JSON token」写回， 这些都要求保留数字的原始写法。自己写一个几百行的解析器反而最省事，Linux 也能跑单测。

## 属性
- `stringValue`
- `objectValue`
- `arrayValue`
- `intValue`
- `doubleValue`
- `boolValue`
- `isObject`
- `isArray`

## 嵌套类型
- [ParseError](ParseError/README.md)
- [Parser](Parser/README.md)

## 实现入口
- [flatString()](flatstring.md#sym-jsonvalue-jsonvalue-flatstring-method-sig1)
- [stringValue](stringvalue.md#sym-jsonvalue-jsonvalue-stringvalue-getter-sig1)
- [objectValue](objectvalue.md#sym-jsonvalue-jsonvalue-objectvalue-getter-sig1)
- [arrayValue](arrayvalue.md#sym-jsonvalue-jsonvalue-arrayvalue-getter-sig1)
- [intValue](intvalue.md#sym-jsonvalue-jsonvalue-intvalue-getter-sig1)
- [doubleValue](doublevalue.md#sym-jsonvalue-jsonvalue-doublevalue-getter-sig1)
- [boolValue](boolvalue.md#sym-jsonvalue-jsonvalue-boolvalue-getter-sig1)
- [subscript(key:)](subscript-key.md#sym-jsonvalue-jsonvalue-subscript-key-getter-sig1)
- [subscript(index:)](subscript-index.md#sym-jsonvalue-jsonvalue-subscript-index-getter-sig1)
- [isObject](isobject.md#sym-jsonvalue-jsonvalue-isobject-getter-sig1)
- [isArray](isarray.md#sym-jsonvalue-jsonvalue-isarray-getter-sig1)
- [rawText()](rawtext.md#sym-jsonvalue-jsonvalue-rawtext-method-sig1)
- [token(_:)](token.md#sym-jsonvalue-jsonvalue-token-method-sig1)
- [escape(_:)](escape.md#sym-jsonvalue-jsonvalue-escape-method-sig1)
- [parse(_:)](parse.md#sym-jsonvalue-jsonvalue-parse-method-sig1)
- [parseOrNil(_:)](parseornil.md#sym-jsonvalue-jsonvalue-parseornil-method-sig1)
