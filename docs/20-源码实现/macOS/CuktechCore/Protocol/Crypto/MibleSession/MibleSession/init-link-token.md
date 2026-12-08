<a id="sym-miblesession-miblesession-init-link-token-initializer-sig1"></a>
# `MibleSession.init(link:token:)`

**签名：** `public init(link: MibleLink, token: [UInt8]) throws`<br>
**源码：** [MibleSession.swift:155–160](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L155-L160)

**职责：** 建立传输会话并为每个 BLE 通道建通知队列。
**结果：** 要求 token 恰为 12 bytes；保存 link/token；遍历 MibleChannel.allCases 建 NotifyQueue。
**状态 / 副作用：** 创建队列字典。
**边界：** token 长度不符抛 badToken。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["要求 token 恰为 12 bytes"]
    N1["保存 link/token"]
    N2["遍历 MibleChannel.allCases 建 NotifyQueue"]
    N0 --> N1
    N1 --> N2
```
