<a id="sym-cbmiblelink-cbmiblelink-onlog-getter-sig1"></a>
# `CBMibleLink.onLog`

**签名：** `public var onLog: ((String) -> Void)? { get set }`<br>
**源码：** [CBMibleLink.swift:81–81](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L81-L81)

**职责：** 由 accessor 在 NSLock 下读/写对应 backing field。
**结果：** 返回((String) -> Void)?；不抛错。
**状态 / 副作用：** 只读字段：logHandler, lock。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
[简单闭包锚点](onlog/closures.md)

## 相关实现
- 被调者：[CBMibleLink.onLog.closure@get-lock-withlock](onlog/closures.md#sym-cbmiblelink-cbmiblelink-onlog-closure-get-lock-withlock-closure-sig1)
