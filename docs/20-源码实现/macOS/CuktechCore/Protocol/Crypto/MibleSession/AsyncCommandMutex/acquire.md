<a id="sym-miblesession-asynccommandmutex-acquire-method-sig1"></a>
# `AsyncCommandMutex.acquire()`

**签名：** `func acquire() async throws`<br>
**源码：** [MibleSession.swift:77–97](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L77-L97)

**职责：** 获取轻量异步互斥许可，等待可取消。
**状态 / 副作用：** 可能设置 locked 或追加 waiter。
**边界：** 抛 CancellationError；NSLock 只保护同步状态。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["创建 UUID"]
    N1["CancellationHandler 内用 continuation"]
    N2["锁保护检查取消、立即占锁或 FIFO 入列"]
    N3["取消处理器移除对应 waiter"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
[简单闭包锚点](acquire/closures.md)
- [try-await-withtaskcancellationhandler](acquire/closures/try-await-withtaskcancellationhandler.md#sym-miblesession-asynccommandmutex-acquire-closure-try-await-withtaskcancellationhandler-closure-sig1)

## 相关实现
- 被调者：[AsyncCommandMutex.acquire().closure@oncancel](acquire/closures.md#sym-miblesession-asynccommandmutex-acquire-closure-oncancel-closure-sig1)
- 被调者：[AsyncCommandMutex.acquire().closure@try-await-withtaskcancellationhandler](acquire/closures/try-await-withtaskcancellationhandler.md#sym-miblesession-asynccommandmutex-acquire-closure-try-await-withtaskcancellationhandler-closure-sig1)
- 被调者：[AsyncCommandMutex.cancel(_:)](cancel.md#sym-miblesession-asynccommandmutex-cancel-method-sig1)
