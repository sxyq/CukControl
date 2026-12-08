<a id="sym-miblesession-miblesession-authenticate-t-nested-function-sig1"></a>
# `MibleSession.authenticate().t(_:)`

**签名：** `func t(_ s: String)`<br>
**源码：** [MibleSession.swift:172–175](../../../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L172-L175)

**职责：** 以毫秒前缀输出认证阶段日志。
**结果：** 读 uptime 差值转整数毫秒；格式化后调用 trace。
**状态 / 副作用：** 调用外部 trace 闭包。
**边界：** trace nil 时无输出；捕获 started。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
