<a id="sym-cbmiblelink-cbmiblelink-onperipheralidentified-getter-sig1"></a>
# `CBMibleLink.onPeripheralIdentified`

**签名：** `public var onPeripheralIdentified: ((UUID) -> Void)? { get set }`<br>
**源码：** [CBMibleLink.swift:86–86](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L86-L86)

**职责：** 由 accessor 在 NSLock 下读/写对应 backing field。
**结果：** 返回((UUID) -> Void)?；不抛错。
**状态 / 副作用：** 只读字段：peripheralIdentifiedHandler, lock。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。

## 闭包
[简单闭包锚点](onperipheralidentified/closures.md)

## 相关实现
- 被调者：[CBMibleLink.onPeripheralIdentified.closure@get-lock-withlock](onperipheralidentified/closures.md#sym-cbmiblelink-cbmiblelink-onperipheralidentified-closure-get-lock-withlock-closure-sig1)
