<a id="sym-aes-aes-shiftrows-method-sig1"></a>
# `AES.shiftRows(_:)`

**签名：** `private func shiftRows(_ s: inout [UInt8])`<br>
**源码：** [AES.swift:80–88](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/AES.swift#L80-L88)

**职责：** 按 AES state 列主序左移各行。
**状态 / 副作用：** 原地替换 state。
**边界：** 固定 4×4 状态；O(16)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

```mermaid
flowchart TD
    N0["复制 state"]
    N1["对行 r/列 c 写入来源列 (c+r)%4"]
    N2["回写临时数组"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[AES.encryptBlock(_:)](encryptblock.md#sym-aes-aes-encryptblock-method-sig1)
