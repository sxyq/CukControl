<a id="sym-cbmiblelink-cbmiblelink-preferredidentifier-getter-sig1"></a>
# `CBMibleLink.preferredIdentifier`

**签名：** `public var preferredIdentifier: UUID? { get set }`<br>
**源码：** [CBMibleLink.swift:93–93](../../../../../../../src/macos/Sources/CuktechBle/Connection/CBMibleLink.swift#L93-L93)

**职责：** 在NSLock内读取preferred UUID并defer释放锁。
**结果：** UUID?；不抛错。
**状态 / 副作用：** 只读字段：preferred, lock。
**边界：** 无额外条件分支；按签名参数和当前字段执行。
**并发：** CoreBluetooth delegates 在串行 queue；共享字段用 NSLock；async 等待以 connectionGeneration/peripheral identity 过滤旧回调。
