<a id="sym-miblesession-miblesession-sendcommand-siid-piid-value-timeout-writedeadline-defer-nested-function-sig1"></a>
# `MibleSession.sendCommand(siid:piid:value:timeout:writeDeadline:).$defer`

**签名：** `defer`<br>
**源码：** [MibleSession.swift:415–415](../../../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L415-L415)

**职责：** 确保 sendCommand 所有退出路径释放命令互斥锁。
**结果：** 函数退出时调用 commandMutex.release。
**状态 / 副作用：** 解锁/唤醒下一等待命令。
**边界：** 覆盖 return、throw 与正常退出。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
