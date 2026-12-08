<a id="sym-miblesession-notifyqueue-clear-method-sig1"></a>
# `NotifyQueue.clear()`

**签名：** `func clear()`<br>
**源码：** [MibleSession.swift:35–37](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L35-L37)

**职责：** 原子清空通知队列。
**状态 / 副作用：** 丢弃全部待取通知。
**边界：** 同步方法。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["锁定"]
    N1["移除 items 并重置 firstItem"]
    N2["解锁"]
    N0 --> N1
    N1 --> N2
```
