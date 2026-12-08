# `AES`

源码：[AES.swift:12–138](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#L12-L138)

手写 AES（只用加密方向）。  为什么要自己写：AES-CCM 需要"单块 AES 加密"（CBC-MAC 与 CTR 都用 E_K）， 而 CryptoKit / swift-crypto 只公开 AES-GCM、ChaChaPoly 这类 AEAD， 没有 ECB，也拿不到原始 keystream。CCM 是 BLE 的米家协议在用的模式， 所以这里补一个最小的、只做加密的 AES 实现（120 行，比引一个 C 库可控）。  正确性由 FIPS-197 附录 C 的三个向量和 CCM 黄金向量验证， 见 Tests/CuktechCoreTests/GoldenVectorTests.swift。

## 属性
- `rounds`
- `roundKeys`
- `sbox`

## 实现入口
- [init(key:)](init-key.md#sym-aes-aes-init-key-initializer-sig1)
- [encryptBlock(_:)](encryptblock.md#sym-aes-aes-encryptblock-method-sig1)
- [addRoundKey(_:_:)](addroundkey.md#sym-aes-aes-addroundkey-method-sig1)
- [subBytes(_:)](subbytes.md#sym-aes-aes-subbytes-method-sig1)
- [shiftRows(_:)](shiftrows.md#sym-aes-aes-shiftrows-method-sig1)
- [mixColumns(_:)](mixcolumns.md#sym-aes-aes-mixcolumns-method-sig1)
- [mul2(_:)](mul2.md#sym-aes-aes-mul2-method-sig1)
- [mul3(_:)](mul3.md#sym-aes-aes-mul3-method-sig1)
- [subWord(_:)](subword.md#sym-aes-aes-subword-method-sig1)
