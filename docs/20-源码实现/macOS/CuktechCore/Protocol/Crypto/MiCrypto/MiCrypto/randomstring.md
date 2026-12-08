<a id="sym-micrypto-micrypto-randomstring-method-sig1"></a>
# `MiCrypto.randomString(_:_:)`

**签名：** `public static func randomString(_ alphabet: [Character], _ length: Int) -> String`<br>
**源码：** [MiCrypto.swift:64–71](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MiCrypto.swift#L64-L71)

**职责：** 按 alphabet 随机选取指定数量字符。
**结果：** 循环 length 次，每次以 Int.random 取合法索引并 append。
**状态 / 副作用：** 随机数生成与字符串分配。
**边界：** alphabet 为空且 length>0 会产生无效随机范围；负 length 不迭代；O(length)。
**并发：** 同步值计算，无 Actor；调用者负责并发隔离。

## 相关实现
- 调用者：[MiCrypto.generateAgent()](generateagent.md#sym-micrypto-micrypto-generateagent-method-sig1)
- 调用者：[MiCrypto.generateDeviceId()](generatedeviceid.md#sym-micrypto-micrypto-generatedeviceid-method-sig1)

```mermaid
flowchart LR
    N0["MiCrypto.generateAgent()"]
    N0 --> THIS
    N1["MiCrypto.generateDeviceId()"]
    N1 --> THIS
    THIS["MiCrypto.randomString(_:_:)"]
```
