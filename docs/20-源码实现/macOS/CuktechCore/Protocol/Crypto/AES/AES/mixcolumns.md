<a id="sym-aes-aes-mixcolumns-method-sig1"></a>
# `AES.mixColumns(_:)`

**签名：** `private func mixColumns(_ s: inout [UInt8])`<br>
**源码：** [AES.swift:90–99](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#L90-L99)

**职责：** 对每列执行 GF(2^8) 线性变换。

**流程：** 读取列四 byte；按 AES 多项式组合 mul2/mul3 与 XOR 写回。
**状态 / 副作用：** 原地改 state。
**边界：** 固定四列；O(16)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 调用者：[AES.encryptBlock(_:)](encryptblock.md#sym-aes-aes-encryptblock-method-sig1)
- 被调者：[AES.mul2(_:)](mul2.md#sym-aes-aes-mul2-method-sig1)
- 被调者：[AES.mul3(_:)](mul3.md#sym-aes-aes-mul3-method-sig1)

```mermaid
flowchart LR
    N0["AES.encryptBlock(_:)"]
    N0 --> THIS
    N1["AES.mul2(_:)"]
    THIS --> N1
    N2["AES.mul3(_:)"]
    THIS --> N2
    THIS["AES.mixColumns(_:)"]
```
