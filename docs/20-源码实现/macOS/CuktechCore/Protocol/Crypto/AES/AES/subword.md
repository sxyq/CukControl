<a id="sym-aes-aes-subword-method-sig1"></a>
# `AES.subWord(_:)`

**签名：** `private static func subWord(_ word: UInt32) -> UInt32`<br>
**源码：** [AES.swift:111–118](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#L111-L118)

**职责：** 对 UInt32 的四个 byte 逐项 S-box 替换。
**结果：** 从高到低抽取 byte，查 sbox 并按原位移回拼。
**状态 / 副作用：** 创建局部 UInt32。
**边界：** 固定四字节；O(1)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 调用者：[AES.init(key:)](init-key.md#sym-aes-aes-init-key-initializer-sig1)
