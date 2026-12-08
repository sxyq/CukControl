<a id="sym-miblesession-miblesession-decodeinline-deadline-method-sig1"></a>
# `MibleSession.decodeInline(_:deadline:)`

**签名：** `private func decodeInline(_ data: [UInt8], deadline: TimeInterval) async throws -> MiotMessage?`<br>
**源码：** [MibleSession.swift:457–478](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L457-L478)

**职责：** 解码单帧或多帧 cmd_recv 数据。
**结果：** 0x02 回 keepAlive 并解密 payload；0x00 解析 maxFrames 计数、发 RCV_RDY、在 deadline 内拼帧、发 RCV_OK、解密并 MiotCodec.parse；其他 nil。
**状态 / 副作用：** 写确认、读取队列并分配缓冲。
**边界：** 截断/空帧/解密失败 nil；读遵守给定 deadline。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["0x02 回 keepAlive 并解密 payload"]
    N1["0x00 解析 maxFrames 计数、发 RCV_RDY、在 deadline 内拼帧、发 RCV_OK、解密并 MiotCodec.parse"]
    N2["其他 nil"]
    N0 --> N1
    N1 --> N2
```

## 相关实现
- 调用者：[MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)](receiveresponse-siid-piid-seq-isset-timeout.md#sym-miblesession-miblesession-receiveresponse-siid-piid-seq-isset-timeout-method-sig1)
- 被调者：[MibleSession.decrypt(_:)](decrypt.md#sym-miblesession-miblesession-decrypt-method-sig1)
- 被调者：[MibleSession.read(_:_:)](read.md#sym-miblesession-miblesession-read-method-sig1)
- 被调者：[MiotCodec.parse(_:)](../../../MIoT/MiotCodec/MiotCodec/parse.md#sym-miotcodec-miotcodec-parse-method-sig1)

```mermaid
flowchart LR
    N0["MibleSession.receiveResponse(siid:piid:seq:isSet:timeout:)"]
    N0 --> THIS
    N1["MibleSession.decrypt(_:)"]
    THIS --> N1
    N2["MibleSession.read(_:_:)"]
    THIS --> N2
    N3["MiotCodec.parse(_:)"]
    THIS --> N3
    THIS["MibleSession.decodeInline(_:deadline:)"]
```
