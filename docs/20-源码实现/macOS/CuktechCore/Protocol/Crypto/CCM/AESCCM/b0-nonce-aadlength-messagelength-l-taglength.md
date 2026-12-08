<a id="sym-ccm-aesccm-b0-nonce-aadlength-messagelength-l-taglength-method-sig1"></a>
# `AESCCM.b0(nonce:aadLength:messageLength:l:tagLength:)`

**签名：** `private static func b0(nonce: [UInt8], aadLength: Int, messageLength: Int, l: Int, tagLength: Int) -> [UInt8]`<br>
**源码：** [CCM.swift:92–108](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/CCM.swift#L92-L108)

**职责：** 编码 CCM 首个 CBC-MAC 块 B0。
**结果：** 拼 flags（AAD、tag 长度、L）、nonce 与 L-byte 大端消息长度。
**状态 / 副作用：** 分配 16-byte block。
**边界：** 调用方保证 nonce 与 L 兼容；O(16)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 调用者：[AESCCM.macTag(aes:nonce:aad:message:l:tagLength:)](mactag-aes-nonce-aad-message-l-taglength.md#sym-ccm-aesccm-mactag-aes-nonce-aad-message-l-taglength-method-sig1)
