<a id="sym-miblesession-miblesession-randombytes-method-sig1"></a>
# `MibleSession.randomBytes(_:)`

**签名：** `private func randomBytes(_ n: Int) -> [UInt8]`<br>
**源码：** [MibleSession.swift:540–542](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L540-L542)

**职责：** 生成 n 个独立随机 byte。
**结果：** 对 0..<n 每项调用 UInt8.random(0...255)。
**状态 / 副作用：** 系统随机数调用并分配数组。
**边界：** n≤0 返回空数组；O(n)。
**并发：** 无 Actor；NotifyQueue/AsyncCommandMutex 用 NSLock 保护同步共享状态，协程通过队列读取通知；同一 MibleSession 的 sendCommand 由互斥锁串行。

## 闭包
[简单闭包锚点](randombytes/closures.md)

## 相关实现
- 调用者：[MibleSession.authenticate()](authenticate.md#sym-miblesession-miblesession-authenticate-method-sig1)
- 被调者：[MibleSession.randomBytes(_:).closure@0-n-map](randombytes/closures.md#sym-miblesession-miblesession-randombytes-closure-0-n-map-closure-sig1)
