<a id="sym-aes-aes-mul3-method-sig1"></a>
# `AES.mul3(_:)`

**签名：** `@inline(__always) private static func mul3(_ x: UInt8) -> UInt8`<br>
**源码：** [AES.swift:107–109](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#L107-L109)

**职责：** 计算 GF(2^8) 乘 3。
**结果：** 返回 mul2(x) XOR x。
**状态 / 副作用：** 纯值计算。
**边界：** 调用 mul2；O(1)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 调用者：[AES.mixColumns(_:)](mixcolumns.md#sym-aes-aes-mixcolumns-method-sig1)
- 被调者：[AES.mul2(_:)](mul2.md#sym-aes-aes-mul2-method-sig1)

```mermaid
flowchart LR
    N0["AES.mixColumns(_:)"]
    N0 --> THIS
    N1["AES.mul2(_:)"]
    THIS --> N1
    THIS["AES.mul3(_:)"]
```
