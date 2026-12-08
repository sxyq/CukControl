<a id="sym-cbmiblelink-cbmiblelink-preferredidentifier-setter-sig1"></a>
# `CBMibleLink.preferredIdentifier`

**签名：** `public var preferredIdentifier: UUID? { get set }`<br>
**源码：** [CBMibleLink.swift:94–94](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L94-L94)

**职责：** 由 accessor 在 NSLock 下读/写对应 backing field。
**结果：** 无返回值；不抛错。
**状态 / 副作用：** 写入/清理字段：preferred。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
