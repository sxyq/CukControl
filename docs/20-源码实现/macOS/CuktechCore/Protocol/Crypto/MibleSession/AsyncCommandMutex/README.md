# `AsyncCommandMutex`

源码：[MibleSession.swift:67–118](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L67-L118)

轻量异步互斥锁：保证同一个 MibleSession 上同时只有一条命令在执行， 防止轮询与控制指令并发交错导致加密计数器或通道应答错乱。

## 属性
- `lock`
- `locked`
- `waiters`

## 嵌套类型
- [Waiter](Waiter/README.md)

## 实现入口
- [acquire()](acquire.md#sym-miblesession-asynccommandmutex-acquire-method-sig1)
- [cancel(_:)](cancel.md#sym-miblesession-asynccommandmutex-cancel-method-sig1)
- [release()](release.md#sym-miblesession-asynccommandmutex-release-method-sig1)
