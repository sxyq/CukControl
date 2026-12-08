<a id="sym-blescanner-blescanner-cbcentralmanagerdelegate-centralmanagerdidupdatestate-method-sig1"></a>
# `BleScanner: CBCentralManagerDelegate.centralManagerDidUpdateState(_:)`

**签名：** `public func centralManagerDidUpdateState(_ central: CBCentralManager)`<br>
**源码：** [BleScanner.swift:169–177](../../../../../../../src/macos/Sources/CuktechBle/Scanning/BleScanner.swift#L169-L177)

**职责：** 源码行段内执行该符号的同步/异步逻辑；未由该方法另行抛错。
**状态 / 副作用：** 写managerState；必要时finish并通知等待者。
**边界：** 无活跃扫描时只写managerState。
**并发：** CoreBluetooth delegate 在 serial queue；Scanner 共享状态由 NSLock 保护；async 方法不属 actor。
