# `MibleSession.swift`

源码：`src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift`

NotifyQueue 与 AsyncCommandMutex 用 NSLock 保护共享状态。MibleSession 是 `@unchecked Sendable` 引用类型而非 Actor；持有 MibleLink、12-byte token、各通道队列、app/device 密钥与 IV、加密计数器、MIoT 序号及回调。

## 类型
- [MibleSession](MibleSession/README.md)
- [NotifyQueue](NotifyQueue/README.md)
- [MibleError](MibleError/README.md)
- [AsyncCommandMutex](AsyncCommandMutex/README.md)

## 相关测试
- [MibleSessionTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/MibleSessionTests.swift)
