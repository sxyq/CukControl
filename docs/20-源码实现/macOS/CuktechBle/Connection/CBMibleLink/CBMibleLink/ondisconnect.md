<a id="sym-cbmiblelink-cbmiblelink-ondisconnect-getter-sig1"></a>
# `CBMibleLink.onDisconnect`

**签名：** `public var onDisconnect: ((String) -> Void)? { get set }`<br>
**源码：** [CBMibleLink.swift:77–77](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L77-L77)

**职责：** 由 accessor 在 NSLock 下读/写对应 backing field。
**结果：** 返回((String) -> Void)?；不抛错。
**状态 / 副作用：** 只读字段：disconnectHandler, lock。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
[简单闭包锚点](ondisconnect/closures.md)

## 相关实现
- 被调者：[CBMibleLink.onDisconnect.closure@get-lock-withlock](ondisconnect/closures.md#sym-cbmiblelink-cbmiblelink-ondisconnect-closure-get-lock-withlock-closure-sig1)

**需求：** [R-03](../../../../../../10-需求/产品需求索引.md)
