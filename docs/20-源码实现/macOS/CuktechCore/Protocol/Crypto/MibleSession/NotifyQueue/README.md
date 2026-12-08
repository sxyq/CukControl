# `NotifyQueue`

源码：[MibleSession.swift:26–63](../../../../../../../../src/macos/Sources/CuktechCore/Protocol/Crypto/MibleSession.swift#L26-L63)

每个通道一个通知队列。push 是同步的（带锁），这样多帧响应的到达顺序不会乱； 读取用轮询实现超时，精度 10ms——蓝牙命令本身是几十毫秒级，够用且没有 continuation 泄漏的风险。

## 属性
- `lock`
- `items`
- `firstItem`

## 实现入口
- [push(_:)](push.md#sym-miblesession-notifyqueue-push-method-sig1)
- [clear()](clear.md#sym-miblesession-notifyqueue-clear-method-sig1)
- [pop()](pop.md#sym-miblesession-notifyqueue-pop-method-sig1)
- [read(timeout:)](read-timeout.md#sym-miblesession-notifyqueue-read-timeout-method-sig1)
