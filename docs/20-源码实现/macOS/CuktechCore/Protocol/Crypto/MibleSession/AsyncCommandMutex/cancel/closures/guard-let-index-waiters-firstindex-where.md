<a id="sym-miblesession-asynccommandmutex-cancel-closure-guard-let-index-waiters-firstindex-where-closure-sig1"></a>
# `guard let index waiters firstindex where`

**源码：** [MibleSession.swift:101–101](../../../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L101-L101)
**触发：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。<br>
**行为：** 按 UUID 定位等待者位置。
**捕获：** 目标 waiter UUID id。
