<a id="sym-miblecrypto-miblecrypto-hmacsha256-key-message-method-sig1"></a>
# `MibleCrypto.hmacSHA256(key:message:)`

**签名：** `public static func hmacSHA256(key: [UInt8], message: [UInt8]) -> [UInt8]`<br>
**源码：** [MibleCrypto.swift:11–14](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#L11-L14)

**职责：** 计算 BLE 会话 HMAC-SHA256。
**结果：** HMAC 认证码字节，不在本层抛错。；CSV 返回语义：[UInt8]
**状态 / 副作用：** 密码学内存计算。
**边界：** 本层不检查密钥长度。
**并发：** 同步，无 Actor。

```mermaid
flowchart TD
    N0["消息转 Data"]
    N1["密钥包装 SymmetricKey"]
    N2["调用 HMAC<SHA256>.authenticationCode"]
    N3["转字节数组"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[MibleSession.authenticate()](../../MibleSession/MibleSession/authenticate.md#sym-miblesession-miblesession-authenticate-method-sig1)

**测试：** [testHmacChecksMatchTheCSharpVersion · GoldenVectorTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift)
