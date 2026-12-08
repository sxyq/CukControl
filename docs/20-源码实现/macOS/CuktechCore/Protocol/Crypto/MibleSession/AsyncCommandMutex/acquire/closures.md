# `AsyncCommandMutex.acquire()` 的简单闭包

<a id="sym-miblesession-asynccommandmutex-acquire-closure-oncancel-closure-sig1"></a>
### `oncancel`

**源码：** [MibleSession.swift:94–96](../../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L94-L96)
**触发：** withTaskCancellationHandler、continuation 注册、GCD/标准库调用或 defer 作用域退出时。<br>
**行为：** 把任务取消映射到 waiter 移除。
**捕获：** self 与 waiter UUID。
