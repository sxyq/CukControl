# `JSONValue.swift`

源码：`src/macos/Sources/CuktechCore/Account/JSONValue.swift`

`JSONValue` 是 indirect、Sendable、Equatable 枚举，包含 null、bool、number（保留原文）、string、array、object。嵌套 `ParseError` 含 unexpectedEnd、unexpectedCharacter(Character, at: Int)、badEscape；`Parser` 持有 UTF-8 bytes 与可变游标 i。逐项说明下列全部 29 个当前索引实现体。

## 类型
- [JSONValue](JSONValue/README.md)

## 相关测试
- [XiaomiClientTests.swift](../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
