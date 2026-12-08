<a id="sym-aes-aes-subbytes-method-sig1"></a>
# `AES.subBytes(_:)`

**签名：** `private func subBytes(_ s: inout [UInt8])`<br>
**源码：** [AES.swift:75–77](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#L75-L77)

**职责：** 按 S-box 替换 state 每个字节。

**流程：** 对 16 个 byte 以其值索引静态 sbox。
**状态 / 副作用：** 原地改 state。
**边界：** state 固定 16 bytes；O(16)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 调用者：[AES.encryptBlock(_:)](encryptblock.md#sym-aes-aes-encryptblock-method-sig1)
