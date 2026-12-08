<a id="sym-miblesession-asynccommandmutex-cancel-method-sig1"></a>
# `AsyncCommandMutex.cancel(_:)`

**签名：** `private func cancel(_ id: UUID)`<br>
**源码：** [MibleSession.swift:99–105](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L99-L105)

**职责：** 移除指定等待者并以取消恢复。
**状态 / 副作用：** 修改 waiters。
**边界：** 已获得锁的任务不在等待数组，不会被本方法释放。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["锁定"]
    N1["firstIndex 找 UUID"]
    N2["不存在则解锁返回"]
    N3["移除 waiter、解锁、resume throwing"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
```

## 闭包
- [guard-let-index-waiters-firstindex-where](cancel/closures/guard-let-index-waiters-firstindex-where.md#sym-miblesession-asynccommandmutex-cancel-closure-guard-let-index-waiters-firstindex-where-closure-sig1)

## 相关实现
- 调用者：[AsyncCommandMutex.acquire()](acquire.md#sym-miblesession-asynccommandmutex-acquire-method-sig1)
- 被调者：[AsyncCommandMutex.cancel(_:).closure@guard-let-index-waiters-firstindex-where](cancel/closures/guard-let-index-waiters-firstindex-where.md#sym-miblesession-asynccommandmutex-cancel-closure-guard-let-index-waiters-firstindex-where-closure-sig1)
