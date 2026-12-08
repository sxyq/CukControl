<a id="sym-miblesession-asynccommandmutex-release-method-sig1"></a>
# `AsyncCommandMutex.release()`

**签名：** `func release()`<br>
**源码：** [MibleSession.swift:107–117](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L107-L117)

**职责：** 释放当前许可或交给队首 waiter。
**状态 / 副作用：** 修改 locked/waiters 并恢复下个 continuation。
**边界：** FIFO 移交期间 locked 保持 true。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["锁定"]
    N1["队列空则 locked=false 并解锁"]
    N2["否则移除首项、解锁后 resume"]
    N0 --> N1
    N1 --> N2
```
