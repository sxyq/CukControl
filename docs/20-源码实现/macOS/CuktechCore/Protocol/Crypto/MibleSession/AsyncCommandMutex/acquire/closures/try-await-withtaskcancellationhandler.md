<a id="sym-miblesession-asynccommandmutex-acquire-closure-try-await-withtaskcancellationhandler-closure-sig1"></a>
# `try await withtaskcancellationhandler`

**源码：** [MibleSession.swift:79–94](../../../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L79-L94)
**触发：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。<br>
**行为：** 作为 cancellation handler 的操作体执行 continuation 注册。
**捕获：** 父实现体中的 self、通道状态或局部变量。
**子闭包：** [try-await-withcheckedthrowingcontinuation](htaskcancellationhandler-try-await-withcheckedth.md#sym-miblesession-asynccommandmutex-acquire-closure-try-await-withtaskcancellationhandler-closure-try-await-withcheckedthrowingcontinuation-closure-sig1)
