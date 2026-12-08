<a id="sym-miblesession-mibleerror-description-getter-sig1"></a>
# `MibleError.description`

**签名：** `public var description: String { get }`<br>
**源码：** [MibleSession.swift:11–20](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L11-L20)

**职责：** 把 MibleError case 转为可读错误文本。
**结果：** 按 case 返回固定文本或关联 String。
**边界：** 不恢复错误。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。
