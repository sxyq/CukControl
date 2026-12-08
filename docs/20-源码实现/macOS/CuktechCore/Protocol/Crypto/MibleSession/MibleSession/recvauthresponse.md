<a id="sym-miblesession-miblesession-recvauthresponse-method-sig1"></a>
# `MibleSession.recvAuthResponse()`

**签名：** `private func recvAuthResponse() async throws -> [UInt8]?`<br>
**源码：** [MibleSession.swift:327–346](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L327-L346)

**职责：** 收取认证响应的内联帧或多帧。
**结果：** 读 authData 3 秒；短帧 nil；type 0x02 回 keepAlive 并去掉前四字节；type 0x00 解析受 maxFrames 限制的帧数，发 RCV_RDY、拼各帧 payload、发 RCV_OK。
**状态 / 副作用：** GATT 写入与本地数组。
**边界：** 不支持格式 nil；读超时返回 nil。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["读 authData 3 秒"]
    N1["短帧 nil"]
    N2["type 0x02 回 keepAlive 并去掉前四字节"]
    N3["type 0x00 解析受 maxFrames 限制的帧数，发 RCV_RDY、拼各帧 payload、发 RCV_OK"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 相关实现
- 调用者：[MibleSession.authenticate()](authenticate.md#sym-miblesession-miblesession-authenticate-method-sig1)
- 被调者：[MibleSession.read(_:_:)](read.md#sym-miblesession-miblesession-read-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.authenticate()"]
    N0 --> THIS
    N1["MibleSession.read(_:_:)"]
    THIS --> N1
    THIS["MibleSession.recvAuthResponse()"]
```
