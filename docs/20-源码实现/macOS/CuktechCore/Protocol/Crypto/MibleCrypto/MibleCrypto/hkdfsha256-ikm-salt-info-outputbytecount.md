<a id="sym-miblecrypto-miblecrypto-hkdfsha256-ikm-salt-info-outputbytecount-method-sig1"></a>
# `MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:)`

**签名：** `public static func hkdfSHA256( ikm: [UInt8], salt: [UInt8], info: String, outputByteCount: Int ) -> [UInt8]`<br>
**源码：** [MibleCrypto.swift:17–30](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#L17-L30)

**职责：** 派生 BLE 设备/应用 key 与 IV。
**结果：** 派生字节数组；本层无 throws。；CSV 返回语义：[UInt8]
**状态 / 副作用：** 复制派生密钥。
**边界：** 输出长度按参数；MibleSession 要求 64 字节。
**并发：** 同步，无 Actor。

```mermaid
flowchart TD
    N0["构造 Data 与 SymmetricKey"]
    N1["调用 HKDF.deriveKey"]
    N2["从 key 原始缓冲复制字节"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [return-key-withunsafebytes](hkdfsha256-ikm-salt-info-outputbytecount/closures/return-key-withunsafebytes.md#sym-miblecrypto-miblecrypto-hkdfsha256-ikm-salt-info-outputbytecount-closure-return-key-withunsafebytes-closure-sig1)

## 相关实现
- 调用者：[MibleSession.authenticate()](../../MibleSession/MibleSession/authenticate.md#sym-miblesession-miblesession-authenticate-method-sig1)
- 被调者：[MibleCrypto.hkdfSHA256(ikm:salt:info:outputByteCount:).closure@return-key-withunsafebytes](hkdfsha256-ikm-salt-info-outputbytecount/closures/return-key-withunsafebytes.md#sym-miblecrypto-miblecrypto-hkdfsha256-ikm-salt-info-outputbytecount-closure-return-key-withunsafebytes-closure-sig1)
