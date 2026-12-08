<a id="sym-aes-aes-init-key-initializer-sig1"></a>
# `AES.init(key:)`

**签名：** `public init(key: [UInt8])`<br>
**源码：** [AES.swift:16–49](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#L16-L49)

**职责：** 验证密钥长度并扩展 AES 轮密钥。
**结果：** 要求 16/24/32 byte；计算 Nk/Nr；装入初始 word；按 RotWord/SubWord/Rcon 与 AES-256 特例扩展；转为 round-key bytes。
**状态 / 副作用：** 保存 rounds 和 roundKeys。
**边界：** 非法密钥以 precondition 终止；不抛 Swift 错误。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["要求 16/24/32 byte"]
    N1["计算 Nk/Nr"]
    N2["装入初始 word"]
    N3["按 RotWord/SubWord/Rcon 与 AES-256 特例扩展"]
    N4["转为 round-key bytes"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 被调者：[AES.mul2(_:)](mul2.md#sym-aes-aes-mul2-method-sig1)
- 被调者：[AES.subWord(_:)](subword.md#sym-aes-aes-subword-method-sig1)

```mermaid
flowchart LR
    N0["AES.mul2(_:)"]
    THIS --> N0
    N1["AES.subWord(_:)"]
    THIS --> N1
    THIS["AES.init(key:)"]
```
