<a id="sym-miblesession-asynccommandmutex-acquire-closure-try-await-withtaskcancellationhandler-closure-try-await-withcheckedthrowingcontinuation-closure-sig1"></a>
# `try await withcheckedthrowingcontinuation`

**源码：** [MibleSession.swift:80–93](../../../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L80-L93)
**触发：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。<br>
**行为：** 在锁内立即授予锁或登记 continuation。
**捕获：** self、waiter UUID 与 continuation。
