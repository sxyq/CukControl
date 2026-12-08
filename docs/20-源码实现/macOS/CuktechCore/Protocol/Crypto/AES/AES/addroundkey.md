<a id="sym-aes-aes-addroundkey-method-sig1"></a>
# `AES.addRoundKey(_:_:)`

**签名：** `private func addRoundKey(_ s: inout [UInt8], _ round: Int)`<br>
**源码：** [AES.swift:70–73](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#L70-L73)

**职责：** 将指定轮密钥与 16-byte state XOR。

**流程：** round*16 定位 key slice；逐 byte XOR。
**状态 / 副作用：** 原地改 inout state。
**边界：** round 范围由 encryptBlock 生成；16 次操作。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 调用者：[AES.encryptBlock(_:)](encryptblock.md#sym-aes-aes-encryptblock-method-sig1)
