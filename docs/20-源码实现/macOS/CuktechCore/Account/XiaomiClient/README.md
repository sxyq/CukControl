# `XiaomiClient.swift`

源码：`src/macos/Sources/CuktechCore/Account/XiaomiClient.swift`

XiaomiClient 为 actor。cookies 与扫码 location 只保留在内存；网络请求通过注入的 HTTPTransport，日志通过 `@Sendable` logger 输出。Static 解析辅助实现列在本文件条目中。

## 类型
- [LoginResult](LoginResult/README.md)
- [MiDevice](MiDevice/README.md)
- [XiaomiError](XiaomiError/README.md)
- [QrTicket](QrTicket/README.md)
- [XiaomiClient](XiaomiClient/README.md)

## 相关测试
- [XiaomiClientTests.swift](../../../../../../src/macos/Tests/CuktechCoreTests/XiaomiClientTests.swift)
