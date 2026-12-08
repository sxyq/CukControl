<a id="sym-micrypto-micrypto-rc4drop1024-key-data-method-sig1"></a>
# `MiCrypto.rc4Drop1024(key:data:)`

**签名：** `public static func rc4Drop1024(key: [UInt8], data: [UInt8]) -> [UInt8]`<br>
**源码：** [MiCrypto.swift:17–42](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L17-L42)

**职责：** 执行 RC4 KSA/PRGA 并丢弃前 1024 keystream byte。
**结果：** 要求 key 非空；初始化 S；256 步 KSA；1024 步 PRGA 丢弃；再逐 data byte XOR keystream。
**状态 / 副作用：** 只分配局部 S 和输出。
**边界：** 空 key precondition 终止；对称加解密；O(1024+n)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["要求 key 非空"]
    N1["初始化 S"]
    N2["256 步 KSA"]
    N3["1024 步 PRGA 丢弃"]
    N4["再逐 data byte XOR keystream"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[MiCrypto.decryptRC4(signedNonceB64:payloadB64:)](decryptrc4-signednonceb64-payloadb64.md#sym-micrypto-micrypto-decryptrc4-signednonceb64-payloadb64-method-sig1)
- 调用者：[MiCrypto.encryptRC4(signedNonceB64:payload:)](encryptrc4-signednonceb64-payload.md#sym-micrypto-micrypto-encryptrc4-signednonceb64-payload-method-sig1)

```mermaid
flowchart LR
    N0["MiCrypto.decryptRC4(signedNonceB64:payloadB64:)"]
    N0 --> THIS
    N1["MiCrypto.encryptRC4(signedNonceB64:payload:)"]
    N1 --> THIS
    THIS["MiCrypto.rc4Drop1024(key:data:)"]
```
