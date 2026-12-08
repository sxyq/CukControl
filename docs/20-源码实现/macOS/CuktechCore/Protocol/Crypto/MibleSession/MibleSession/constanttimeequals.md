<a id="sym-miblesession-miblesession-constanttimeequals-method-sig1"></a>
# `MibleSession.constantTimeEquals(_:_:)`

**签名：** `private func constantTimeEquals(_ a: [UInt8], _ b: [UInt8]) -> Bool`<br>
**源码：** [MibleSession.swift:544–549](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L544-L549)

**职责：** 长度相同时以累积 XOR 比较两 byte 数组。
**结果：** 长度不等立即 false；否则遍历全长 OR 累积差异，最终 diff==0。
**状态 / 副作用：** 局部 diff。
**边界：** 长度差时早退；同长比较不因首个字节不同而提前结束。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

## 相关实现
- 调用者：[MibleSession.authenticate()](authenticate.md#sym-miblesession-miblesession-authenticate-method-sig1)
