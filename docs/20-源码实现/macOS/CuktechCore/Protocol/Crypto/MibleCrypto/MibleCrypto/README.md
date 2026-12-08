# `MibleCrypto`

源码：[MibleCrypto.swift:10–31](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleCrypto.swift#L10-L31)

米家登录会话要用的两个原语。用 swift-crypto（Linux 上也能跑）， 而不是 CryptoKit——后者只在 Apple 平台存在，会让 ubuntu job 编不过。

## 实现入口
- [hmacSHA256(key:message:)](hmacsha256-key-message.md#sym-miblecrypto-miblecrypto-hmacsha256-key-message-method-sig1)
- [hkdfSHA256(ikm:salt:info:outputByteCount:)](hkdfsha256-ikm-salt-info-outputbytecount.md#sym-miblecrypto-miblecrypto-hkdfsha256-ikm-salt-info-outputbytecount-method-sig1)
