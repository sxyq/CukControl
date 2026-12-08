<a id="sym-aes-aes-mul2-method-sig1"></a>
# `AES.mul2(_:)`

**签名：** `@inline(__always) private static func mul2(_ x: UInt8) -> UInt8`<br>
**源码：** [AES.swift:103–105](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#L103-L105)

**职责：** 计算 GF(2^8) 乘 2。
**结果：** 高位为 1 时左移并异或 0x1b，否则左移。
**状态 / 副作用：** 纯值计算。
**边界：** UInt8 截断保持有限域结果；O(1)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 调用者：[AES.init(key:)](init-key.md#sym-aes-aes-init-key-initializer-sig1)
- 调用者：[AES.mixColumns(_:)](mixcolumns.md#sym-aes-aes-mixcolumns-method-sig1)
- 调用者：[AES.mul3(_:)](mul3.md#sym-aes-aes-mul3-method-sig1)

```mermaid
flowchart LR
    N0["AES.init(key:)"]
    N0 --> THIS
    N1["AES.mixColumns(_:)"]
    N1 --> THIS
    N2["AES.mul3(_:)"]
    N2 --> THIS
    THIS["AES.mul2(_:)"]
```
