<a id="sym-devicesession-devicesession-init-deviceid-mac-token-knownperipheral-initializer-sig1"></a>
# `DeviceSession.init(deviceID:mac:token:knownPeripheral:)`

**签名：** `public init(deviceID: String, mac: [UInt8], token: [UInt8], knownPeripheral: UUID? = nil)`<br>
**源码：** [DeviceSession.swift:44–49](../../../../../../../src/macos/Sources/CuktechBle/Session/DeviceSession.swift#L44-L49)

**职责：** 保存设备标识、蓝牙地址、认证材料和已知外设 UUID。`deviceID` 随端口事件传给设备历史；初始化不启动连接。会话由 actor 隔离，跨 `await` 的命令使用 `withTransactionLock` 串行执行。
