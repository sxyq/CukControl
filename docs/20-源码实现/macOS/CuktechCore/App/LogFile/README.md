# `LogFile.swift`

源码：`src/macos/Sources/CuktechCore/App/LogFile.swift`

LogFile 是 @unchecked Sendable 引用类型；实例持有不可变 url。嵌套 RetryState 保存 failures 与 nextAttempt。静态状态包括串行 utility 队列、ISO8601DateFormatter、1,048,576-byte 上限、retryStates 与 reportedCapacityPaths。

## 类型
- [LogFile](LogFile/README.md)
