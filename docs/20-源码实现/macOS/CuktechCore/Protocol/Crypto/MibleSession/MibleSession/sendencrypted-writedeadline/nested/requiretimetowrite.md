<a id="sym-miblesession-miblesession-sendencrypted-writedeadline-requiretimetowrite-nested-function-sig1"></a>
# `MibleSession.sendEncrypted(_:writeDeadline:).requireTimeToWrite()`

**签名：** `func requireTimeToWrite() throws`<br>
**源码：** [MibleSession.swift:481–485](../../../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L481-L485)

**职责：** 在发送操作前执行可选期限与取消判断。
**结果：** 期限 nil 直接通过；否则检查取消并比较 Date.now，逾期抛 timeout。
**状态 / 副作用：** 无状态变化。
**边界：** 由 sendEncrypted 在清队列和加密前调用。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
