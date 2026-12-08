<a id="sym-devicesession-devicesession-init-mac-token-knownperipheral-initializer-sig1"></a>
# `DeviceSession.init(mac:token:knownPeripheral:)`

**签名：** `public init(mac: [UInt8], token: [UInt8], knownPeripheral: UUID? = nil)`<br>
**源码：** [DeviceSession.swift:41–45](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L41-L45)

**职责：** 保存目标MAC、认证token及可选外设UUID。
**结果：** 初始化actor；不抛错。

**流程：** 依次保存三个参数，其他字段采用声明初值。
**状态 / 副作用：** 凭据由actor持有至释放。
**边界：** MAC长度在连接层验证，不在初始化器检查。
**并发：** DeviceSession为Swift actor；属性和方法受actor隔离。actor在await处可重入，命令事务由withTransactionLock串行化；闭包捕获和跨actor await见父项。
