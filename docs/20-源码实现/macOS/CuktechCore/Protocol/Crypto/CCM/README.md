# `CCM.swift`

源码：`src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift`

AESCCM 定义 InvalidParameter 与 AuthenticationFailure 错误；seal/open 采用 CCM，tag 默认 4 byte，nonce 长度决定 L。

## 类型
- [AESCCM](AESCCM/README.md)

## 相关测试
- [GoldenVectorTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift)
