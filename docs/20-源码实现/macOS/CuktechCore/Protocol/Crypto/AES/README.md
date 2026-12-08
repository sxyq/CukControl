# `AES.swift`

源码：`src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift`

AES 保存 rounds 与私有 roundKeys；静态 sbox 为 256-byte 查找表。实现 AES-128/192/256 加密方向，不提供解密。

## 类型
- [AES](AES/README.md)

## 相关测试
- [GoldenVectorTests.swift](../../../../../../../src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift)
