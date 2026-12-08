<a id="sym-miblesession-notifyqueue-pop-defer-nested-function-sig1"></a>
# `NotifyQueue.pop().$defer`

**签名：** `lock.lock(); defer`<br>
**源码：** [MibleSession.swift:40–40](../../../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L40-L40)

**职责：** 保证 pop 任意返回路径均释放 NSLock。
**结果：** 函数退出时执行 lock.unlock。
**状态 / 副作用：** 释放锁。
**边界：** Swift defer 的局部清理。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
