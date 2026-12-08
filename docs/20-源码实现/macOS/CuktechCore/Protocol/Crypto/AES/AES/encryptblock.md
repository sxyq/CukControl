<a id="sym-aes-aes-encryptblock-method-sig1"></a>
# `AES.encryptBlock(_:)`

**签名：** `public func encryptBlock(_ input: [UInt8]) -> [UInt8]`<br>
**源码：** [AES.swift:52–66](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#L52-L66)

**职责：** 加密单个 16-byte AES 块。
**结果：** 要求 16 bytes；初始 AddRoundKey；中间轮执行 SubBytes/ShiftRows/MixColumns/AddRoundKey；末轮省略 MixColumns。
**状态 / 副作用：** 仅修改局部 state，返回新数组。
**边界：** 输入长度不符触发 precondition；每次固定 16-byte block。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["要求 16 bytes"]
    N1["初始 AddRoundKey"]
    N2["中间轮执行 SubBytes/ShiftRows/MixColumns/AddRoundKey"]
    N3["末轮省略 MixColumns"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 被调者：[AES.addRoundKey(_:_:)](addroundkey.md#sym-aes-aes-addroundkey-method-sig1)
- 被调者：[AES.mixColumns(_:)](mixcolumns.md#sym-aes-aes-mixcolumns-method-sig1)
- 被调者：[AES.shiftRows(_:)](shiftrows.md#sym-aes-aes-shiftrows-method-sig1)
- 被调者：[AES.subBytes(_:)](subbytes.md#sym-aes-aes-subbytes-method-sig1)

```mermaid
flowchart LR
    N0["AES.addRoundKey(_:_:)"]
    THIS --> N0
    N1["AES.mixColumns(_:)"]
    THIS --> N1
    N2["AES.shiftRows(_:)"]
    THIS --> N2
    N3["AES.subBytes(_:)"]
    THIS --> N3
    THIS["AES.encryptBlock(_:)"]
```

**测试：** [testFips197SingleBlocks · GoldenVectorTests.swift](../../../../../../../../src/macos/Tests/CuktechCoreTests/GoldenVectorTests.swift)
