<a id="sym-miblesession-notifyqueue-pop-method-sig1"></a>
# `NotifyQueue.pop()`

**签名：** `private func pop() -> [UInt8]?`<br>
**源码：** [MibleSession.swift:39–52](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L39-L52)

**职责：** 在锁内取队首通知并按需压缩数组前缀。
**结果：** defer 解锁；无数据 nil；取 items[firstItem] 并递增；耗尽时清数组；前缀≥64且占至少一半时 removeFirst。
**状态 / 副作用：** 修改队列数组和游标。
**边界：** FIFO；锁覆盖全部修改。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

```mermaid
flowchart TD
    N0["defer 解锁"]
    N1["无数据 nil"]
    N2["取 items[firstItem] 并递增"]
    N3["耗尽时清数组"]
    N4["前缀≥64且占至少一半时 removeFirst"]
    N0 --> N1
    N1 --> N2
    N2 --> N3
    N3 --> N4
```

## 相关实现
- 调用者：[NotifyQueue.read(timeout:)](read-timeout.md#sym-miblesession-notifyqueue-read-timeout-method-sig1)
