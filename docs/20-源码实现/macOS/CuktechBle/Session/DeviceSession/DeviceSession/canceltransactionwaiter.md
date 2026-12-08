<a id="sym-devicesession-devicesession-canceltransactionwaiter-method-sig1"></a>
# `DeviceSession.cancelTransactionWaiter(_:)`

**签名：** `private func cancelTransactionWaiter(_ id: UUID)`<br>
**源码：** [DeviceSession.swift:758–764](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L758-L764)

**职责：** 从urgent或background队列移除目标UUID并恢复取消。
**状态 / 副作用：** 释放等待continuation。
**边界：** 仅处理尚未获锁的waiter。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。

```mermaid
flowchart TD
    N0["先查urgent"]
    N1["未命中再查background"]
    N2["命中则移除并resume CancellationError"]
    N0 --> N1
    N1 --> N2
```

## 闭包
- [if-let-index-urgentwaiters-firstindex-where](canceltransactionwaiter/closures/if-let-index-urgentwaiters-firstindex-where.md#sym-devicesession-devicesession-canceltransactionwaiter-closure-if-let-index-urgentwaiters-firstindex-where-closure-sig1)
- [else-if-let-index-backgroundwaiters-firstindex-where](canceltransactionwaiter/closures/else-if-let-index-backgroundwaiters-firstindex-w.md#sym-devicesession-devicesession-canceltransactionwaiter-closure-else-if-let-index-backgroundwaiters-firstindex-where-closure-sig1)

## 相关实现
- 调用者：[DeviceSession.withTransactionLock](withtransactionlock.md#sym-devicesession-devicesession-withtransactionlock-method-sig1)
- 被调者：[DeviceSession.cancelTransactionWaiter(_:).closure@else-if-let-index-backgroundwaiters-firstindex-where](canceltransactionwaiter/closures/else-if-let-index-backgroundwaiters-firstindex-w.md#sym-devicesession-devicesession-canceltransactionwaiter-closure-else-if-let-index-backgroundwaiters-firstindex-where-closure-sig1)
- 被调者：[DeviceSession.cancelTransactionWaiter(_:).closure@if-let-index-urgentwaiters-firstindex-where](canceltransactionwaiter/closures/if-let-index-urgentwaiters-firstindex-where.md#sym-devicesession-devicesession-canceltransactionwaiter-closure-if-let-index-urgentwaiters-firstindex-where-closure-sig1)
